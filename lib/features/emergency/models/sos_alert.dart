import '../../../core/models/common.dart';

/// Mirrors `types/sosAlert.ts`.
class SosAlertDto {
  final String id;
  final String complexId;
  final String flatId;
  final String flatNumber;
  final String buildingName;
  final String reporterUserId;
  final SosStatus status;
  final String? resolvedAt;
  final String? resolvedByUserId;

  const SosAlertDto({
    required this.id,
    required this.complexId,
    required this.flatId,
    required this.flatNumber,
    required this.buildingName,
    required this.reporterUserId,
    required this.status,
    required this.resolvedAt,
    required this.resolvedByUserId,
  });

  factory SosAlertDto.fromJson(Map<String, dynamic> json) => SosAlertDto(
        id: json['id'] as String,
        complexId: json['complexId'] as String,
        flatId: json['flatId'] as String,
        flatNumber: json['flatNumber'] as String,
        buildingName: json['buildingName'] as String,
        reporterUserId: json['reporterUserId'] as String,
        status: SosStatus.fromValue(json['status'] as int),
        resolvedAt: json['resolvedAt'] as String?,
        resolvedByUserId: json['resolvedByUserId'] as String?,
      );
}
