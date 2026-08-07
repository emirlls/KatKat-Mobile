import '../../../core/models/common.dart';

/// Mirrors `types/complex.ts`'s leaderboard DTOs.
class LeaderboardDto {
  final int rank;
  final String complexId;
  final String complexName;
  final LookupDto city;
  final LookupDto district;
  final LookupDto neighborhood;
  final double latitude;
  final double longitude;
  final double score;
  final String calculatedAt;
  final double? distanceKm;

  const LeaderboardDto({
    required this.rank,
    required this.complexId,
    required this.complexName,
    required this.city,
    required this.district,
    required this.neighborhood,
    required this.latitude,
    required this.longitude,
    required this.score,
    required this.calculatedAt,
    required this.distanceKm,
  });

  factory LeaderboardDto.fromJson(Map<String, dynamic> json) => LeaderboardDto(
        rank: json['rank'] as int,
        complexId: json['complexId'] as String,
        complexName: json['complexName'] as String,
        city: LookupDto.fromJson(json['city'] as Map<String, dynamic>),
        district: LookupDto.fromJson(json['district'] as Map<String, dynamic>),
        neighborhood: LookupDto.fromJson(json['neighborhood'] as Map<String, dynamic>),
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        score: (json['score'] as num).toDouble(),
        calculatedAt: json['calculatedAt'] as String,
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      );
}

class DistrictLeaderboardDto {
  final LookupDto district;
  final List<LeaderboardDto> entries;

  const DistrictLeaderboardDto({required this.district, required this.entries});

  factory DistrictLeaderboardDto.fromJson(Map<String, dynamic> json) => DistrictLeaderboardDto(
        district: LookupDto.fromJson(json['district'] as Map<String, dynamic>),
        entries: (json['entries'] as List<dynamic>).map((e) => LeaderboardDto.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class NeighborhoodLeaderboardDto {
  final LookupDto district;
  final LookupDto neighborhood;
  final List<LeaderboardDto> entries;

  const NeighborhoodLeaderboardDto({required this.district, required this.neighborhood, required this.entries});

  factory NeighborhoodLeaderboardDto.fromJson(Map<String, dynamic> json) => NeighborhoodLeaderboardDto(
        district: LookupDto.fromJson(json['district'] as Map<String, dynamic>),
        neighborhood: LookupDto.fromJson(json['neighborhood'] as Map<String, dynamic>),
        entries: (json['entries'] as List<dynamic>).map((e) => LeaderboardDto.fromJson(e as Map<String, dynamic>)).toList(),
      );
}
