// Schedule Model
class Schedule {
  final String id;
  final String bargeId;
  final String originPort; // 'Sasa' or 'Samal'
  final String departureTime; // time format HH:mm
  final String dayOfWeek;
  final String? bargeName; // Optional - for display purposes

  Schedule({
    required this.id,
    required this.bargeId,
    required this.originPort,
    required this.departureTime,
    required this.dayOfWeek,
    this.bargeName,
  });

  // Convert from JSON (Supabase response)
  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as String? ?? '',
      bargeId: json['barge_id'] as String? ?? '',
      originPort: json['origin_port'] as String? ?? 'Sasa',
      departureTime: json['departure_time'] as String? ?? '00:00',
      dayOfWeek: json['day_of_week'] as String? ?? 'Monday',
      bargeName: json['barge_name'] as String?,
    );
  }

  // Convert to JSON for submission
  Map<String, dynamic> toJson() {
    return {
      'barge_id': bargeId,
      'origin_port': originPort,
      'departure_time': departureTime,
      'day_of_week': dayOfWeek,
    };
  }

  // Helper to create a copy with updated fields
  Schedule copyWith({
    String? id,
    String? bargeId,
    String? originPort,
    String? departureTime,
    String? dayOfWeek,
    String? bargeName,
  }) {
    return Schedule(
      id: id ?? this.id,
      bargeId: bargeId ?? this.bargeId,
      originPort: originPort ?? this.originPort,
      departureTime: departureTime ?? this.departureTime,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      bargeName: bargeName ?? this.bargeName,
    );
  }
}
