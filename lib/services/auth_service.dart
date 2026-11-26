import 'package:jejak_pahlawan/models/app_user.dart';
import 'package:jejak_pahlawan/services/api_client.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/token_storage.dart';

class AuthService {
  AuthService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final body = await _api.post('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
    }, auth: false);
    return AppUser.fromJson(_ambilUser(body));
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final body = await _api.post('/login', {
      'email': email,
      'password': password,
    }, auth: false);
    final token = _ambilToken(body);
    if (token == null || token.isEmpty) {
      throw const ApiException('Respons login tidak berisi token.');
    }
    await TokenStorage.save(token);
    return AppUser.fromJson(_ambilUser(body));
  }

  Future<AppUser> currentUser() async {
    final body = await _api.get('/user');
    return AppUser.fromJson(_ambilUser(body));
  }

  Future<bool> sudahPunyaToken() async {
    final token = await TokenStorage.read();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout', {});
    } on ApiException {
      // ...
    } finally {
      await TokenStorage.clear();
    }
  }

  String? _ambilToken(dynamic body) {
    if (body is Map) {
      final langsung = body['token'];
      if (langsung != null) return langsung.toString();
      final data = body['data'];
      if (data is Map && data['token'] != null) {
        return data['token'].toString();
      }
    }
    return null;
  }

  Map<String, dynamic> _ambilUser(dynamic body) {
    if (body is Map<String, dynamic>) {
      final dalam = body['user'] ?? body['data'];
      if (dalam is Map<String, dynamic>) return dalam;
      return body;
    }
    throw const ApiException('Respons dari server tidak dikenali.');
  }
}
