import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

class ApiFailure implements Exception {
  const ApiFailure(this.message, [this.status]);
  final String message;
  final int? status;
  @override
  String toString() => message;
}

class Api {
  Api({required this.token, this.origin = defaultOrigin, http.Client? client})
    : client = client ?? http.Client();
  static const defaultOrigin = String.fromEnvironment(
    'LOMBA_ORIGIN',
    defaultValue: 'https://lomba.farizhermawan.web.id',
  );
  final String origin;
  final String token;
  final http.Client client;

  Future<Map<String, dynamic>> send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$origin/api/$path'))
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    if (token.isNotEmpty) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401) {
        throw const ApiFailure('Sesi berakhir. Silakan masuk lagi.', 401);
      }
      if (response.statusCode >= 500) {
        throw const ApiFailure('Server belum siap. Coba lagi nanti.');
      }
      if (response.statusCode == 204) return {};
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiFailure(
          data['message'] ?? 'Permintaan ditolak.',
          response.statusCode,
        );
      }
      return data;
    } on ApiFailure {
      rethrow;
    } on FormatException {
      throw const ApiFailure('Respons server tidak valid.');
    } catch (_) {
      throw const ApiFailure(
        'Gagal menghubungi server. Periksa koneksi lalu muat ulang.',
      );
    }
  }

  void close() => client.close();
}

class MobileLogin {
  static const storage = FlutterSecureStorage();
  static const key = 'session:${Api.defaultOrigin}';

  static Future<String> google() async {
    final api = Api(token: '');
    try {
      final options = await api.send('GET', 'auth/options');
      if (options['google'] != true) {
        throw const ApiFailure('Login Google belum tersedia.');
      }
    } finally {
      api.close();
    }
    final random = Random.secure();
    final verifier = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final challenge = sha256.convert(utf8.encode(verifier));
    final result = Uri.parse(
      await FlutterWebAuth2.authenticate(
        url: '${Api.defaultOrigin}/auth/google?challenge=$challenge',
        callbackUrlScheme: 'lombalomba',
      ),
    );
    final code = result.queryParameters['code'];
    if (result.scheme != 'lombalomba' ||
        result.host != 'login' ||
        code == null) {
      throw const ApiFailure('Login Google dibatalkan.');
    }
    return exchange(code, verifier);
  }

  static Future<String> exchange(String code, String verifier) async {
    final client = Api(token: '');
    try {
      final data = await client.send('POST', 'auth/exchange', {
        'code': code,
        'verifier': verifier,
      });
      return data['token'] as String;
    } finally {
      client.close();
    }
  }

  static Future<String> development(String ticket) {
    final parts = ticket.trim().split('.');
    if (!kDebugMode || parts.length != 2) {
      throw const ApiFailure('Kode tidak valid.');
    }
    return exchange(parts.first, parts.last);
  }
}
