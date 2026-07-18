/// Mirrors `types/building.ts`'s `BuildingDto`.
class BuildingDto {
  final String id;
  final String complexId;
  final String name;
  final int? floorCount;

  const BuildingDto({required this.id, required this.complexId, required this.name, required this.floorCount});

  factory BuildingDto.fromJson(Map<String, dynamic> json) => BuildingDto(
        id: json['id'] as String,
        complexId: json['complexId'] as String,
        name: json['name'] as String,
        floorCount: json['floorCount'] as int?,
      );
}

class CreateBuildingDto {
  final String complexId;
  final String name;
  final int? floorCount;

  const CreateBuildingDto({required this.complexId, required this.name, required this.floorCount});

  Map<String, dynamic> toJson() => {'complexId': complexId, 'name': name, 'floorCount': floorCount};
}

class UpdateBuildingDto {
  final String name;
  final int? floorCount;

  const UpdateBuildingDto({required this.name, required this.floorCount});

  Map<String, dynamic> toJson() => {'name': name, 'floorCount': floorCount};
}
