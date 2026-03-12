class Luggage {
  final String id;
  final String reference;
  final String sender;
  final String senderPhone;
  final String receiver;
  final String receiverPhone;
  final String description;
  final String weight;
  final String value;
  final String route;
  final String departure;
  final String arrival;
  final String status;
  final int statusColorHex;
  final String createdDate;
  final String? deliveredDate;
  final List<TrackingEntry> history;

  Luggage({
    required this.id,
    required this.reference,
    required this.sender,
    required this.senderPhone,
    required this.receiver,
    required this.receiverPhone,
    required this.description,
    required this.weight,
    required this.value,
    required this.route,
    required this.departure,
    required this.arrival,
    required this.status,
    required this.statusColorHex,
    required this.createdDate,
    this.deliveredDate,
    required this.history,
  });

  factory Luggage.fromJson(Map<String, dynamic> json) {
    return Luggage(
      id: json['id'] as String,
      reference: json['reference'] as String,
      sender: json['sender'] as String,
      senderPhone: json['senderPhone'] as String,
      receiver: json['receiver'] as String,
      receiverPhone: json['receiverPhone'] as String,
      description: json['description'] as String,
      weight: json['weight'] as String,
      value: json['value'] as String,
      route: json['route'] as String,
      departure: json['departure'] as String,
      arrival: json['arrival'] as String,
      status: json['status'] as String,
      statusColorHex: json['statusColorHex'] as int,
      createdDate: json['createdDate'] as String,
      deliveredDate: json['deliveredDate'] as String?,
      history: (json['history'] as List<dynamic>)
          .map((e) => TrackingEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      'sender': sender,
      'senderPhone': senderPhone,
      'receiver': receiver,
      'receiverPhone': receiverPhone,
      'description': description,
      'weight': weight,
      'value': value,
      'route': route,
      'departure': departure,
      'arrival': arrival,
      'status': status,
      'statusColorHex': statusColorHex,
      'createdDate': createdDate,
      'deliveredDate': deliveredDate,
      'history': history.map((e) => e.toJson()).toList(),
    };
  }
}

class TrackingEntry {
  final String time;
  final String location;
  final String status;
  final String iconName; // Icon name as string for serialization

  TrackingEntry({
    required this.time,
    required this.location,
    required this.status,
    required this.iconName,
  });

  factory TrackingEntry.fromJson(Map<String, dynamic> json) {
    return TrackingEntry(
      time: json['time'] as String,
      location: json['location'] as String,
      status: json['status'] as String,
      iconName: json['iconName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'location': location,
      'status': status,
      'iconName': iconName,
    };
  }
}
