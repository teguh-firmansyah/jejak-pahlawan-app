import 'package:jejak_pahlawan/models/hero_note.dart';
import 'package:jejak_pahlawan/services/api_client.dart';

class HeroNoteService {
  HeroNoteService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<HeroNote>> getAll({int? eraId}) async {
    final body = await _api.get(
      '/hero-notes',
      query: eraId == null ? null : {'era_id': eraId.toString()},
    );
    return (body['data'] as List)
        .map((e) => HeroNote.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<HeroNote> create({
    required int eraId,
    required String name,
    String birthYear = '',
    String deathYear = '',
    String ascensionYear = '',
    String summary = '',
  }) async {
    final body = await _api.post(
      '/hero-notes',
      _payload(eraId, name, birthYear, deathYear, ascensionYear, summary),
    );
    return HeroNote.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<HeroNote> update({
    required int id,
    required int eraId,
    required String name,
    String birthYear = '',
    String deathYear = '',
    String ascensionYear = '',
    String summary = '',
  }) async {
    final body = await _api.put(
      '/hero-notes/$id',
      _payload(eraId, name, birthYear, deathYear, ascensionYear, summary),
    );
    return HeroNote.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _api.delete('/hero-notes/$id');
  }

  Map<String, dynamic> _payload(
    int eraId,
    String name,
    String birthYear,
    String deathYear,
    String ascensionYear,
    String summary,
  ) {
    return {
      'era_id': eraId,
      'name': name,
      'birth_year': birthYear,
      'death_year': deathYear,
      'ascension_year': ascensionYear,
      'summary': summary,
    };
  }
}
