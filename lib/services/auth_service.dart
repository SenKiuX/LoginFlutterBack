import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  final String baseUrl;

  AuthService({this.baseUrl = 'http://localhost:4000'}) : _isLoading = false;

  bool _isLoading;
  bool get isLoading => _isLoading;

  Future<String?> get token async => await _storage.read(key: 'access_token');
  Future<String?> get refreshToken async => await _storage.read(key: 'refresh_token');

  Future<bool> get isAuthenticated async {
    final t = await token;
    return t != null;
  }

  Future<void> _setLoading(bool v) async {
    _isLoading = v;
    notifyListeners();
  }

  Future<Map<String, dynamic>> register(String email, String password) async {
    await _setLoading(true);
    try {
      final res = await http.post(Uri.parse('$baseUrl/api/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}));

      if (res.statusCode == 201) {
        return {'ok': true};
      }

      return {'ok': false, 'message': res.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    } finally {
      await _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    await _setLoading(true);
    try {
      final res = await http.post(Uri.parse('$baseUrl/api/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}));

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        // backend returns { accessToken, refreshToken }
        final at = body['accessToken'];
        final rt = body['refreshToken'];
        if (at != null) {
          await _storage.write(key: 'access_token', value: at);
          if (rt != null) await _storage.write(key: 'refresh_token', value: rt);
          notifyListeners();
          return {'ok': true};
        }
      }

      return {'ok': false, 'message': res.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    } finally {
      await _setLoading(false);
    }
  }

  Future<void> logout() async {
    final rt = await refreshToken;
    try {
      if (rt != null) {
        await http.post(Uri.parse('$baseUrl/api/auth/logout'),
            headers: {'Content-Type': 'application/json'}, body: jsonEncode({'refreshToken': rt}));
      }
    } catch (_) {}
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    notifyListeners();
  }

  Future<bool> refreshAccessToken() async {
    final rt = await refreshToken;
    if (rt == null) return false;
    try {
      final res = await http.post(Uri.parse('$baseUrl/api/auth/refresh'),
          headers: {'Content-Type': 'application/json'}, body: jsonEncode({'refreshToken': rt}));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final newAccess = body['accessToken'];
        if (newAccess != null) {
          await _storage.write(key: 'access_token', value: newAccess);
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
