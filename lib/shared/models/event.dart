class Event {
  const Event({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.createdAt,
  });

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? createdAt;

  factory Event.fromDatabase(Map<String, Object?> row) {
    return Event(
      id: row['id'] as String,
      name: row['name'] as String,
      startDate: DateTime.parse(row['start_date'] as String),
      endDate: DateTime.parse(row['end_date'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  factory Event.fromJson(Map<String, Object?> json) {
    return Event(
      id: json['id'] as String,
      name: json['name'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, Object?> toDatabase() {
    return {
      'id': id,
      'name': name,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
