import '../../../core/models/common.dart';

/// Mirrors `types/p2pRequest.ts`.
class P2PRequestDto {
  final String id;
  final String complexId;
  final String requesterUserId;
  final String title;
  final String? description;
  final String? neededUntil;
  final P2PRequestStatus status;
  final String? fulfilledByUserId;
  final String? fulfilledAt;

  const P2PRequestDto({
    required this.id,
    required this.complexId,
    required this.requesterUserId,
    required this.title,
    required this.description,
    required this.neededUntil,
    required this.status,
    required this.fulfilledByUserId,
    required this.fulfilledAt,
  });

  factory P2PRequestDto.fromJson(Map<String, dynamic> json) => P2PRequestDto(
        id: json['id'] as String,
        complexId: json['complexId'] as String,
        requesterUserId: json['requesterUserId'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        neededUntil: json['neededUntil'] as String?,
        status: P2PRequestStatus.fromValue(json['status'] as int),
        fulfilledByUserId: json['fulfilledByUserId'] as String?,
        fulfilledAt: json['fulfilledAt'] as String?,
      );
}

class CreateP2PRequestDto {
  final String complexId;
  final String title;
  final String? description;
  final String? neededUntil;

  const CreateP2PRequestDto({required this.complexId, required this.title, required this.description, required this.neededUntil});

  Map<String, dynamic> toJson() => {'complexId': complexId, 'title': title, 'description': description, 'neededUntil': neededUntil};
}
