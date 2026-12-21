import 'package:flutter/material.dart';

import '../models/khata_models.dart';
import '../services/khata_store.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showChangePinDialog(BuildContext context, KhataStore store) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('changePin')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New 4-Digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().length == 4) {
                store.updateSettings(
                  store.settings.copyWith(pinCode: ctrl.text.trim()),
                );
                Navigator.of(ctx).pop();
                _toast('PIN updated successfully!');
              }
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showAddKhataDialog(BuildContext context, KhataStore store) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('addKhata')),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'e.g. Shop #2 / Travel'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              store.addKhata(ctrl.text);
              Navigator.of(ctx).pop();
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showImportJsonDialog(BuildContext context, KhataStore store) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('jsonImport')),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'Paste backup JSON here'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              try {
                store.applyBackupJson(ctrl.text.trim());
                Navigator.of(ctx).pop();
                _toast('Backup restored successfully!');
              } catch (e) {
                _toast('Invalid JSON backup: $e');
              }
            },
            child: Text(store.t('restore')),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearAllAppData(
    BuildContext context,
    KhataStore store,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('clearAppDataTitle')),
        content: Text(store.t('clearAppDataWarning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.expenseRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(store.t('clearAppDataAction')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await store.clearAllAppData();
      _toast(store.t('clearAppDataSuccess'));
    } catch (error) {
      final failureMessage = store.t('clearAppDataFailure');
      _toast('$failureMessage: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final s = store.settings;
    final accent = Theme.of(context).colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. GOOGLE ACCOUNT SIGN-IN &amp; CLOUD BACKUP
        KhataCard(
          borderColor: store.googleAccount != null
              ? accent.withValues(alpha: 0.45)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.cloud_sync_rounded, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      store.t('googleBackup'),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (store.googleAccount == null) ...[
                const Text(
                  'Back up Cash, Baki, and People Payouts securely to Google Drive AppData.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () async {
                    final msg = await store.signInGoogle(previewDemo: false);
                    _toast(msg);
                  },
                  icon: const Icon(Icons.login_rounded),
                  label: Text(store.t('signInGoogle')),
                ),
                const SizedBox(height: 6),
                OutlinedButton(
                  onPressed: () async {
                    final msg = await store.signInGoogle(previewDemo: true);
                    _toast(msg);
                  },
                  child: Text(store.t('demoSignIn')),
                ),
              ] else ...[
                Text(
                  '${store.googleAccount!.name} • ${store.googleAccount!.email}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Last backup: ${store.lastBackupLabel}',
                  style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final msg = await store.runBackupNow();
                          _toast(msg);
                        },
                        child: Text(store.t('backupNow')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await store.signOutGoogle();
                          _toast('Signed out safely. Offline data kept.');
                        },
                        child: Text(store.t('signOut')),
                      ),
                    ),
                  ],
                ),
                if (store.backupStep > 0) ...[
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: store.backupStep / 4),
                ],
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(store.t('autoBackup')),
                  value: s.googleAutoBackup,
                  onChanged: (v) =>
                      store.updateSettings(s.copyWith(googleAutoBackup: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(store.t('wifiOnly')),
                  value: s.googleWifiOnly,
                  onChanged: (v) =>
                      store.updateSettings(s.copyWith(googleWifiOnly: v)),
                ),
                if (store.snapshots.isNotEmpty) ...[
                  const Divider(),
                  ...store.snapshots.take(3).map(
                        (sn) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text('${sn.label} (${sn.sizeKb} KB)'),
                          subtitle: Text(
                            'Cash ${sn.cashCount} • Baki ${sn.bakiCount} • Payouts ${sn.payoutCount}',
                          ),
                          trailing: TextButton(
                            onPressed: () {
                              store.restoreSnapshot(sn);
                              _toast('Snapshot restored!');
                            },
                            child: Text(store.t('restore')),
                          ),
                        ),
                      ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. IN-APP APPEARANCE &amp; THEME PICKER (Dark / Light / AMOLED + 4 Accents)
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.t('appearance'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _themePreviewCard(
                      label: 'Dark',
                      bg: const Color(0xFF0B1220),
                      box: const Color(0xFF141E33),
                      active: !s.followSystem &&
                          s.themeChoice == AppThemeChoice.dark,
                      onTap: () => store.updateSettings(
                        s.copyWith(
                          followSystem: false,
                          themeChoice: AppThemeChoice.dark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _themePreviewCard(
                      label: 'Light',
                      bg: const Color(0xFFF4F6FA),
                      box: Colors.white,
                      active: !s.followSystem &&
                          s.themeChoice == AppThemeChoice.light,
                      onTap: () => store.updateSettings(
                        s.copyWith(
                          followSystem: false,
                          themeChoice: AppThemeChoice.light,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _themePreviewCard(
                      label: 'AMOLED',
                      bg: Colors.black,
                      box: const Color(0xFF121215),
                      active: !s.followSystem &&
                          s.themeChoice == AppThemeChoice.amoled,
                      onTap: () => store.updateSettings(
                        s.copyWith(
                          followSystem: false,
                          themeChoice: AppThemeChoice.amoled,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(store.t('followSystem')),
                value: s.followSystem,
                onChanged: (v) =>
                    store.updateSettings(s.copyWith(followSystem: v)),
              ),
              const SizedBox(height: 6),
              Text(store.t('accentColor'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
              Row(
                children: AppTheme.accents.map((a) {
                  final active = s.accentKey == a.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: () =>
                          store.updateSettings(s.copyWith(accentKey: a.key)),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: a.primary,
                          shape: BoxShape.circle,
                          border: active
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  width: 3,
                                )
                              : null,
                        ),
                        child: active
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 18)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(store.t('homeLayout'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _layoutChip(store, HomeLayoutChoice.bento, 'Fintech Bento'),
                  _layoutChip(store, HomeLayoutChoice.ledger, 'Khata Ledger'),
                  _layoutChip(store, HomeLayoutChoice.calc, 'Calculator First'),
                  _layoutChip(store, HomeLayoutChoice.multi, 'Multi-Khata Deck'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. SECURITY &amp; PIN LOCK
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(store.t('security'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(store.t('pinToggle')),
                value: s.pinEnabled,
                onChanged: (v) =>
                    store.updateSettings(s.copyWith(pinEnabled: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(store.t('biometricToggle')),
                value: s.biometricEnabled,
                onChanged: (v) =>
                    store.updateSettings(s.copyWith(biometricEnabled: v)),
              ),
              OutlinedButton.icon(
                onPressed: () => _showChangePinDialog(context, store),
                icon: const Icon(Icons.pin_rounded, size: 18),
                label: Text(store.t('changePin')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. MULTI-KHATA MANAGER
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(store.t('khataBooks'),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800)),
                  TextButton(
                    onPressed: () => _showAddKhataDialog(context, store),
                    child: Text(store.t('addKhata')),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: store.khatas
                    .map(
                      (k) => ChoiceChip(
                        label: Text(k),
                        selected: s.activeKhata == k,
                        onSelected: (_) =>
                            store.updateSettings(s.copyWith(activeKhata: k)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 5. LOCAL DATA &amp; REPORTS
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf_rounded),
                title: Text(store.t('pdfStatement')),
                onTap: () => PdfService.exportMonthlyStatement(store),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download_rounded),
                title: Text(store.t('jsonExport')),
                onTap: () => store.backupService
                    .shareJsonBackup(store.exportBackupJson()),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restore_rounded),
                title: Text(store.t('jsonImport')),
                onTap: () => _showImportJsonDialog(context, store),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_forever_rounded,
                    color: AppTheme.expenseRed),
                title: Text(
                  store.t('clearAppData'),
                  style: const TextStyle(color: AppTheme.expenseRed),
                ),
                onTap: () => _confirmClearAllAppData(context, store),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restart_alt_rounded,
                    color: AppTheme.expenseRed),
                title: Text(
                  store.t('resetDemo'),
                  style: const TextStyle(color: AppTheme.expenseRed),
                ),
                onTap: () {
                  store.resetDemoData();
                  _toast('Demo data restored.');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _themePreviewCard({
    required String label,
    required Color bg,
    required Color box,
    required bool active,
    required VoidCallback onTap,
  }) {
    final accent = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? accent : Colors.grey.withValues(alpha: 0.3),
            width: active ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 6,
                    width: 34,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 14,
                          decoration: BoxDecoration(
                            color: box,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Container(
                          height: 14,
                          decoration: BoxDecoration(
                            color: box,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _layoutChip(KhataStore store, HomeLayoutChoice choice, String label) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11.5)),
      selected: store.settings.homeLayout == choice,
      onSelected: (_) =>
          store.updateSettings(store.settings.copyWith(homeLayout: choice)),
    );
  }
}
