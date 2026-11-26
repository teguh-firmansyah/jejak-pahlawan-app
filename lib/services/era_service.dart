import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/services/api_client.dart';

class EraService {
  EraService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<Era>> getAll() async {
    final body = await _api.get('/eras');
    return (body['data'] as List)
        .map((e) => Era.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Era> create({required String name, String description = ''}) async {
    final body = await _api.post('/eras', {
      'name': name,
      'description': description,
    });
    return Era.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Era> update({
    required int id,
    required String name,
    String description = '',
  }) async {
    final body = await _api.put('/eras/$id', {
      'name': name,
      'description': description,
    });
    return Era.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _api.delete('/eras/$id');
  }
}
