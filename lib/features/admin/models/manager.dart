import '../../../core/models/common.dart';

/// Mirrors `types/admin.ts`.
class ManagerListItemDto {
  final String id;
  final String tenantId;
  final String userName;
  final String email;
  final String? phoneNumber;
  final bool isActive;
  final String? complexId;
  final String? complexName;
  final LookupDto? city;
  final LookupDto? district;
  final LookupDto? neighborhood;
  final String creationTime;

  const ManagerListItemDto({
    required this.id,
    required this.tenantId,
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.isActive,
    required this.complexId,
    required this.complexName,
    required this.city,
    required this.district,
    required this.neighborhood,
    required this.creationTime,
  });

  factory ManagerListItemDto.fromJson(Map<String, dynamic> json) => ManagerListItemDto(
        id: json['id'] as String,
        tenantId: json['tenantId'] as String,
        userName: json['userName'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String?,
        isActive: json['isActive'] as bool,
        complexId: json['complexId'] as String?,
        complexName: json['complexName'] as String?,
        city: json['city'] != null ? LookupDto.fromJson(json['city'] as Map<String, dynamic>) : null,
        district: json['district'] != null ? LookupDto.fromJson(json['district'] as Map<String, dynamic>) : null,
        neighborhood: json['neighborhood'] != null ? LookupDto.fromJson(json['neighborhood'] as Map<String, dynamic>) : null,
        creationTime: json['creationTime'] as String,
      );
}

class UpdateManagerDto {
  final String userName;
  final String email;
  final String phoneNumber;

  const UpdateManagerDto({required this.userName, required this.email, required this.phoneNumber});

  Map<String, dynamic> toJson() => {'userName': userName, 'email': email, 'phoneNumber': phoneNumber};
}

class CreateManagerDto {
  final String userName;
  final String email;
  final String phoneNumber;
  final String password;
  final CreateComplexSiteDto site;

  const CreateManagerDto({
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.site,
  });

  Map<String, dynamic> toJson() =>
      {'userName': userName, 'email': email, 'phoneNumber': phoneNumber, 'password': password, 'site': site.toJson()};
}

/// The nested `CreateComplexDto` used only inside `CreateManagerDto.site` (distinct from the
/// management module's `UpdateComplexDto` since this one also carries `subscriptionStartDate`).
class CreateComplexSiteDto {
  final String name;
  final int neighborhoodId;
  final String? address;
  final double latitude;
  final double longitude;
  final String subscriptionStartDate;

  const CreateComplexSiteDto({
    required this.name,
    required this.neighborhoodId,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.subscriptionStartDate,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'neighborhoodId': neighborhoodId,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'subscriptionStartDate': subscriptionStartDate,
      };
}
