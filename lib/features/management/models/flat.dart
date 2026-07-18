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
  final String? name;
  final String? surname;
  final FlatMemberRole role;

  const FlatMemberDto({
    required this.id,
    required this.flatId,
    required this.userId,
    required this.userName,
    required this.name,
    required this.surname,
    required this.role,
  });

  factory FlatMemberDto.fromJson(Map<String, dynamic> json) => FlatMemberDto(
        id: json['id'] as String,
        flatId: json['flatId'] as String,
        userId: json['userId'] as String,
        userName: json['userName'] as String,
        name: json['name'] as String?,
        surname: json['surname'] as String?,
        role: FlatMemberRole.fromValue(json['role'] as int),
      );
}
