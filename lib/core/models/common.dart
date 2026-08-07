// Shared read-model + enum definitions, mirroring `src/types/common.ts` and `src/types/enums.ts`
// on the web. Every enum keeps the exact same integer values and Turkish labels as the backend
// and web app, since both clients render the same values.

/// A small (id, name) pair - mirrors `LookupDto` (used for City/District/Neighborhood references).
class LookupDto {
  final int id;
  final String name;

  const LookupDto({required this.id, required this.name});

  factory LookupDto.fromJson(Map<String, dynamic> json) {
    return LookupDto(id: json['id'] as int, name: json['name'] as String);
  }
}

enum ExpenseDistributionMode {
  bySharefactor(0, 'Arsa Payına Göre'),
  equalSplit(1, 'Eşit Paylaşım');

  final int value;
  final String label;
  const ExpenseDistributionMode(this.value, this.label);

  static ExpenseDistributionMode fromValue(int value) =>
      values.firstWhere((mode) => mode.value == value, orElse: () => bySharefactor);
}

enum IssueStatus {
  open(0, 'Açık'),
  inProgress(1, 'İşlemde'),
  resolved(2, 'Çözüldü');

  final int value;
  final String label;
  const IssueStatus(this.value, this.label);

  static IssueStatus fromValue(int value) => values.firstWhere((s) => s.value == value, orElse: () => open);
}

enum SosStatus {
  safeConfirmed(0, 'Güvendeyim'),
  helpNeeded(1, 'Yardım Lazım');

  final int value;
  final String label;
  const SosStatus(this.value, this.label);

  static SosStatus fromValue(int value) =>
      values.firstWhere((s) => s.value == value, orElse: () => safeConfirmed);
}

enum FlatMemberRole {
  unverifiedResident(0, 'Onay Bekleyen Sakin'),
  resident(1, 'Sakin'),
  manager(2, 'Yönetici'),
  owner(3, 'Malik');

  final int value;
  final String label;
  const FlatMemberRole(this.value, this.label);

  static FlatMemberRole fromValue(int value) =>
      values.firstWhere((r) => r.value == value, orElse: () => resident);
}

enum ReservationStatus {
  confirmed(0, 'Onaylı'),
  cancelled(1, 'İptal Edildi'),
  pending(2, 'Beklemede'),
  rejected(3, 'Reddedildi');

  final int value;
  final String label;
  const ReservationStatus(this.value, this.label);

  static ReservationStatus fromValue(int value) =>
      values.firstWhere((s) => s.value == value, orElse: () => pending);
}

enum ResourceType {
  parking(0, 'Otopark Alanı'),
  commonArea(1, 'Ortak Alan');

  final int value;
  final String label;
  const ResourceType(this.value, this.label);

  static ResourceType fromValue(int value) => values.firstWhere((t) => t.value == value, orElse: () => parking);
}

enum P2PRequestStatus {
  open(0, 'Açık'),
  fulfilled(1, 'Karşılandı'),
  cancelled(2, 'İptal Edildi');

  final int value;
  final String label;
  const P2PRequestStatus(this.value, this.label);

  static P2PRequestStatus fromValue(int value) => values.firstWhere((s) => s.value == value, orElse: () => open);
}
