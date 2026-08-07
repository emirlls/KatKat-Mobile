/// Mirrors `types/userPreference.ts`.
class UserPreferenceDto {
  final String id;
  final String userId;
  final bool receiveNeighborRequestNotifications;

  const UserPreferenceDto({required this.id, required this.userId, required this.receiveNeighborRequestNotifications});

  factory UserPreferenceDto.fromJson(Map<String, dynamic> json) => UserPreferenceDto(
        id: json['id'] as String,
        userId: json['userId'] as String,
        receiveNeighborRequestNotifications: json['receiveNeighborRequestNotifications'] as bool,
      );
}
