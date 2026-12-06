import 'package:hive_flutter/hive_flutter.dart';
import '../models/court.dart';
import '../models/booking.dart';
import '../models/voucher.dart';

class DatabaseService {
  static const String courtBoxName = 'courts';
  static const String bookingBoxName = 'bookings';
  static const String voucherBoxName = 'vouchers';
  static const String settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(CourtAdapter());
    Hive.registerAdapter(BookingAdapter());
    Hive.registerAdapter(BookingStatusAdapter());
    Hive.registerAdapter(VoucherAdapter());
    Hive.registerAdapter(VoucherTypeAdapter());

    // Open boxes
    await Hive.openBox<Court>(courtBoxName);
    await Hive.openBox<Booking>(bookingBoxName);
    await Hive.openBox<Voucher>(voucherBoxName);
    await Hive.openBox(settingsBoxName);

    // Seed data if needed
    await _seedCourts();
    await _seedVouchers();
  }

  static Future<void> _seedCourts() async {
    final courtBox = Hive.box<Court>(courtBoxName);

    try {
      print('Starting court seeding...');
      // Always clear and reseed to ensure data integrity
      // Remove this after confirming data is working properly
      await courtBox.clear();
      print('Cleared old court data');

      if (courtBox.isEmpty) {
        print('Generating court data...');
        final courts = _generateCourtsData();
        print('Generated ${courts.length} courts');

        for (var court in courts) {
          await courtBox.add(court);
        }
        print('Successfully seeded ${courts.length} courts');
      }
    } catch (e, stackTrace) {
      print('Error seeding courts: $e');
      print('StackTrace: $stackTrace');
      // Force clear if there's any error
      try {
        await courtBox.clear();
        final courts = _generateCourtsData();
        for (var court in courts) {
          await courtBox.add(court);
        }
        print('Retry seeding successful');
      } catch (retryError) {
        print('Retry failed: $retryError');
        rethrow;
      }
    }
  }

  static List<Court> _generateCourtsData() {
    final List<Court> courts = [];

    final districts = [
      {'name': 'Khu A', 'prefix': 'A'},
      {'name': 'Khu B', 'prefix': 'B'},
      {'name': 'Khu C', 'prefix': 'C'},
    ];

    // Danh sách tiện ích có thể có
    final amenitiesList = [
      ['Wifi', 'Parking', 'Đèn', 'View'],
      ['Wifi', 'Parking', 'Điều hòa', 'Đèn'],
      ['Parking', 'Đèn', 'Tủ đồ', 'Nước miễn phí'],
      ['Wifi', 'Điều hòa', 'Đèn', 'Cafeteria'],
      ['Parking', 'Đèn', 'View', 'Tủ đồ'],
      ['Wifi', 'Parking', 'Điều hòa', 'Tủ đồ'],
      ['Đèn', 'Nước miễn phí', 'View', 'Wifi'],
      ['Parking', 'Điều hòa', 'Cafeteria', 'Đèn'],
    ];

    for (final district in districts) {
      for (int i = 0; i < 4; i++) {
        final isVip = i == 3; // 2 sân cuối mỗi quận là VIP
        final courtType = (i % 3 == 0) ? 'indoor' : 'outdoor';
        final basePrice = isVip ? 150000.0 : (80000.0 + (i * 5000));
        final rating = 3.5 + (i * 0.15).clamp(0, 1.3);
        final distance = 2.0 + (i * 0.5);

        courts.add(
          Court(
            id: 'court_${district['prefix']}_${i + 1}',
            name: 'Sân mẫu ${district['prefix']}${i + 1}',
            pricePerHour: basePrice,
            location: 'Tầng ${(i % 3) + 1}, Sân số ${i + 1}',
            district: district['name']!,
            address: 'Địa điểm giả lập, không nhận đặt sân thật',
            description: _generateDescription(isVip, courtType),
            isVip: isVip,
            rating: double.parse(rating.toStringAsFixed(1)),
            operatingHours: isVip ? '06:00 - 23:00' : '07:00 - 22:00',
            amenities: amenitiesList[i % amenitiesList.length],
            courtType: courtType,
            distance: double.parse(distance.toStringAsFixed(1)),
            totalReviews: 50 + (i * 30),
          ),
        );
      }
    }

    return courts;
  }

  static String _generateDescription(bool isVip, String courtType) {
    if (isVip) {
      return 'Sân VIP cao cấp, điều hòa mát lạnh, đèn chiếu sáng chuyên nghiệp, mặt sân tiêu chuẩn thi đấu quốc tế. Có phòng thay đồ riêng, nước uống miễn phí, và dịch vụ chăm sóc khách hàng VIP.';
    } else if (courtType == 'indoor') {
      return 'Sân trong nhà tiêu chuẩn, mặt sân tốt, đèn chiếu sáng đầy đủ, thông gió tốt. Phù hợp cho cả tập luyện và thi đấu.';
    } else {
      return 'Sân ngoài trời thoáng mát, view đẹp, mặt sân đạt chuẩn, đèn chiếu sáng tốt cho các buổi tối. Không gian rộng rãi.';
    }
  }

  // Court operations
  static Box<Court> get courtBox => Hive.box<Court>(courtBoxName);

  static List<Court> getAllCourts() {
    return courtBox.values.toList();
  }

  static Court? getCourtById(String id) {
    for (final court in courtBox.values) {
      if (court.id == id) return court;
    }
    return null;
  }

  // Booking operations
  static Box<Booking> get bookingBox => Hive.box<Booking>(bookingBoxName);

  static Future<void> saveBooking(Booking booking) async {
    await bookingBox.put(booking.id, booking);
  }

  static Future<void> deleteBooking(String id) async {
    await bookingBox.delete(id);
  }

  static List<Booking> getUserBookings(String userId) {
    return bookingBox.values
        .where((booking) => booking.userId == userId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static List<Booking> getCourtBookings(String courtId, DateTime date) {
    return bookingBox.values
        .where(
          (booking) =>
              booking.courtId == courtId &&
              booking.date.year == date.year &&
              booking.date.month == date.month &&
              booking.date.day == date.day &&
              booking.status != BookingStatus.cancelled,
        )
        .toList();
  }

  static bool isTimeSlotAvailable(
    String courtId,
    DateTime date,
    String startTime,
    String endTime, {
    String? excludeBookingId,
  }) {
    final bookings = getCourtBookings(courtId, date);

    for (var booking in bookings) {
      if (excludeBookingId != null && booking.id == excludeBookingId) {
        continue;
      }

      if (_timeOverlaps(
        startTime,
        endTime,
        booking.startTime,
        booking.endTime,
      )) {
        return false;
      }
    }

    return true;
  }

  static bool _timeOverlaps(
    String start1,
    String end1,
    String start2,
    String end2,
  ) {
    final s1 = _timeToMinutes(start1);
    final e1 = _timeToMinutes(end1);
    final s2 = _timeToMinutes(start2);
    final e2 = _timeToMinutes(end2);

    return (s1 < e2 && e1 > s2);
  }

  static int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  // Settings operations
  static Box get settingsBox => Hive.box(settingsBoxName);

  static bool isDarkMode() {
    return settingsBox.get('darkMode', defaultValue: false);
  }

  static Future<void> setDarkMode(bool value) async {
    await settingsBox.put('darkMode', value);
  }

  // Voucher operations
  static Box<Voucher> get voucherBox => Hive.box<Voucher>(voucherBoxName);

  static List<Voucher> getAllVouchers() {
    return voucherBox.values.toList();
  }

  static List<Voucher> getValidVouchers() {
    return voucherBox.values.where((v) => v.isValid).toList();
  }

  static Voucher? getVoucherByCode(String code) {
    try {
      return voucherBox.values.firstWhere(
        (v) => v.code.toUpperCase() == code.toUpperCase() && v.isValid,
      );
    } catch (e) {
      return null;
    }
  }

  static Future<void> saveVoucher(Voucher voucher) async {
    await voucherBox.put(voucher.id, voucher);
  }

  static Future<void> _seedVouchers() async {
    final voucherBox = Hive.box<Voucher>(voucherBoxName);

    if (voucherBox.isEmpty) {
      final now = DateTime.now();
      final vouchers = [
        Voucher(
          id: 'voucher_1',
          code: 'WELCOME10',
          title: 'Chào mừng thành viên mới',
          description: 'Giảm 10% cho lần đặt sân đầu tiên',
          type: VoucherType.percent,
          value: 10,
          minPurchase: 0,
          maxDiscount: 50000,
          validFrom: now,
          validUntil: now.add(const Duration(days: 365)),
          usageLimit: 1000,
        ),
        Voucher(
          id: 'voucher_2',
          code: 'SAVE50K',
          title: 'Giảm 50K',
          description: 'Giảm 50,000đ cho đơn hàng từ 200,000đ',
          type: VoucherType.fixed,
          value: 50000,
          minPurchase: 200000,
          validFrom: now,
          validUntil: now.add(const Duration(days: 30)),
          usageLimit: 500,
        ),
        Voucher(
          id: 'voucher_3',
          code: 'WEEKEND20',
          title: 'Cuối tuần vui vẻ',
          description: 'Giảm 20% cho đơn cuối tuần',
          type: VoucherType.percent,
          value: 20,
          minPurchase: 100000,
          maxDiscount: 100000,
          validFrom: now,
          validUntil: now.add(const Duration(days: 90)),
          usageLimit: 200,
        ),
        Voucher(
          id: 'voucher_4',
          code: 'MEGA30',
          title: 'Siêu giảm giá',
          description: 'Giảm 30% cho đơn hàng trên 500,000đ',
          type: VoucherType.percent,
          value: 30,
          minPurchase: 500000,
          maxDiscount: 200000,
          validFrom: now,
          validUntil: now.add(const Duration(days: 60)),
          usageLimit: 100,
        ),
        Voucher(
          id: 'voucher_5',
          code: 'HAPPYHOUR',
          title: 'Giờ vàng',
          description: 'Giảm 15% cho giờ đặt từ 6-10h sáng',
          type: VoucherType.percent,
          value: 15,
          minPurchase: 50000,
          maxDiscount: 80000,
          validFrom: now,
          validUntil: now.add(const Duration(days: 180)),
          usageLimit: 300,
        ),
      ];

      for (var voucher in vouchers) {
        await voucherBox.add(voucher);
      }
    }
  }
}
