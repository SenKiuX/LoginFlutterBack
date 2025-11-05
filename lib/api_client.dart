import 'dart:convert';
import 'package:http/http.dart' as http;
import 'services/auth_service.dart';

class ApiClient {
  final AuthService auth;
  final http.Client _client = http.Client();

  ApiClient(this.auth);

  Future<http.Response> get(String url) async {
    final token = await auth.token;
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final res = await _client.get(Uri.parse(url), headers: headers);

    if (res.statusCode == 401) {
      // try refresh once
      final refreshed = await auth.refreshAccessToken();
      if (refreshed) {
        final newToken = await auth.token;
        final newHeaders = <String, String>{'Content-Type': 'application/json'};
        if (newToken != null) newHeaders['Authorization'] = 'Bearer $newToken';
        return await _client.get(Uri.parse(url), headers: newHeaders);
      }
      // token expired or invalid -> log out
      await auth.logout();
    }

    return res;
  }

  Future<http.Response> post(String url, Map<String, dynamic> body) async {
    final token = await auth.token;
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final res = await _client.post(Uri.parse(url), headers: headers, body: jsonEncode(body));

    if (res.statusCode == 401) {
      final refreshed = await auth.refreshAccessToken();
      if (refreshed) {
        final newToken = await auth.token;
        final newHeaders = <String, String>{'Content-Type': 'application/json'};
        if (newToken != null) newHeaders['Authorization'] = 'Bearer $newToken';
        return await _client.post(Uri.parse(url), headers: newHeaders, body: jsonEncode(body));
      }
      await auth.logout();
    }

    return res;
  }
}
