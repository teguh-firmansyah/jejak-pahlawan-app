import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jejak_pahlawan/constants/api_constant.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/token_storage.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) => _send('GET', path, query: query, auth: auth);

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) => _send('POST', path, body: body, auth: auth);

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool auth = true,
  }) async {
    var uri = Uri.parse('${ApiConstant.baseUrl}$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }

    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (auth) {
      final token = await TokenStorage.read();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    http.Response res;
    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      res = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException('Server tidak merespons. Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Pastikan Laravel menyala.',
      );
    }

    dynamic data;
    if (res.bodyBytes.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } on FormatException {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }
    throw ApiException(
      _pesanError(res.statusCode, data, auth),
      statusCode: res.statusCode,
    );
  }

  String _pesanError(int code, dynamic body, bool auth) {
    String? dariServer;
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final pertama = errors.values.first;
        if (pertama is List && pertama.isNotEmpty) {
          dariServer = pertama.first.toString();
        }
      }
      dariServer ??= body['message']?.toString();
    }

    switch (code) {
      case 401:
        return auth
            ? 'Sesi berakhir. Silakan login kembali.'
            : (dariServer ?? 'Email atau password salah.');
      case 404:
        return 'Data tidak ditemukan.';
      case 409:
        return dariServer ?? 'Aksi ditolak karena data masih dipakai.';
      case 422:
        return dariServer ?? 'Data yang dikirim tidak valid.';
      case 429:
        return 'Terlalu banyak percobaan. Coba lagi sebentar.';
      default:
        return code >= 500
            ? 'Terjadi kesalahan di server.'
            : (dariServer ?? 'Terjadi kesalahan ($code).');
    }
  }
}
