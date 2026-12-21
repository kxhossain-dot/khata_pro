import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class GoogleAccountInfo {
  const GoogleAccountInfo({
    required this.name,
    required this.email,
    this.isDemo = false,
  });

  final String name;
  final String email;
  final bool isDemo;
}

class GoogleSignInResult {
  const GoogleSignInResult({this.account, required this.message});

  final GoogleAccountInfo? account;
  final String message;
}

/// Manages Google Sign-In v7 authentication, Drive appData backup, and local JSON export.
class BackupService {
  /// Optional Web OAuth client ID passed with:
  /// flutter build apk --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com
  static const String webServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static const List<String> _driveScopes = [
    'https://www.googleapis.com/auth/drive.appdata',
  ];
  static const String _backupFileName = 'khata_pro_backup.json';

  bool _initialized = false;
  GoogleSignInAccount? _currentUser;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: webServerClientId.isEmpty ? null : webServerClientId,
    );
    _initialized = true;
  }

  Future<GoogleSignInResult> signIn() async {
    try {
      await _ensureInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return const GoogleSignInResult(
          message: 'Interactive Google Sign-In is unavailable on this platform.',
        );
      }
      final account = await GoogleSignIn.instance.authenticate();
      _currentUser = account;
      return GoogleSignInResult(
        account: GoogleAccountInfo(
          name: (account.displayName != null && account.displayName!.isNotEmpty)
              ? account.displayName!
              : account.email.split('@').first,
          email: account.email,
        ),
        message: 'Connected to ${account.email}',
      );
    } catch (e) {
      return GoogleSignInResult(
        message:
            'Google Sign-In needs OAuth SHA-1 setup in Cloud Console (or use Preview Demo Account). Error: $e',
      );
    }
  }

  Future<String> uploadToDriveAppData({
    required GoogleAccountInfo account,
    required String jsonPayload,
  }) async {
    try {
      final user = _currentUser;
      if (user == null) {
        return 'Saved locally (re-sign in to sync to Drive).';
      }
      final authz =
          await user.authorizationClient.authorizeScopes(_driveScopes);
      final token = authz.accessToken;
      final headers = {'Authorization': 'Bearer $token'};

      // Check for existing backup file inside hidden appDataFolder
      final listUri = Uri.parse(
        'https://www.googleapis.com/drive/v3/files?spaces=appDataFolder&q=name%3D%27$_backupFileName%27&fields=files(id,name)',
      );
      final listRes = await http.get(listUri, headers: headers);
      String? existingId;
      if (listRes.statusCode == 200) {
        final decoded = jsonDecode(listRes.body) as Map<String, dynamic>;
        final files = (decoded['files'] as List<dynamic>? ?? []);
        if (files.isNotEmpty) {
          existingId = (files.first as Map)['id']?.toString();
        }
      }

      if (existingId != null) {
        final patchUri = Uri.parse(
          'https://www.googleapis.com/upload/drive/v3/files/$existingId?uploadType=media',
        );
        final res = await http.patch(
          patchUri,
          headers: {
            ...headers,
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonPayload,
        );
        return res.statusCode < 300
            ? 'Synced to Google Drive AppData!'
            : 'Saved locally (Drive returned ${res.statusCode}).';
      }

      const boundary = 'khata_boundary_7f9c';
      final metadata = jsonEncode({
        'name': _backupFileName,
        'parents': ['appDataFolder'],
        'mimeType': 'application/json',
      });
      final body = '--$boundary\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '$metadata\r\n'
          '--$boundary\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '$jsonPayload\r\n'
          '--$boundary--';

      final uploadUri = Uri.parse(
        'https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart',
      );
      final res = await http.post(
        uploadUri,
        headers: {
          ...headers,
          'Content-Type': 'multipart/related; boundary=$boundary',
        },
        body: utf8.encode(body),
      );
      return res.statusCode < 300
          ? 'Uploaded to Google Drive AppData!'
          : 'Saved locally (Drive returned ${res.statusCode}).';
    } catch (e) {
      return 'Snapshot saved locally (Drive unavailable: $e).';
    }
  }

  Future<void> signOut() async {
    _currentUser = null;
    try {
      if (_initialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Ignore sign-out errors when offline.
    }
  }

  Future<void> shareJsonBackup(String jsonPayload) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/khata_pro_backup.json');
    await file.writeAsString(jsonPayload, encoding: utf8);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Khata Pro JSON Backup',
        text: 'Khata Pro offline backup file',
      ),
    );
  }
}
