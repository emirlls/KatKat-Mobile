/// Mirrors `types/residentInvitation.ts`.
class ResidentInvitationDto {
  final String id;
  final String flatId;
  final String code;
  final String expiresAt;
  final String? redeemedAt;

  const ResidentInvitationDto({
    required this.id,
    required this.flatId,
    required this.code,
    required this.expiresAt,
    required this.redeemedAt,
  });

  factory ResidentInvitationDto.fromJson(Map<String, dynamic> json) => ResidentInvitationDto(
        id: json['id'] as String,
        flatId: json['flatId'] as String,
        code: json['code'] as String,
        expiresAt: json['expiresAt'] as String,
        redeemedAt: json['redeemedAt'] as String?,
      );
}
