class Pahlawan {
  const Pahlawan({
    required this.name,
    required this.birthYear,
    required this.deathYear,
    required this.ascensionYear,
    required this.description,
  });

  final String name;
  final String birthYear;
  final String deathYear;
  final String ascensionYear;
  final String description;

  factory Pahlawan.fromJson(Map<String, dynamic> json) {
    return Pahlawan(
      name: (json['name'] ?? '').toString().trim(),
      birthYear: (json['birth_year'] ?? '').toString().trim(),
      deathYear: (json['death_year'] ?? '').toString().trim(),
      ascensionYear: (json['ascension_year'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
    );
  }

  String get birthYearTampil => birthYear.isEmpty ? '-' : birthYear;
  String get deathYearTampil => deathYear.isEmpty ? '-' : deathYear;
  String get ascensionYearTampil => ascensionYear.isEmpty ? '-' : ascensionYear;
  String get descriptionTampil =>
      description.isEmpty ? 'Belum ada deskripsi.' : description;
}
