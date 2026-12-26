class Membership {
  const Membership({
    required this.id,
    required this.name,
    required this.expiry,
    this.notifyDays = 3,
  });

  final String id;
  final String name;
  final DateTime expiry;
  final int notifyDays;

  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(expiry.year, expiry.month, expiry.day);
    return target.difference(today).inDays;
  }

  bool get expired => daysLeft < 0;

  String get expiryStr =>
      '${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-'
      '${expiry.day.toString().padLeft(2, '0')}';

  int get notifId => id.hashCode & 0x7fffffff;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': expiry.toIso8601String(),
        'notifyDays': notifyDays,
      };

  static Membership fromJson(Map<String, dynamic> json) => Membership(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        notifyDays: (json['notifyDays'] as num?)?.toInt() ?? 3,
      );
}
