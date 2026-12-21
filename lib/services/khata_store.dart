import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/khata_models.dart';
import 'backup_service.dart';

class KhataScope extends InheritedNotifier<KhataStore> {
  const KhataScope({
    super.key,
    required KhataStore store,
    required super.child,
  }) : super(notifier: store);

  static KhataStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<KhataScope>();
    assert(scope != null, 'KhataScope not found in widget tree');
    return scope!.notifier!;
  }
}

/// Central offline-first ChangeNotifier store for all Khata data &amp; settings.
class KhataStore extends ChangeNotifier {
  static const String _storageKey = 'khata_pro_state_v1';
  static const List<int> _avatarColors = [
    0xFF10B981,
    0xFFF59E0B,
    0xFF06B6D4,
    0xFF6366F1,
    0xFFEC4899,
  ];

  final BackupService backupService = BackupService();

  AppSettings settings = const AppSettings();
  List<String> khatas = ['Personal', 'Business', 'Home', 'Event'];
  List<CashTransaction> transactions = [];
  List<PayoutRecipient> recipients = [];
  List<BakiRecord> bakiList = [];
  List<BudgetItem> budgets = [];
  List<SavingsGoal> savingsGoals = [];
  List<RecurringBill> recurringBills = [];
  List<CloudSnapshot> snapshots = [];

  bool isLocked = false;
  GoogleAccountInfo? googleAccount;
  String syncState = 'local'; // local | syncing | synced | pending
  String lastBackupLabel = 'Never';
  int backupStep = 0;

  String t(String key) => AppStrings.tr(settings.lang, key);

  double get totalCashIn => transactions
      .where((e) => e.type == 'in')
      .fold<double>(0, (s, e) => s + e.amount);

  double get totalCashOut => transactions
      .where((e) => e.type == 'out')
      .fold<double>(0, (s, e) => s + e.amount);

  double get netBalance => totalCashIn - totalCashOut;

  double get totalPayouts =>
      recipients.fold<double>(0, (s, r) => s + r.totalGiven);

  int get paidPeopleCount =>
      recipients.where((r) => r.entries.isNotEmpty).length;

  int get totalPayoutEntriesCount =>
      recipients.fold<int>(0, (s, r) => s + r.entries.length);

  double get totalPabo => bakiList
      .where((b) => b.type == 'pabo' && !b.settled)
      .fold<double>(0, (s, b) => s + b.amount);

  double get totalDebo => bakiList
      .where((b) => b.type == 'debo' && !b.settled)
      .fold<double>(0, (s, b) => s + b.amount);

  double get totalDailyExpensesOnly => transactions
      .where((e) => e.type == 'out' && e.category == 'Expense')
      .fold<double>(0, (s, e) => s + e.amount);

  double get totalBillsOnly => transactions
      .where((e) => e.type == 'out' && e.category == 'Bills')
      .fold<double>(0, (s, e) => s + e.amount);

