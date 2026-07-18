import '../../../core/models/common.dart';
import '../../management/models/complex.dart';

/// Mirrors `types/complex.ts`'s admin-only cross-tenant shapes.
class AdminComplexListItemDto {
  final ComplexDto complex;
  final String? tenantId;

  const AdminComplexListItemDto({required this.complex, required this.tenantId});

  factory AdminComplexListItemDto.fromJson(Map<String, dynamic> json) => AdminComplexListItemDto(
        complex: ComplexDto.fromJson(json['complex'] as Map<String, dynamic>),
        tenantId: json['tenantId'] as String?,
      );
}

class AdminSiteDetailDto {
  final ComplexDto complex;
  final String? tenantId;
  final List<AdminBuildingDetailDto> buildings;

  const AdminSiteDetailDto({required this.complex, required this.tenantId, required this.buildings});

  factory AdminSiteDetailDto.fromJson(Map<String, dynamic> json) => AdminSiteDetailDto(
        complex: ComplexDto.fromJson(json['complex'] as Map<String, dynamic>),
        tenantId: json['tenantId'] as String?,
        buildings: (json['buildings'] as List<dynamic>).map((e) => AdminBuildingDetailDto.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class AdminBuildingDetailDto {
  final String id;
  final String name;
  final int? floorCount;
  final List<AdminFlatDetailDto> flats;

  const AdminBuildingDetailDto({required this.id, required this.name, required this.floorCount, required this.flats});

  factory AdminBuildingDetailDto.fromJson(Map<String, dynamic> json) => AdminBuildingDetailDto(
        id: json['id'] as String,
        name: json['name'] as String,
        floorCount: json['floorCount'] as int?,
        flats: (json['flats'] as List<dynamic>).map((e) => AdminFlatDetailDto.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class AdminFlatDetailDto {
  final String id;
  final String flatNumber;
  final int? floorNumber;
  final double shareFactor;
  final List<AdminResidentDto> residents;

  const AdminFlatDetailDto({
    required this.id,
    required this.flatNumber,
    required this.floorNumber,
    required this.shareFactor,
    required this.residents,
  });

  factory AdminFlatDetailDto.fromJson(Map<String, dynamic> json) => AdminFlatDetailDto(
        id: json['id'] as String,
        flatNumber: json['flatNumber'] as String,
        floorNumber: json['floorNumber'] as int?,
        shareFactor: (json['shareFactor'] as num).toDouble(),
        residents: (json['residents'] as List<dynamic>).map((e) => AdminResidentDto.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class AdminResidentDto {
  final String id;
  final String userName;
  final FlatMemberRole role;

  const AdminResidentDto({required this.id, required this.userName, required this.role});

  factory AdminResidentDto.fromJson(Map<String, dynamic> json) => AdminResidentDto(
        id: json['id'] as String,
        userName: json['userName'] as String,
        role: FlatMemberRole.fromValue(json['role'] as int),
      );
}
