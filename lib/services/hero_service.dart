import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jejak_pahlawan/core/api_constant.dart';
import 'package:jejak_pahlawan/models/pahlawan.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';

class HeroService {
  Future<List<Pahlawan>> fetchAll() async {
    try {
      final res = await http
          .get(Uri.parse(ApiConstant.heroesUrl))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw ApiException(
          'Gagal memuat daftar pahlawan (${res.statusCode}).',
          statusCode: res.statusCode,
        );
      }
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List;
      return list
          .map((e) => Pahlawan.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat memuat daftar pahlawan. Periksa koneksi internet.',
      );
    }
  }
}
