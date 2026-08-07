import '../../../core/models/common.dart';

/// Mirrors `types/resource.ts`'s Resource DTOs.
class ResourceDto {
  final String id;
  final String complexId;
  final String name;
  final ResourceType type;

  const ResourceDto({required this.id, required this.complexId, required this.name, required this.type});

  factory ResourceDto.fromJson(Map<String, dynamic> json) => ResourceDto(
        id: json['id'] as String,
        complexId: json['complexId'] as String,
        name: json['name'] as String,
        type: ResourceType.fromValue(json['type'] as int),
      );
}

class CreateResourceDto {
  final String complexId;
  final String name;
  final ResourceType type;

  const CreateResourceDto({required this.complexId, required this.name, required this.type});

  Map<String, dynamic> toJson() => {'complexId': complexId, 'name': name, 'type': type.value};
}
