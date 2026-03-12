class Booking {
  final String id;
  final String busName;
  final String from;
  final String to;
  final String departDate;
  final String departTime;
  final String seatNo;
  final double totalAmount;
  final String status; // confirmed, pending, completed, cancelled
  final int passengerCount;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.busName,
    required this.from,
    required this.to,
    required this.departDate,
    required this.departTime,
    required this.seatNo,
    required this.totalAmount,
    required this.status,
    required this.passengerCount,
    required this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      busName: json['busName'] as String,
      from: json['from'] as String,
      to: json['to'] as String,
      departDate: json['departDate'] as String,
      departTime: json['departTime'] as String,
      seatNo: json['seatNo'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'] as String,
      passengerCount: json['passengerCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'busName': busName,
      'from': from,
      'to': to,
      'departDate': departDate,
      'departTime': departTime,
      'seatNo': seatNo,
      'totalAmount': totalAmount,
      'status': status,
      'passengerCount': passengerCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Booking copyWith({
    String? id,
    String? busName,
    String? from,
    String? to,
    String? departDate,
    String? departTime,
    String? seatNo,
    double? totalAmount,
    String? status,
    int? passengerCount,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      busName: busName ?? this.busName,
      from: from ?? this.from,
      to: to ?? this.to,
      departDate: departDate ?? this.departDate,
      departTime: departTime ?? this.departTime,
      seatNo: seatNo ?? this.seatNo,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      passengerCount: passengerCount ?? this.passengerCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
