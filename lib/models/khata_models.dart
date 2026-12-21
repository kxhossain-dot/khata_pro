enum AppThemeChoice { dark, light, amoled }

enum HomeLayoutChoice { bento, ledger, calc, multi }

class CashTransaction {
  const CashTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.khata,
    required this.method,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final String category; // Income | Expense | Payout | Bills
  final String khata;
  final String method; // Cash | bKash | Nagad | Bank
  final String type; // in | out
  final double amount;
  final String date; // YYYY-MM-DD
  final String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'khata': khata,
        'method': method,
        'type': type,
        'amount': amount,
        'date': date,
        'note': note,
      };

  factory CashTransaction.fromJson(Map<String, dynamic> json) =>
      CashTransaction(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        category: (json['category'] ?? 'Expense').toString(),
        khata: (json['khata'] ?? 'Personal').toString(),
        method: (json['method'] ?? 'Cash').toString(),
        type: (json['type'] ?? 'out').toString(),
        amount: (json['amount'] as num? ?? 0).toDouble(),
        date: (json['date'] ?? '').toString(),
        note: (json['note'] ?? '').toString(),
      );
}

class PayoutEntry {
  const PayoutEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.purpose,
    required this.method,
    required this.khata,
  });

  final String id;
  final String date;
  final double amount;
  final String purpose;
  final String method;
  final String khata;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'amount': amount,
        'purpose': purpose,
        'method': method,
        'khata': khata,
      };

  factory PayoutEntry.fromJson(Map<String, dynamic> json) => PayoutEntry(
        id: json['id'].toString(),
        date: (json['date'] ?? '').toString(),
        amount: (json['amount'] as num? ?? 0).toDouble(),
        purpose: (json['purpose'] ?? '').toString(),
        method: (json['method'] ?? 'Cash').toString(),
        khata: (json['khata'] ?? 'Personal').toString(),
      );
}

class PayoutRecipient {
  const PayoutRecipient({
    required this.id,
    required this.name,
    required this.category,
    required this.colorValue,
    required this.entries,
  });

  final String id;
  final String name;
  final String category; // Wages/Staff | Family | Service | Donation/Help | Gift | Other
  final int colorValue;
  final List<PayoutEntry> entries;

  double get totalGiven =>
      entries.fold<double>(0, (sum, e) => sum + e.amount);

  PayoutEntry? get lastEntry {
    if (entries.isEmpty) return null;
    return entries.reduce(
      (latest, e) => e.date.compareTo(latest.date) >= 0 ? e : latest,
    );
  }

  PayoutRecipient copyWith({
    String? name,
    String? category,
    int? colorValue,
    List<PayoutEntry>? entries,
  }) =>
      PayoutRecipient(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        colorValue: colorValue ?? this.colorValue,
        entries: entries ?? this.entries,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'colorValue': colorValue,
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  factory PayoutRecipient.fromJson(Map<String, dynamic> json) =>
      PayoutRecipient(
        id: json['id'].toString(),
        name: (json['name'] ?? '').toString(),
        category: (json['category'] ?? 'Other').toString(),
        colorValue: (json['colorValue'] as num? ?? 0xFFF59E0B).toInt(),
        entries: (json['entries'] as List<dynamic>? ?? [])
            .map((e) => PayoutEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class BakiRecord {
  const BakiRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
    this.settled = false,
  });

  final String id;
  final String name;
  final String type; // pabo | debo
  final double amount;
  final String note;
  final String date;
  final bool settled;

  BakiRecord copyWith({bool? settled}) => BakiRecord(
        id: id,
        name: name,
        type: type,
        amount: amount,
        note: note,
        date: date,
        settled: settled ?? this.settled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'amount': amount,
        'note': note,
        'date': date,
        'settled': settled,
      };

  factory BakiRecord.fromJson(Map<String, dynamic> json) => BakiRecord(
        id: json['id'].toString(),
        name: (json['name'] ?? '').toString(),
        type: (json['type'] ?? 'pabo').toString(),
        amount: (json['amount'] as num? ?? 0).toDouble(),
        note: (json['note'] ?? '').toString(),
        date: (json['date'] ?? '').toString(),
        settled: json['settled'] == true,
      );
}

class BudgetItem {
  const BudgetItem({
    required this.id,
    required this.category,
    required this.limit,
  });

  final String id;
  final String category;
  final double limit;

  Map<String, dynamic> toJson() => {'id': id, 'category': category, 'limit': limit};

  factory BudgetItem.fromJson(Map<String, dynamic> json) => BudgetItem(
        id: json['id'].toString(),
        category: (json['category'] ?? '').toString(),
        limit: (json['limit'] as num? ?? 0).toDouble(),
      );
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.target,
    required this.saved,
  });

