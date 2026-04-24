// Queue Status Model
class QueueStatus {
  final String id;
  final DateTime createdAt;
  final String port; // 'Sasa' or 'Samal'
  final int waitingVehicles;
  final int waitingPassengers;
  final String weatherCondition;

  QueueStatus({
    required this.id,
    required this.createdAt,
    required this.port,
    required this.waitingVehicles,
    required this.waitingPassengers,
    required this.weatherCondition,
  });

  // Convert from JSON (Supabase response)
  factory QueueStatus.fromJson(Map<String, dynamic> json) {
    return QueueStatus(
      id: json['id'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      port: json['port'] as String? ?? 'Sasa',
      waitingVehicles: json['waiting_vehicles'] as int? ?? 0,
      waitingPassengers: json['waiting_passengers'] as int? ?? 0,
      weatherCondition: json['weather_condition'] as String? ?? 'Clear',
    );
  }

  // Convert to JSON for submission
  Map<String, dynamic> toJson() {
    return {
      'port': port,
      'waiting_vehicles': waitingVehicles,
      'waiting_passengers': waitingPassengers,
      'weather_condition': weatherCondition,
    };
  }

  // Calculate estimated wait time (in minutes)
  // Formula: (waiting_vehicles / 10) * 5
  int getEstimatedWaitTime() {
    return ((waitingVehicles / 10) * 5).toInt();
  }
}
