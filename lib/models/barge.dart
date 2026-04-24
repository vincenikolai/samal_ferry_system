// Barge Model
class Barge {
  final String id;
  final String name;
  final int vehicleCapacity;
  final int passengerCapacity;
  final String status;
  final String? imageUrl;

  Barge({
    required this.id,
    required this.name,
    required this.vehicleCapacity,
    required this.passengerCapacity,
    required this.status,
    this.imageUrl,
  });

  // Convert from JSON (Supabase response)
  factory Barge.fromJson(Map<String, dynamic> json) {
    return Barge(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      vehicleCapacity: json['vehicle_capacity'] as int? ?? 0,
      passengerCapacity: json['passenger_capacity'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      imageUrl: json['image_url'] as String?,
    );
  }

  // Convert to JSON for submission
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'vehicle_capacity': vehicleCapacity,
      'passenger_capacity': passengerCapacity,
      'status': status,
      'image_url': imageUrl,
    };
  }

  // Helper to create a copy with updated fields
  Barge copyWith({
    String? id,
    String? name,
    int? vehicleCapacity,
    int? passengerCapacity,
    String? status,
    String? imageUrl,
  }) {
    return Barge(
      id: id ?? this.id,
      name: name ?? this.name,
      vehicleCapacity: vehicleCapacity ?? this.vehicleCapacity,
      passengerCapacity: passengerCapacity ?? this.passengerCapacity,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
