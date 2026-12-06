import 'package:hive/hive.dart';

part 'booking.g.dart';

@HiveType(typeId: 2)
class Booking extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String courtId;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String startTime; // Format: "08:00"

  @HiveField(5)
  String endTime; // Format: "10:00"

  @HiveField(6)
  BookingStatus status;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  String? notes;

  Booking({
    required this.id,
    required this.userId,
    required this.courtId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.status = BookingStatus.confirmed,
    DateTime? createdAt,
    this.notes,
  }) : createdAt = createdAt ?? DateTime.now();

  // Calculate duration in hours
  double get durationInHours {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    return (end.hour - start.hour) + (end.minute - start.minute) / 60.0;
  }

  DateTime _parseTime(String time) {
    final parts = time.split(':');
    return DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
  }

  // Check if booking is in the past
  bool get isPast {
    final bookingDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      _parseTime(endTime).hour,
      _parseTime(endTime).minute,
    );
    return bookingDateTime.isBefore(DateTime.now());
  }

  // Check if booking is today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'courtId': courtId,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      userId: json['userId'],
      courtId: json['courtId'],
      date: DateTime.parse(json['date']),
      startTime: json['startTime'],
      endTime: json['endTime'],
      status: BookingStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => BookingStatus.confirmed,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      notes: json['notes'],
    );
  }
}

@HiveType(typeId: 3)
enum BookingStatus {
  @HiveField(0)
  confirmed,

  @HiveField(1)
  cancelled,

  @HiveField(2)
  completed,
}
