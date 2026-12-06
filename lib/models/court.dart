import 'package:hive/hive.dart';

part 'court.g.dart';

@HiveType(typeId: 1)
class Court extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double pricePerHour; // Giá VNĐ/giờ

  @HiveField(3)
  String location;

  @HiveField(4)
  String? description;

  @HiveField(5)
  String? imageUrl;

  @HiveField(6)
  bool isVip;

  @HiveField(7)
  double rating;

  @HiveField(8)
  String? operatingHours;

  @HiveField(9)
  String district; // Quận/Huyện

  @HiveField(10)
  String address; // Địa chỉ chi tiết

  @HiveField(11)
  List<String> amenities; // Tiện ích: Wifi, Parking, Điều hòa, etc.

  @HiveField(12)
  String courtType; // Loại sân: indoor (trong nhà), outdoor (ngoài trời)

  @HiveField(13)
  double distance; // Khoảng cách (km)

  @HiveField(14)
  int totalReviews; // Tổng số đánh giá

  @HiveField(15)
  String? phoneNumber; // Số điện thoại liên hệ

  Court({
    required this.id,
    required this.name,
    required this.pricePerHour,
    required this.location,
    required this.district,
    required this.address,
    this.description,
    this.imageUrl,
    this.isVip = false,
    this.rating = 4.5,
    this.operatingHours = '06:00 - 22:00',
    this.amenities = const [],
    this.courtType = 'outdoor',
    this.distance = 0.0,
    this.totalReviews = 0,
    this.phoneNumber,
  });

  String get formattedPrice {
    return '${(pricePerHour / 1000).toStringAsFixed(0)}k';
  }

  String get courtTypeText {
    return courtType == 'indoor' ? 'Trong nhà' : 'Ngoài trời';
  }

  String get distanceText {
    return '${distance.toStringAsFixed(1)} km';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pricePerHour': pricePerHour,
      'location': location,
      'district': district,
      'address': address,
      'description': description,
      'imageUrl': imageUrl,
      'isVip': isVip,
      'rating': rating,
      'operatingHours': operatingHours,
      'amenities': amenities,
      'courtType': courtType,
      'distance': distance,
      'totalReviews': totalReviews,
      'phoneNumber': phoneNumber,
    };
  }

  factory Court.fromJson(Map<String, dynamic> json) {
    return Court(
      id: json['id'],
      name: json['name'],
      pricePerHour: (json['pricePerHour'] as num).toDouble(),
      location: json['location'],
      district: json['district'] ?? 'Bình Chánh',
      address: json['address'] ?? '',
      description: json['description'],
      imageUrl: json['imageUrl'],
      isVip: json['isVip'] ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      operatingHours: json['operatingHours'] ?? '06:00 - 22:00',
      amenities: json['amenities'] != null
          ? List<String>.from(json['amenities'])
          : [],
      courtType: json['courtType'] ?? 'outdoor',
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['totalReviews'] ?? 0,
      phoneNumber: json['phoneNumber'] as String?,
    );
  }
}
