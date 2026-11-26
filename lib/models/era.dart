class Era {
  const Era({
    required this.id,
    required this.name,
    required this.description,
    required this.heroNotesCount,
  });

  final int id;
  final String name;
  final String description;
  final int heroNotesCount;

  factory Era.fromJson(Map<String, dynamic> json) {
    return Era(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      heroNotesCount: (json['hero_notes_count'] as num?)?.toInt() ?? 0,
    );
  }
}
