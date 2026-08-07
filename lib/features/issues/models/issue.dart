import '../../../core/models/common.dart';

/// Mirrors `types/issue.ts`.
class IssueDto {
  final String id;
  final String complexId;
  final String? buildingId;
  final String? buildingName;
  final String reporterUserId;
  final String title;
  final String? description;
  final String? photoUrl;
  final IssueStatus statuses;
  final String? resolvedAt;
  final String? resolvedByUserId;

  const IssueDto({
    required this.id,
    required this.complexId,
    required this.buildingId,
    required this.buildingName,
    required this.reporterUserId,
    required this.title,
    required this.description,
    required this.photoUrl,
    required this.statuses,
    required this.resolvedAt,
    required this.resolvedByUserId,
  });

  factory IssueDto.fromJson(Map<String, dynamic> json) => IssueDto(
        id: json['id'] as String,
        complexId: json['complexId'] as String,
        buildingId: json['buildingId'] as String?,
        buildingName: json['buildingName'] as String?,
        reporterUserId: json['reporterUserId'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        photoUrl: json['photoUrl'] as String?,
        statuses: IssueStatus.fromValue(json['statuses'] as int),
        resolvedAt: json['resolvedAt'] as String?,
        resolvedByUserId: json['resolvedByUserId'] as String?,
      );
}

class CreateIssueDto {
  final String complexId;
  final String? buildingId;
  final String title;
  final String? description;

  const CreateIssueDto({required this.complexId, required this.buildingId, required this.title, required this.description});

  Map<String, dynamic> toJson() => {'complexId': complexId, 'buildingId': buildingId, 'title': title, 'description': description};
}