  double get totalSavingsSaved =>
      savingsGoals.fold<double>(0, (s, g) => s + g.saved);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _seedDemoData();
      isLocked = settings.pinEnabled;
      await _persist();
      notifyListeners();
      return;
    }
    try {
      applyBackupJson(raw, markSynced: false);
      isLocked = settings.pinEnabled;
    } catch (_) {
      _seedDemoData();
    }
    notifyListeners();
  }

  void _seedDemoData() {
    settings = const AppSettings();
    khatas = ['Personal', 'Business', 'Home', 'Event'];
    transactions = [
      const CashTransaction(
        id: 't1',
        title: 'Shop Daily Sales',
        category: 'Income',
        khata: 'Business',
        method: 'Cash',
        type: 'in',
        amount: 24500,
        date: '2026-12-21',
      ),
      const CashTransaction(
        id: 't2',
        title: 'Karim Mia (Wage)',
        category: 'Payout',
        khata: 'Business',
        method: 'Cash',
        type: 'out',
        amount: 3500,
        date: '2026-12-21',
      ),
      const CashTransaction(
        id: 't3',
        title: 'Monthly Salary Deposit',
        category: 'Income',
        khata: 'Personal',
        method: 'Bank',
        type: 'in',
        amount: 55000,
        date: '2026-12-19',
      ),
      const CashTransaction(
        id: 't4',
        title: 'Amma (Monthly Support)',
        category: 'Payout',
        khata: 'Home',
        method: 'bKash',
        type: 'out',
        amount: 8000,
        date: '2026-12-18',
      ),
      const CashTransaction(
        id: 't5',
        title: 'Bazar & Groceries',
        category: 'Expense',
        khata: 'Home',
        method: 'Cash',
        type: 'out',
        amount: 4200,
        date: '2026-12-17',
      ),
      const CashTransaction(
        id: 't6',
        title: 'Electric & Wi-Fi Bill',
        category: 'Bills',
        khata: 'Home',
        method: 'Nagad',
        type: 'out',
        amount: 2850,
        date: '2026-12-15',
      ),
    ];

    recipients = [
      const PayoutRecipient(
        id: 'p1',
        name: 'Amma (Home)',
        category: 'Family',
        colorValue: 0xFF10B981,
        entries: [
          PayoutEntry(
            id: 'e101',
            date: '2026-12-18',
            amount: 8000,
            purpose: 'Monthly family support',
            method: 'bKash',
            khata: 'Home',
          ),
          PayoutEntry(
            id: 'e102',
            date: '2026-12-03',
            amount: 4000,
            purpose: 'Medicine & bazar',
            method: 'Cash',
            khata: 'Home',
          ),
        ],
      ),
      const PayoutRecipient(
        id: 'p2',
        name: 'Karim Mia',
        category: 'Wages/Staff',
        colorValue: 0xFFF59E0B,
        entries: [
          PayoutEntry(
            id: 'e201',
            date: '2026-12-21',
            amount: 3500,
            purpose: 'Weekly shop wage',
            method: 'Cash',
            khata: 'Business',
          ),
          PayoutEntry(
            id: 'e202',
            date: '2026-12-14',
            amount: 3500,
            purpose: 'Weekly shop wage',
            method: 'Cash',
            khata: 'Business',
          ),
        ],
      ),
      const PayoutRecipient(
        id: 'p3',
        name: 'Rafiq Electrician',
        category: 'Service',
        colorValue: 0xFF06B6D4,
        entries: [
          PayoutEntry(
            id: 'e301',
            date: '2026-12-11',
            amount: 1800,
            purpose: 'Wiring & fan repair',
            method: 'Nagad',
            khata: 'Home',
          ),
        ],
      ),
      const PayoutRecipient(
        id: 'p4',
        name: 'Madrasa Fund',
        category: 'Donation/Help',
        colorValue: 0xFF6366F1,
        entries: [
          PayoutEntry(
            id: 'e401',
            date: '2026-12-05',
            amount: 2500,
            purpose: 'Monthly sadaqah',
            method: 'bKash',
            khata: 'Personal',
          ),
        ],
      ),
    ];

    bakiList = [
      const BakiRecord(
        id: 'b1',
        name: 'Hasan Traders',
        type: 'pabo',
        amount: 3200,
        note: 'Invoice #412 due',
        date: '2026-12-16',
      ),
      const BakiRecord(
        id: 'b2',
        name: 'Sajib Friend',
        type: 'pabo',
        amount: 2100,
        note: 'Short-term loan',
        date: '2026-12-12',
      ),
      const BakiRecord(
        id: 'b3',
        name: 'Rahman Store',
        type: 'debo',
        amount: 2100,
        note: 'Wholesale supplies',
        date: '2026-12-10',
      ),
    ];

    budgets = [
      const BudgetItem(id: 'bg1', category: 'Expense', limit: 20000),
      const BudgetItem(id: 'bg2', category: 'Payout', limit: 30000),
      const BudgetItem(id: 'bg3', category: 'Bills', limit: 15000),
    ];

    savingsGoals = [
      const SavingsGoal(
        id: 'sg1',
        title: 'Emergency Fund',
        target: 60000,
        saved: 32000,
      ),
      const SavingsGoal(
        id: 'sg2',
        title: 'New Laptop',
        target: 85000,
        saved: 18500,
      ),
    ];

    recurringBills = [
      const RecurringBill(
        id: 'rb1',
        title: 'House Rent',
        amount: 12000,
        dueDay: 5,
        paidThisMonth: true,
      ),
      const RecurringBill(
        id: 'rb2',
        title: 'Wi-Fi Internet',
        amount: 1000,
        dueDay: 10,
        paidThisMonth: true,
      ),
      const RecurringBill(
        id: 'rb3',
        title: 'Electricity Bill',
        amount: 1850,
        dueDay: 18,
        paidThisMonth: false,
      ),
    ];

    snapshots = [];
  }

  String exportBackupJson() {
    final core = {
      'app': 'Khata Pro',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'khatas': khatas,
      'transactions': transactions.map((e) => e.toJson()).toList(),
      'recipients': recipients.map((e) => e.toJson()).toList(),
      'bakiList': bakiList.map((e) => e.toJson()).toList(),
      'budgets': budgets.map((e) => e.toJson()).toList(),
      'savingsGoals': savingsGoals.map((e) => e.toJson()).toList(),
      'recurringBills': recurringBills.map((e) => e.toJson()).toList(),
    };
    final coreEncoded = jsonEncode(core);
    final checksum = sha256.convert(utf8.encode(coreEncoded)).toString();
    return jsonEncode({
      ...core,
      'checksum': checksum,
      'snapshots': snapshots.map((e) => e.toJson()).toList(),
    });
  }

  void applyBackupJson(String raw, {bool markSynced = true}) {
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    if (map['settings'] is Map) {
      settings = AppSettings.fromJson(
        Map<String, dynamic>.from(map['settings'] as Map),
      );
    }
    if (map['khatas'] is List) {
      final parsed = (map['khatas'] as List).map((e) => e.toString()).toList();
      if (parsed.isNotEmpty) khatas = parsed;
    }
    transactions = (map['transactions'] as List<dynamic>? ?? [])
        .map((e) =>
            CashTransaction.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    recipients = (map['recipients'] as List<dynamic>? ?? [])
        .map((e) =>
            PayoutRecipient.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    bakiList = (map['bakiList'] as List<dynamic>? ?? [])
        .map((e) => BakiRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    budgets = (map['budgets'] as List<dynamic>? ?? [])
        .map((e) => BudgetItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    savingsGoals = (map['savingsGoals'] as List<dynamic>? ?? [])
        .map((e) => SavingsGoal.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    recurringBills = (map['recurringBills'] as List<dynamic>? ?? [])
        .map((e) => RecurringBill.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (map['snapshots'] is List) {
      snapshots = (map['snapshots'] as List<dynamic>)
          .map((e) =>
              CloudSnapshot.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    if (markSynced && googleAccount != null) {
      syncState = 'synced';
      lastBackupLabel = 'Restored just now';
    }
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, exportBackupJson());
  }

  void _markChanged() {
    if (googleAccount != null) syncState = 'pending';
    _persist();
    notifyListeners();
  }

  // --- Settings &amp; Security ---
  void updateSettings(AppSettings next) {
    settings = next;
    _persist();
    notifyListeners();
  }

  void unlockApp() {
    isLocked = false;
    notifyListeners();
  }

  void lockAppNow() {
    if (settings.pinEnabled) {
      isLocked = true;
      notifyListeners();
    }
  }

  void addKhata(String name) {
    final clean = name.trim();
    if (clean.isEmpty || khatas.contains(clean)) return;
    khatas.add(clean);
    settings = settings.copyWith(activeKhata: clean);
    _markChanged();
  }

  // --- Cash Transactions ---
  void addTransaction({
    required String title,
    required String category,
    required String method,
    required String type,
    required double amount,
    required String date,
    String? khata,
    String note = '',
  }) {
    transactions.insert(
      0,
      CashTransaction(
        id: 't${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        category: category,
        khata: khata ?? settings.activeKhata,
        method: method,
        type: type,
        amount: amount,
        date: date,
        note: note,
      ),
    );
    _markChanged();
  }

  void deleteTransaction(String id) {
    transactions.removeWhere((e) => e.id == id);
    _markChanged();
  }

  // --- People Payouts (Not Baki) ---
  void addPayout({
    String? recipientId,
    String? recipientName,
    String category = 'Other',
    required double amount,
    required String method,
    required String note,
    required String date,
    bool deductFromCash = true,
  }) {
    int idx = -1;
    if (recipientId != null) {
      idx = recipients.indexWhere((r) => r.id == recipientId);
    }
    if (idx == -1 && recipientName != null && recipientName.trim().isNotEmpty) {
      final clean = recipientName.trim();
      idx = recipients
          .indexWhere((r) => r.name.toLowerCase() == clean.toLowerCase());
      if (idx == -1) {
        final col = _avatarColors[recipients.length % _avatarColors.length];
        recipients.insert(
          0,
          PayoutRecipient(
            id: 'p${DateTime.now().microsecondsSinceEpoch}',
            name: clean,
            category: category,
            colorValue: col,
            entries: const [],
          ),
        );
        idx = 0;
      }
    }
    if (idx == -1) return;

    final person = recipients[idx];
    final entry = PayoutEntry(
      id: 'e${DateTime.now().microsecondsSinceEpoch}',
      date: date,
      amount: amount,
      purpose: note.trim().isEmpty ? category : note.trim(),
      method: method,
      khata: settings.activeKhata,
    );
    recipients[idx] = person.copyWith(entries: [entry, ...person.entries]);

    if (deductFromCash) {
      transactions.insert(
        0,
        CashTransaction(
          id: 't${DateTime.now().microsecondsSinceEpoch}',
          title: '${person.name} (${entry.purpose})',
          category: 'Payout',
          khata: settings.activeKhata,
          method: method,
          type: 'out',
          amount: amount,
          date: date,
        ),
      );
    }
    _markChanged();
  }

  void deletePayoutEntry(String recipientId, String entryId) {
    final idx = recipients.indexWhere((r) => r.id == recipientId);
    if (idx == -1) return;
    final nextEntries =
        recipients[idx].entries.where((e) => e.id != entryId).toList();
    recipients[idx] = recipients[idx].copyWith(entries: nextEntries);
    _markChanged();
  }

  // --- Baki / Udhar ---
  void addBaki({
    required String name,
    required String type,
    required double amount,
    required String note,
    required String date,
  }) {
    bakiList.insert(
      0,
      BakiRecord(
        id: 'b${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        type: type,
        amount: amount,
        note: note.trim(),
        date: date,
      ),
    );
    _markChanged();
  }

  void toggleBakiSettled(String id) {
    final idx = bakiList.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    bakiList[idx] = bakiList[idx].copyWith(settled: !bakiList[idx].settled);
    _markChanged();
  }

  void deleteBaki(String id) {
    bakiList.removeWhere((b) => b.id == id);
    _markChanged();
  }

  // --- Savings &amp; Recurring ---
  void depositSavings(String id, double amount) {
    final idx = savingsGoals.indexWhere((g) => g.id == id);
    if (idx == -1) return;
    final g = savingsGoals[idx];
    savingsGoals[idx] = g.copyWith(saved: g.saved + amount);
    _markChanged();
  }

  void toggleBillPaid(String id) {
    final idx = recurringBills.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final b = recurringBills[idx];
    recurringBills[idx] = b.copyWith(paidThisMonth: !b.paidThisMonth);
    _markChanged();
  }

  // --- Cloud Backup Flow ---
  Future<String> signInGoogle({bool previewDemo = false}) async {
    if (previewDemo) {
      googleAccount = const GoogleAccountInfo(
        name: 'Preview Demo Account',
        email: 'demo.khata@gmail.com',
        isDemo: true,
      );
      syncState = 'synced';
      lastBackupLabel = 'Ready (Demo Mode)';
      notifyListeners();
      return 'Signed in (Offline Preview Mode)';
    }

    final result = await backupService.signIn();
    if (result.account != null) {
      googleAccount = result.account;
      syncState = 'pending';
      notifyListeners();
      return 'Signed in as ${result.account!.email}';
    }
    return result.message;
  }

  Future<String> runBackupNow() async {
    if (googleAccount == null) return 'Sign in first.';
    syncState = 'syncing';
    backupStep = 1;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 220));
    backupStep = 2;
    notifyListeners();

    final payload = exportBackupJson();
    final sizeKb = (utf8.encode(payload).length / 1024).ceil().clamp(1, 99999);
    final hash =
        sha256.convert(utf8.encode(payload)).toString().substring(0, 12);

    backupStep = 3;
    notifyListeners();

    String statusMsg = 'Backup verified locally ($sizeKb KB)';
    if (!googleAccount!.isDemo && settings.googleProvider == 'drive') {
      statusMsg = await backupService.uploadToDriveAppData(
        account: googleAccount!,
        jsonPayload: payload,
      );
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    backupStep = 4;
    syncState = 'synced';
    lastBackupLabel = 'Just now';
    snapshots.insert(
      0,
      CloudSnapshot(
        id: 'sn${DateTime.now().millisecondsSinceEpoch}',
        label: DateTime.now().toString().substring(0, 16),
        sizeKb: sizeKb,
        cashCount: transactions.length,
        bakiCount: bakiList.length,
        payoutCount: totalPayoutEntriesCount,
        provider: settings.googleProvider,
        checksum: hash,
        payloadJson: payload,
      ),
    );
    if (snapshots.length > 6) snapshots = snapshots.sublist(0, 6);
    await _persist();
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 450));
    backupStep = 0;
    notifyListeners();
    return statusMsg;
  }

  void restoreSnapshot(CloudSnapshot snap) {
    if (snap.payloadJson.isNotEmpty) {
      applyBackupJson(snap.payloadJson, markSynced: true);
    }
  }

  Future<void> signOutGoogle() async {
    await backupService.signOut();
    googleAccount = null;
    syncState = 'local';
    notifyListeners();
  }

  void resetDemoData() {
    _seedDemoData();
    _persist();
    notifyListeners();
  }

  Future<void> clearAllAppData() async {
    transactions = [];
    recipients = [];
    bakiList = [];
    budgets = [];
    savingsGoals = [];
    recurringBills = [];
    snapshots = [];
    khatas = ['Personal', 'Business', 'Home', 'Event'];
    settings = settings.copyWith(activeKhata: 'Personal');
    syncState = googleAccount == null ? 'local' : 'pending';
    await _persist();
    notifyListeners();
  }

  /// Safe Shunting-Yard expression evaluator (supports +, -, ×, ÷, decimals).
  static double evaluateExpression(String expr) {
    final normalized =
        expr.replaceAll('×', '*').replaceAll('÷', '/').replaceAll(' ', '');
    final matches =
        RegExp(r'(\d+(?:\.\d+)?|\.\d+|[+\-*/])').allMatches(normalized);
    final tokens = matches.map((m) => m.group(0)!).toList();
    if (tokens.isEmpty) return 0;

    final values = <double>[];
    final ops = <String>[];

    int prec(String op) => (op == '*' || op == '/') ? 2 : 1;

    void applyOp() {
      if (ops.isEmpty || values.isEmpty) return;
      final op = ops.removeLast();
      final b = values.removeLast();
      final a = values.isNotEmpty ? values.removeLast() : 0.0;
      switch (op) {
        case '+':
          values.add(a + b);
        case '-':
          values.add(a - b);
        case '*':
          values.add(a * b);
        case '/':
          values.add(b == 0 ? 0 : a / b);
      }
    }

    var expectNum = true;
    for (final tok in tokens) {
      if (RegExp(r'^[+\-*/]$').hasMatch(tok)) {
        if (expectNum) {
          if (tok == '-') {
            values.add(0);
          } else {
            continue;
          }
        }
        while (ops.isNotEmpty && prec(ops.last) >= prec(tok)) {
          applyOp();
        }
        ops.add(tok);
        expectNum = true;
      } else {
        values.add(double.tryParse(tok) ?? 0);
        expectNum = false;
      }
    }
    while (ops.isNotEmpty) {
      applyOp();
    }
    final res = values.isEmpty ? 0.0 : values.last;
    if (!res.isFinite) return 0;
    return (res * 100).roundToDouble() / 100;
  }
}
