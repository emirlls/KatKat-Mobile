import '../../../core/models/common.dart';

/// Mirrors `types/complex.ts`'s `ComplexDto`.
class ComplexDto {
  final String id;
  final String name;
  final LookupDto city;
  final LookupDto district;
  final LookupDto neighborhood;
  final String? address;
  final double latitude;
  final double longitude;
  final String subscriptionStartDate;
  final String? subscriptionEndDate;
  final bool isActive;
  final int buildingCount;
  final int flatCount;
  final String? managerUserName;

  const ComplexDto({
    required this.id,
    required this.name,
    required this.city,
    required this.district,
    required this.neighborhood,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.subscriptionStartDate,
    required this.subscriptionEndDate,
    required this.isActive,
    required this.buildingCount,
    required this.flatCount,
    required this.managerUserName,
  });

  factory ComplexDto.fromJson(Map<String, dynamic> json) => ComplexDto(
        id: json['id'] as String,
        name: json['name'] as String,
        city: LookupDto.fromJson(json['city'] as Map<String, dynamic>),
        district: LookupDto.fromJson(json['district'] as Map<String, dynamic>),
        neighborhood: LookupDto.fromJson(json['neighborhood'] as Map<String, dynamic>),
        address: json['address'] as String?,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        subscriptionStartDate: json['subscriptionStartDate'] as String,
        subscriptionEndDate: json['subscriptionEndDate'] as String?,
        isActive: json['isActive'] as bool,
        buildingCount: json['buildingCount'] as int,
        flatCount: json['flatCount'] as int,
        managerUserName: json['managerUserName'] as String?,
      );
}

class UpdateComplexDto {
  final String name;
  final int neighborhoodId;
  final String? address;
  final double latitude;
  final double longitude;

  const UpdateComplexDto({
    required this.name,
    required this.neighborhoodId,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'neighborhoodId': neighborhoodId,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
      };
}

class ExtendComplexSubscriptionDto {
  final String newEndDate;

  const ExtendComplexSubscriptionDto({required this.newEndDate});

  Map<String, dynamic> toJson() => {'newEndDate': newEndDate};
}
