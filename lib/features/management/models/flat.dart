import '../../../core/models/common.dart';

/// Mirrors `types/building.ts`'s Flat/FlatMember DTOs.
class FlatDto {
  final String id;
  final String buildingId;
  final String flatNumber;
  final int? floorNumber;
  final double shareFactor;

  const FlatDto({
    required this.id,
    required this.buildingId,
    required this.flatNumber,
    required this.floorNumber,
    required this.shareFactor,
  });

  factory FlatDto.fromJson(Map<String, dynamic> json) => FlatDto(
        id: json['id'] as String,
        buildingId: json['buildingId'] as String,
        flatNumber: json['flatNumber'] as String,
        floorNumber: json['floorNumber'] as int?,
        shareFactor: (json['shareFactor'] as num).toDouble(),
      );
}

class CreateFlatDto {
  final String buildingId;
  final String flatNumber;
  final int? floorNumber;
  final double shareFactor;

  const CreateFlatDto({
    required this.buildingId,
    required this.flatNumber,
    required this.floorNumber,
    required this.shareFactor,
  });

  Map<String, dynamic> toJson() =>
      {'buildingId': buildingId, 'flatNumber': flatNumber, 'floorNumber': floorNumber, 'shareFactor': shareFactor};
}

class UpdateFlatDto {
  final String flatNumber;
  final int? floorNumber;
  final double shareFactor;

  const UpdateFlatDto({required this.flatNumber, required this.floorNumber, required this.shareFactor});

  Map<String, dynamic> toJson() => {'flatNumber': flatNumber, 'floorNumber': floorNumber, 'shareFactor': shareFactor};
}

class FlatMemberDto {
  final String id;
  final String flatId;
  final String userId;
  final String userName;
  final FlatMemberRole role;

  const FlatMemberDto({
    required this.id,
    required this.flatId,
    required this.userId,
    required this.userName,
    required this.role,
  });

  factory FlatMemberDto.fromJson(Map<String, dynamic> json) => FlatMemberDto(
        id: json['id'] as String,
        flatId: json['flatId'] as String,
        userId: json['userId'] as String,
        userName: json['userName'] as String,
        role: FlatMemberRole.fromValue(json['role'] as int),
      );
}

class UpdateResidentInfoDto {
  final String userName;
  final String email;
  final String phoneNumber;

  const UpdateResidentInfoDto({required this.userName, required this.email, required this.phoneNumber});

  factory UpdateResidentInfoDto.fromJson(Map<String, dynamic> json) => UpdateResidentInfoDto(
        userName: json['userName'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String,
      );

  Map<String, dynamic> toJson() => {'userName': userName, 'email': email, 'phoneNumber': phoneNumber};
}
