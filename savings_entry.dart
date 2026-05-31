enum SavingsEntryType {
  saving,
  withdrawal;

  String get label => switch (this) {
        SavingsEntryType.saving => 'Saving added',
        SavingsEntryType.withdrawal => 'Withdrawal',
      };

  String get storageValue => name;

  static SavingsEntryType fromStorage(String? value) {
    return SavingsEntryType.values.firstWhere(
      (type) => type.storageValue == value,
      orElse: () => SavingsEntryType.saving,
    );
  }
}

enum SavingsSource {
  cash,
  bank,
  upi,
  salary,
  gift,
  other;

  String get label => switch (this) {
        SavingsSource.cash => 'Cash',
        SavingsSource.bank => 'Bank',
        SavingsSource.upi => 'UPI',
        SavingsSource.salary => 'Salary',
        SavingsSource.gift => 'Gift',
        SavingsSource.other => 'Other',
      };

  String get storageValue => name;

  static SavingsSource fromStorage(String? value) {
    return SavingsSource.values.firstWhere(
      (source) => source.storageValue == value,
      orElse: () => SavingsSource.other,
    );
  }
}

class SavingsEntry {
  SavingsEntry({
    required this.id,
    required this.amount,
    required this.date,
    required this.note,
    this.type = SavingsEntryType.saving,
    this.source = SavingsSource.other,
    this.cycleNumber = 1,
  });

  final String id;
  final double amount;
  final DateTime date;
  final String note;
  final SavingsEntryType type;
  final SavingsSource source;
  final int cycleNumber;

  double get signedAmount =>
      type == SavingsEntryType.withdrawal ? -amount : amount;

  bool get isSaving => type == SavingsEntryType.saving;

  SavingsEntry copyWith({
    String? id,
    double? amount,
    DateTime? date,
    String? note,
    SavingsEntryType? type,
    SavingsSource? source,
    int? cycleNumber,
  }) {
    return SavingsEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      type: type ?? this.type,
      source: source ?? this.source,
      cycleNumber: cycleNumber ?? this.cycleNumber,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
        'type': type.storageValue,
        'source': source.storageValue,
        'cycleNumber': cycleNumber,
      };

  factory SavingsEntry.fromJson(Map<String, dynamic> json) {
    return SavingsEntry(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String? ?? '',
      type: SavingsEntryType.fromStorage(json['type'] as String?),
      source: SavingsSource.fromStorage(json['source'] as String?),
      cycleNumber: json['cycleNumber'] as int? ?? 1,
    );
  }
}
