import '../../../core/models/common.dart';

/// Mirrors `types/location.ts`.
class CityDto {
  final int id;
  final String name;

  const CityDto({required this.id, required this.name});

  factory CityDto.fromJson(Map<String, dynamic> json) => CityDto(id: json['id'] as int, name: json['name'] as String);
}

class DistrictDto {
  final int id;
  final LookupDto city;
  final String name;

  const DistrictDto({required this.id, required this.city, required this.name});

  factory DistrictDto.fromJson(Map<String, dynamic> json) => DistrictDto(
        id: json['id'] as int,
        city: LookupDto.fromJson(json['city'] as Map<String, dynamic>),
        name: json['name'] as String,
      );
}

class NeighborhoodDto {
  final int id;
  final LookupDto district;
  final String name;

  const NeighborhoodDto({required this.id, required this.district, required this.name});

  factory NeighborhoodDto.fromJson(Map<String, dynamic> json) => NeighborhoodDto(
        id: json['id'] as int,
        district: LookupDto.fromJson(json['district'] as Map<String, dynamic>),
        name: json['name'] as String,
      );
}
