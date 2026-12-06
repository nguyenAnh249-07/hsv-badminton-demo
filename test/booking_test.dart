import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hsv_badminton/models/booking.dart';
import 'package:hsv_badminton/services/database_service.dart';

void main() {
  late Directory sandbox;
  setUpAll(() async {
    sandbox = await Directory.systemTemp.createTemp('hsv-demo-test-');
    Hive.init(sandbox.path);
    Hive.registerAdapter(BookingAdapter());
    Hive.registerAdapter(BookingStatusAdapter());
    await Hive.openBox<Booking>(DatabaseService.bookingBoxName);
  });
  tearDownAll(() async {
    await Hive.close();
    await sandbox.delete(recursive: true);
  });

  test('A saved booking blocks overlapping but not adjoining slots', () async {
    final date = DateTime(2026, 12, 15);
    final booking = Booking(
      id: 'test-booking',
      userId: 'demo-guest',
      courtId: 'court_A_1',
      date: date,
      startTime: '08:00',
      endTime: '09:30',
    );
    await DatabaseService.saveBooking(booking);

    expect(
      DatabaseService.getUserBookings('demo-guest').single.durationInHours,
      1.5,
    );
    expect(
      DatabaseService.isTimeSlotAvailable('court_A_1', date, '09:00', '10:00'),
      isFalse,
    );
    expect(
      DatabaseService.isTimeSlotAvailable('court_A_1', date, '09:30', '10:30'),
      isTrue,
    );
    expect(
      DatabaseService.isTimeSlotAvailable('court_A_2', date, '09:00', '10:00'),
      isTrue,
    );
  });
}