  final String id;
  final String title;
  final double target;
  final double saved;

  SavingsGoal copyWith({double? saved}) => SavingsGoal(
        id: id,
        title: title,
        target: target,
        saved: saved ?? this.saved,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target': target,
        'saved': saved,
      };

  factory SavingsGoal.fromJson(Map<String, dynamic> json) => SavingsGoal(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        target: (json['target'] as num? ?? 1).toDouble(),
        saved: (json['saved'] as num? ?? 0).toDouble(),
      );
}

class RecurringBill {
  const RecurringBill({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDay,
    this.paidThisMonth = false,
  });

  final String id;
  final String title;
  final double amount;
  final int dueDay;
  final bool paidThisMonth;

  RecurringBill copyWith({bool? paidThisMonth}) => RecurringBill(
        id: id,
        title: title,
        amount: amount,
        dueDay: dueDay,
        paidThisMonth: paidThisMonth ?? this.paidThisMonth,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'dueDay': dueDay,
        'paidThisMonth': paidThisMonth,
      };

  factory RecurringBill.fromJson(Map<String, dynamic> json) => RecurringBill(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        amount: (json['amount'] as num? ?? 0).toDouble(),
        dueDay: (json['dueDay'] as num? ?? 1).toInt(),
        paidThisMonth: json['paidThisMonth'] == true,
      );
}

class CloudSnapshot {
  const CloudSnapshot({
    required this.id,
    required this.label,
    required this.sizeKb,
    required this.cashCount,
    required this.bakiCount,
    required this.payoutCount,
    required this.provider,
    required this.checksum,
    this.payloadJson = '',
  });

  final String id;
  final String label;
  final int sizeKb;
  final int cashCount;
  final int bakiCount;
  final int payoutCount;
  final String provider;
  final String checksum;
  final String payloadJson;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'sizeKb': sizeKb,
        'cashCount': cashCount,
        'bakiCount': bakiCount,
        'payoutCount': payoutCount,
        'provider': provider,
        'checksum': checksum,
        'payloadJson': payloadJson,
      };

  factory CloudSnapshot.fromJson(Map<String, dynamic> json) => CloudSnapshot(
        id: json['id'].toString(),
        label: (json['label'] ?? '').toString(),
        sizeKb: (json['sizeKb'] as num? ?? 0).toInt(),
        cashCount: (json['cashCount'] as num? ?? 0).toInt(),
        bakiCount: (json['bakiCount'] as num? ?? 0).toInt(),
        payoutCount: (json['payoutCount'] as num? ?? 0).toInt(),
        provider: (json['provider'] ?? 'drive').toString(),
        checksum: (json['checksum'] ?? '').toString(),
        payloadJson: (json['payloadJson'] ?? '').toString(),
      );
}

class AppSettings {
  const AppSettings({
    this.themeChoice = AppThemeChoice.dark,
    this.followSystem = false,
    this.accentKey = 'emerald',
    this.lang = 'en',
    this.homeLayout = HomeLayoutChoice.bento,
    this.activeKhata = 'Personal',
    this.pinEnabled = false,
    this.pinCode = '1234',
    this.biometricEnabled = true,
    this.googleProvider = 'drive',
    this.googleAutoBackup = true,
    this.googleFrequency = 'daily',
    this.googleWifiOnly = true,
    this.googleEncrypt = true,
    this.googleIncludeReceipts = true,
  });

