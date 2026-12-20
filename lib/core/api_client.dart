import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Raqamli xatolik (server `success:false` qaytarsa).
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Laravel ilovasi bilan ishlash uchun oddiy HTTP mijoz.
///
/// Auth sessiya cookie (`laravel-session`) orqali ishlaydi.
/// Sabab: `routes/web.php` dagi `auth()->check()` va CSRF istisnosi
/// (`api/*`) sessiyaga tayanadi.
class ApiClient {
  ApiClient({this.baseUrl = ''});

  String baseUrl;

  final Map<String, String> _cookies = {};
  final http.Client _http = http.Client();

  /// Cookie o'zgarganda chaqiriladi (saqlash uchun).
  void Function()? onCookiesChanged;

  Map<String, String> get cookies => Map.unmodifiable(_cookies);

  void restoreCookies(Map<String, String> saved) {
    _cookies
      ..clear()
      ..addAll(saved);
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse('$base$path');
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, '$v')),
    );
  }

  Map<String, String> _headers({bool json = false}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
    };
    if (json) {
      headers['Content-Type'] = 'application/json';
    }
    if (_cookies.isNotEmpty) {
      headers['Cookie'] =
          _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
    }
    return headers;
  }

  void _storeCookies(http.Response response) {
    final raw = response.headers['set-cookie'];
    if (raw == null) {
      return;
    }
    // Bir javobda bir nechta Set-Cookie bo'lishi mumkin.
    final parts = raw.split(RegExp(r',(?=\s*[^;,=\s]+=)'));
    for (final part in parts) {
      final pair = part.split(';').first.trim();
      final eq = pair.indexOf('=');
      if (eq <= 0) {
        continue;
      }
      final name = pair.substring(0, eq).trim();
      final value = pair.substring(eq + 1).trim();
      if (value.isEmpty) {
        _cookies.remove(name);
      } else {
        _cookies[name] = value;
      }
    }
    onCookiesChanged?.call();
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) =>
      _send('POST', path, body: body, query: query);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    if (baseUrl.isEmpty) {
      throw ApiException('Server manzili kiritilmagan');
    }

    final uri = _uri(path, query);
    late http.Response response;
    try {
      final headers = _headers(json: body != null);
      final encoded = body == null ? null : jsonEncode(body);
      response = switch (method) {
        'GET' => await _http.get(uri, headers: headers),
        'POST' => await _http.post(uri, headers: headers, body: encoded),
        'PUT' => await _http.put(uri, headers: headers, body: encoded),
        'DELETE' => await _http.delete(uri, headers: headers, body: encoded),
        _ => throw ApiException('Noma\'lum metod: $method'),
      };
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Serverga ulanib bo\'lmadi: $e');
    }

    _storeCookies(response);
    return _parse(response);
  }

  Map<String, dynamic> _parse(http.Response response) {
    Map<String, dynamic> data = const {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {
        throw ApiException(
          'Server noto\'g\'ri javob qaytardi (${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode == 401) {
      throw ApiException(
        'Avval tizimga kiring',
        statusCode: response.statusCode,
      );
    }

    if (data['success'] != true) {
      throw ApiException(
        (data['message'] as String?) ?? 'Xatolik yuz berdi',
        statusCode: response.statusCode,
      );
    }

    return data;
  }

  /// Fayl (masalan avatar) yuborish — `multipart/form-data`.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String field,
    required Uint8List bytes,
    required String filename,
  }) async {
    if (baseUrl.isEmpty) {
      throw ApiException('Server manzili kiritilmagan');
    }
    late http.Response response;
    try {
      final request = http.MultipartRequest('POST', _uri(path));
      request.headers.addAll(_headers());
      request.files.add(
        http.MultipartFile.fromBytes(field, bytes, filename: filename),
      );
      final streamed = await _http.send(request);
      response = await http.Response.fromStream(streamed);
    } catch (e) {
      throw ApiException('Serverga ulanib bo\'lmadi: $e');
    }
    _storeCookies(response);
    return _parse(response);
  }

  /// Fayl yuklab olish (`/export/...`).
  Future<({Uint8List bytes, String? filename})> download(String path) async {
    if (baseUrl.isEmpty) {
      throw ApiException('Server manzili kiritilmagan');
    }
    late http.Response response;
    try {
      response = await _http.get(_uri(path), headers: _headers());
    } catch (e) {
      throw ApiException('Serverga ulanib bo\'lmadi: $e');
    }
    _storeCookies(response);
    if (response.statusCode != 200) {
      String message = 'Yuklab bo\'lmadi (${response.statusCode})';
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['message'] is String) {
          message = data['message'] as String;
        }
      } catch (_) {
        // JSON emas — standart xabar qoladi.
      }
      throw ApiException(message, statusCode: response.statusCode);
    }
    final disposition = response.headers['content-disposition'] ?? '';
    final match = RegExp(r'filename="?([^";]+)')
        .firstMatch(disposition);
    return (
      bytes: response.bodyBytes,
      filename: match?.group(1),
    );
  }

  Future<void> ping() async {
    await get('/api/ping');
  }

  void clearCookies() => _cookies.clear();
}
