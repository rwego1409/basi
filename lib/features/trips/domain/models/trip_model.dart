class Trip {
  final int id;
  final String from;
  final String to;
  final String departure;
  final String arrival;
  final String distance;
  final String duration;
  final int busCount;
  final double lowestPrice;

  Trip({
    required this.id,
    required this.from,
    required this.to,
    required this.departure,
    required this.arrival,
    required this.distance,
    required this.duration,
    required this.busCount,
    required this.lowestPrice,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as int,
      from: json['from'] as String,
      to: json['to'] as String,
      departure: json['departure'] as String,
      arrival: json['arrival'] as String,
      distance: json['distance'] as String,
      duration: json['duration'] as String,
      busCount: json['busCount'] as int,
      lowestPrice: (json['lowestPrice'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from': from,
      'to': to,
      'departure': departure,
      'arrival': arrival,
      'distance': distance,
      'duration': duration,
      'busCount': busCount,
      'lowestPrice': lowestPrice,
    };
  }

  Trip copyWith({
    int? id,
    String? from,
    String? to,
    String? departure,
    String? arrival,
    String? distance,
    String? duration,
    int? busCount,
    double? lowestPrice,
  }) {
    return Trip(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      departure: departure ?? this.departure,
      arrival: arrival ?? this.arrival,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      busCount: busCount ?? this.busCount,
      lowestPrice: lowestPrice ?? this.lowestPrice,
    );
  }
}
