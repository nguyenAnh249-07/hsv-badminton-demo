import 'package:hive/hive.dart';

part 'voucher.g.dart';

@HiveType(typeId: 4)
class Voucher extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String code;

  @HiveField(2)
  String title;

  @HiveField(3)
  String description;

  @HiveField(4)
  VoucherType type; // percent, fixed

  @HiveField(5)
  double value; // percent (0-100) or fixed amount

  @HiveField(6)
  double minPurchase; // Minimum purchase amount required

  @HiveField(7)
  double? maxDiscount; // Maximum discount amount (for percent type)

  @HiveField(8)
  DateTime validFrom;

  @HiveField(9)
  DateTime validUntil;

  @HiveField(10)
  int usageLimit; // Total usage limit

  @HiveField(11)
  int usedCount; // How many times used

  @HiveField(12)
  bool isActive;

  Voucher({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    this.minPurchase = 0,
    this.maxDiscount,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit = 100,
    this.usedCount = 0,
    this.isActive = true,
  });

  bool get isValid {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(validFrom) &&
        now.isBefore(validUntil) &&
        usedCount < usageLimit;
  }

  String get discountText {
    if (type == VoucherType.percent) {
      return 'Giảm ${value.toInt()}%';
    } else {
      return 'Giảm ${(value / 1000).toStringAsFixed(0)}k';
    }
  }

  String get minPurchaseText {
    if (minPurchase > 0) {
      return 'Đơn tối thiểu ${(minPurchase / 1000).toStringAsFixed(0)}k';
    }
    return 'Không giới hạn';
  }

  double calculateDiscount(double totalPrice) {
    if (!isValid || totalPrice < minPurchase) {
      return 0;
    }

    if (type == VoucherType.percent) {
      double discount = totalPrice * (value / 100);
      if (maxDiscount != null && discount > maxDiscount!) {
        discount = maxDiscount!;
      }
      return discount;
    } else {
      return value;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'type': type.toString(),
      'value': value,
      'minPurchase': minPurchase,
      'maxDiscount': maxDiscount,
      'validFrom': validFrom.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'usageLimit': usageLimit,
      'usedCount': usedCount,
      'isActive': isActive,
    };
  }

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      id: json['id'],
      code: json['code'],
      title: json['title'],
      description: json['description'],
      type: VoucherType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => VoucherType.percent,
      ),
      value: (json['value'] as num).toDouble(),
      minPurchase: (json['minPurchase'] as num?)?.toDouble() ?? 0,
      maxDiscount: (json['maxDiscount'] as num?)?.toDouble(),
      validFrom: DateTime.parse(json['validFrom']),
      validUntil: DateTime.parse(json['validUntil']),
      usageLimit: json['usageLimit'] ?? 100,
      usedCount: json['usedCount'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }
}

@HiveType(typeId: 5)
enum VoucherType {
  @HiveField(0)
  percent,

  @HiveField(1)
  fixed,
}
