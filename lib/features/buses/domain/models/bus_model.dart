class Bus {
  final int id;
  final String name;
  final String company;
  final String type; // AC Sleeper, Non-AC Seater, etc.
  final int seats;
  final int available;
  final double price;
  final double rating;
  final int reviews;
  final String trip;
  final String tripId;
  final String departure;
  final String arrival;

  Bus({
    required this.id,
    required this.name,
    required this.company,
    required this.type,
    required this.seats,
    required this.available,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.trip,
    required this.tripId,
    required this.departure,
    required this.arrival,
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: json['id'] as int,
      name: json['name'] as String,
      company: json['company'] as String,
      type: json['type'] as String,
      seats: json['seats'] as int,
      available: json['available'] as int,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      reviews: json['reviews'] as int,
      trip: json['trip'] as String,
      tripId: json['tripId'] as String,
      departure: json['departure'] as String,
      arrival: json['arrival'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'company': company,
      'type': type,
      'seats': seats,
      'available': available,
      'price': price,
      'rating': rating,
      'reviews': reviews,
      'trip': trip,
      'tripId': tripId,
      'departure': departure,
      'arrival': arrival,
    };
  }

  Bus copyWith({
    int? id,
    String? name,
    String? company,
    String? type,
    int? seats,
    int? available,
    double? price,
    double? rating,
    int? reviews,
    String? trip,
    String? tripId,
    String? departure,
    String? arrival,
  }) {
    return Bus(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      type: type ?? this.type,
      seats: seats ?? this.seats,
      available: available ?? this.available,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      trip: trip ?? this.trip,
      tripId: tripId ?? this.tripId,
      departure: departure ?? this.departure,
      arrival: arrival ?? this.arrival,
    );
  }
}
