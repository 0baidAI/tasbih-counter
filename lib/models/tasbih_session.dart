class TasbihSession {
  final String dhikr;
  final int count;
  final int target;
  final DateTime date;

  TasbihSession({
    required this.dhikr,
    required this.count,
    required this.target,
    required this.date,
  });

  // Convert to JSON so we can save it
  Map<String, dynamic> toJson() => {
        'dhikr': dhikr,
        'count': count,
        'target': target,
        'date': date.toIso8601String(),
      };

  // Create from JSON when we load it back
  factory TasbihSession.fromJson(Map<String, dynamic> json) => TasbihSession(
        dhikr: json['dhikr'],
        count: json['count'],
        target: json['target'],
        date: DateTime.parse(json['date']),
      );
}