  final AppThemeChoice themeChoice;
  final bool followSystem;
  final String accentKey;
  final String lang;
  final HomeLayoutChoice homeLayout;
  final String activeKhata;
  final bool pinEnabled;
  final String pinCode;
  final bool biometricEnabled;
  final String googleProvider;
  final bool googleAutoBackup;
  final String googleFrequency;
  final bool googleWifiOnly;
  final bool googleEncrypt;
  final bool googleIncludeReceipts;

  AppSettings copyWith({
    AppThemeChoice? themeChoice,
    bool? followSystem,
    String? accentKey,
    String? lang,
    HomeLayoutChoice? homeLayout,
    String? activeKhata,
    bool? pinEnabled,
    String? pinCode,
    bool? biometricEnabled,
    String? googleProvider,
    bool? googleAutoBackup,
    String? googleFrequency,
    bool? googleWifiOnly,
    bool? googleEncrypt,
    bool? googleIncludeReceipts,
  }) =>
      AppSettings(
        themeChoice: themeChoice ?? this.themeChoice,
        followSystem: followSystem ?? this.followSystem,
        accentKey: accentKey ?? this.accentKey,
        lang: lang ?? this.lang,
        homeLayout: homeLayout ?? this.homeLayout,
        activeKhata: activeKhata ?? this.activeKhata,
        pinEnabled: pinEnabled ?? this.pinEnabled,
        pinCode: pinCode ?? this.pinCode,
        biometricEnabled: biometricEnabled ?? this.biometricEnabled,
        googleProvider: googleProvider ?? this.googleProvider,
        googleAutoBackup: googleAutoBackup ?? this.googleAutoBackup,
        googleFrequency: googleFrequency ?? this.googleFrequency,
        googleWifiOnly: googleWifiOnly ?? this.googleWifiOnly,
        googleEncrypt: googleEncrypt ?? this.googleEncrypt,
        googleIncludeReceipts:
            googleIncludeReceipts ?? this.googleIncludeReceipts,
      );

  Map<String, dynamic> toJson() => {
        'themeChoice': themeChoice.name,
        'followSystem': followSystem,
        'accentKey': accentKey,
        'lang': lang,
        'homeLayout': homeLayout.name,
        'activeKhata': activeKhata,
        'pinEnabled': pinEnabled,
        'pinCode': pinCode,
        'biometricEnabled': biometricEnabled,
        'googleProvider': googleProvider,
        'googleAutoBackup': googleAutoBackup,
        'googleFrequency': googleFrequency,
        'googleWifiOnly': googleWifiOnly,
        'googleEncrypt': googleEncrypt,
        'googleIncludeReceipts': googleIncludeReceipts,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeChoice: AppThemeChoice.values.firstWhere(
          (e) => e.name == json['themeChoice'],
          orElse: () => AppThemeChoice.dark,
        ),
        followSystem: json['followSystem'] == true,
        accentKey: (json['accentKey'] ?? 'emerald').toString(),
        lang: (json['lang'] ?? 'en').toString(),
        homeLayout: HomeLayoutChoice.values.firstWhere(
          (e) => e.name == json['homeLayout'],
          orElse: () => HomeLayoutChoice.bento,
        ),
        activeKhata: (json['activeKhata'] ?? 'Personal').toString(),
        pinEnabled: json['pinEnabled'] == true,
        pinCode: (json['pinCode'] ?? '1234').toString(),
        biometricEnabled: json['biometricEnabled'] != false,
        googleProvider: (json['googleProvider'] ?? 'drive').toString(),
        googleAutoBackup: json['googleAutoBackup'] != false,
        googleFrequency: (json['googleFrequency'] ?? 'daily').toString(),
        googleWifiOnly: json['googleWifiOnly'] != false,
        googleEncrypt: json['googleEncrypt'] != false,
        googleIncludeReceipts: json['googleIncludeReceipts'] != false,
      );
}
