class HeroNote {
  const HeroNote({
    required this.id,
    required this.eraId,
    required this.eraName,
    required this.name,
    required this.birthYear,
    required this.deathYear,
    required this.ascensionYear,
    required this.summary,
  });

  final int id;
  final int eraId;
  final String eraName;
  final String name;
  final String birthYear;
  final String deathYear;
  final String ascensionYear;
  final String summary;

  factory HeroNote.fromJson(Map<String, dynamic> json) {
    final era = json['era'];
    return HeroNote(
      id: (json['id'] as num).toInt(),
      eraId: (json['era_id'] as num).toInt(),
      eraName: era is Map ? (era['name'] ?? '').toString() : '',
      name: (json['name'] ?? '').toString(),
      birthYear: (json['birth_year'] ?? '').toString(),
      deathYear: (json['death_year'] ?? '').toString(),
      ascensionYear: (json['ascension_year'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
    );
  }
}
