import '../../../core/models/common.dart';

/// Mirrors `types/resource.ts`'s ResourceReservation DTOs.
class ResourceReservationDto {
  final String id;
  final String resourceId;
  final String? flatId;
  final String? flatNumber;
  final String? buildingId;
  final String? buildingName;
  final String reservedByUserId;
  final String startTime;
  final String endTime;
  final ReservationStatus status;
  final String? rejectionReason;

  const ResourceReservationDto({
    required this.id,
    required this.resourceId,
    required this.flatId,
    required this.flatNumber,
    required this.buildingId,
    required this.buildingName,
    required this.reservedByUserId,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.rejectionReason,
  });

  factory ResourceReservationDto.fromJson(Map<String, dynamic> json) => ResourceReservationDto(
        id: json['id'] as String,
        resourceId: json['resourceId'] as String,
        flatId: json['flatId'] as String?,
        flatNumber: json['flatNumber'] as String?,
        buildingId: json['buildingId'] as String?,
        buildingName: json['buildingName'] as String?,
        reservedByUserId: json['reservedByUserId'] as String,
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        status: ReservationStatus.fromValue(json['status'] as int),
        rejectionReason: json['rejectionReason'] as String?,
      );
}

class CreateResourceReservationDto {
  final String resourceId;
  final String startTime;
  final String endTime;

  const CreateResourceReservationDto({required this.resourceId, required this.startTime, required this.endTime});

  Map<String, dynamic> toJson() => {'resourceId': resourceId, 'startTime': startTime, 'endTime': endTime};
}
