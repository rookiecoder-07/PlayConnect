import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a user's turf reservation.
class Booking {
  final String id;
  final String turfId;
  final String turfName;
  final String sport;
  final String slot;
  final double price;
  final String userId;
  final String userName;
  final String status; // 'Active', 'Cancelled', 'Completed'
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.turfId,
    required this.turfName,
    required this.sport,
    required this.slot,
    required this.price,
    required this.userId,
    required this.userName,
    this.status = 'Active',
    required this.createdAt,
  });

  bool get isActive => status == 'Active';
  bool get isCancelled => status == 'Cancelled';

  Booking copyWith({
    String? id,
    String? turfId,
    String? turfName,
    String? sport,
    String? slot,
    double? price,
    String? userId,
    String? userName,
    String? status,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      turfId: turfId ?? this.turfId,
      turfName: turfName ?? this.turfName,
      sport: sport ?? this.sport,
      slot: slot ?? this.slot,
      price: price ?? this.price,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String _readString(dynamic value, [String fallback = '']) {
    return value is String ? value : fallback;
  }

  static double _readDouble(dynamic value, [double fallback = 0.0]) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static DateTime _readDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  // Safely deserializes a Firestore booking document without throwing on malformed fields.
  factory Booking.fromMap(Map<String, dynamic> data, String docId) {
    return Booking(
      id: _readString(data['bookingId'], docId),
      turfId: _readString(data['turfId']),
      turfName: _readString(data['turfName']),
      sport: _readString(data['sport']),
      slot: _readString(data['slot']),
      price: _readDouble(data['price']),
      userId: _readString(data['userId']),
      userName: _readString(data['userName']),
      status: _readString(data['status'], 'Active'),
      createdAt: _readDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': id,
      'turfId': turfId,
      'turfName': turfName,
      'sport': sport,
      'slot': slot,
      'price': price,
      'userId': userId,
      'userName': userName,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
