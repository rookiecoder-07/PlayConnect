import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a player matchmaking lobby/game.
class Match {
  final String id;
  final String title;
  final String sport; // 'Cricket' or 'Football'
  final String turfId;
  final String turfName;
  final String location;
  final DateTime date;
  final String time;
  final String skillLevel; // 'Any', 'Beginner', 'Intermediate', 'Advanced'
  final String description;
  final int totalPlayersRequired;
  final List<String> participantIds;
  final List<String> participantNames;
  final String creatorId;
  final String creatorName;
  final String status; // 'Open', 'Full', 'Cancelled', 'Completed'

  const Match({
    required this.id,
    required this.title,
    required this.sport,
    this.turfId = '',
    this.turfName = '',
    required this.location,
    required this.date,
    required this.time,
    this.skillLevel = 'Intermediate',
    this.description = '',
    required this.totalPlayersRequired,
    required this.participantIds,
    required this.participantNames,
    required this.creatorId,
    required this.creatorName,
    this.status = 'Open',
  });

  int get playersJoined => participantIds.length;
  int get remainingPlaces => (totalPlayersRequired - participantIds.length)
      .clamp(0, totalPlayersRequired);
  bool get isFull => participantIds.length >= totalPlayersRequired;
  bool get isCancelled => status == 'Cancelled';
  bool get isOpen => status == 'Open' && !isFull;
  double get progress => totalPlayersRequired == 0
      ? 0
      : (participantIds.length / totalPlayersRequired).clamp(0.0, 1.0);

  bool isParticipant(String userId) => participantIds.contains(userId);
  bool isCreator(String userId) => creatorId == userId;

  Match copyWith({
    String? id,
    String? title,
    String? sport,
    String? turfId,
    String? turfName,
    String? location,
    DateTime? date,
    String? time,
    String? skillLevel,
    String? description,
    int? totalPlayersRequired,
    List<String>? participantIds,
    List<String>? participantNames,
    String? creatorId,
    String? creatorName,
    String? status,
  }) {
    return Match(
      id: id ?? this.id,
      title: title ?? this.title,
      sport: sport ?? this.sport,
      turfId: turfId ?? this.turfId,
      turfName: turfName ?? this.turfName,
      location: location ?? this.location,
      date: date ?? this.date,
      time: time ?? this.time,
      skillLevel: skillLevel ?? this.skillLevel,
      description: description ?? this.description,
      totalPlayersRequired: totalPlayersRequired ?? this.totalPlayersRequired,
      participantIds: participantIds ?? List<String>.from(this.participantIds),
      participantNames:
          participantNames ?? List<String>.from(this.participantNames),
      creatorId: creatorId ?? this.creatorId,
      creatorName: creatorName ?? this.creatorName,
      status: status ?? this.status,
    );
  }

  static String _readString(dynamic value, [String fallback = '']) {
    return value is String ? value : fallback;
  }

  static int _readInt(dynamic value, [int fallback = 2]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }

  static List<String> _readStringList(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return const [];
  }

  static DateTime _readDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  factory Match.fromMap(Map<String, dynamic> data, String docId) {
    final turfName = _readString(data['turfName']);
    final location = _readString(data['location'], turfName);
    return Match(
      id: _readString(data['matchId'], docId),
      title: _readString(data['title']),
      sport: _readString(data['sport'], 'Football'),
      turfId: _readString(data['turfId']),
      turfName: turfName.isNotEmpty ? turfName : location,
      location: location,
      date: _readDateTime(data['date']),
      time: _readString(data['time']),
      skillLevel: _readString(data['skillLevel'], 'Intermediate'),
      description: _readString(data['description']),
      totalPlayersRequired: _readInt(data['totalPlayersRequired'], 2),
      participantIds: _readStringList(data['participantIds']),
      participantNames: _readStringList(data['participantNames']),
      creatorId: _readString(data['creatorId']),
      creatorName: _readString(data['creatorName']),
      status: _readString(data['status'], 'Open'),
    );
  }
}
