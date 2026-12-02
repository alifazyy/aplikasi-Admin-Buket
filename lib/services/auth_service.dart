import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'https://api.zerose.biz.id/api';
  static const String _googleServerClientId =
      '30869222598-fqocor3gl4tpdlcss7qcesetg4j1sr5g.apps.googleusercontent.com';

  static String? token;
  static Map<String, dynamic>? user;
  static Future<void>? _googleInitFuture;

  static Future<void> _ensureGoogleInitialized() {
    return _googleInitFuture ??= GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
  }

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'username': username, 'password': password}),
      );

      print('STATUS CODE: ${response.statusCode}');
      print('RESPONSE BODY: ${response.body}');

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        token = result['data']['token'];
        user = Map<String, dynamic>.from(result['data']);

        return {
          'success': true,
          'message': result['message'] ?? 'Login berhasil.',
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Username atau password salah.',
      };
    } catch (e) {
      print('ERROR LOGIN: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> loginWithGoogle() async {
    try {
      await _ensureGoogleInitialized();

      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return {
          'success': false,
          'message': 'Perangkat ini tidak mendukung login Google.',
        };
      }

      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      final String? idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        return {
          'success': false,
          'message': 'Gagal mendapatkan ID token dari akun Google.',
        };
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/login/google'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'id_token': idToken}),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST $baseUrl/login/google -> ${response.statusCode}');

      final result = jsonDecode(response.body);
      if (response.statusCode == 200 &&
          result is Map<String, dynamic> &&
          result['success'] == true &&
          result['data'] is Map<String, dynamic>) {
        token = result['data']['token']?.toString();
        user = Map<String, dynamic>.from(result['data']);

        return {
          'success': true,
          'message': result['message']?.toString() ?? 'Login berhasil.',
        };
      }

      await _safeGoogleSignOut();
      return {
        'success': false,
        'message':
            (result is Map<String, dynamic>
                ? result['message']?.toString()
                : null) ??
            'Login dengan Google gagal.',
      };
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return {'success': false, 'message': 'Login Google dibatalkan.'};
      }
      debugPrint('GOOGLE SIGN IN EXCEPTION: ${e.code}');
      return {
        'success': false,
        'message': e.description ?? 'Gagal login dengan Google.',
      };
    } catch (e) {
      debugPrint('ERROR GOOGLE LOGIN: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server saat login Google.',
      };
    }
  }

  static Future<Map<String, dynamic>> forgotPassword({
    required String username,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/forgot-password'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'username': username,
              'password': password,
              'password_confirmation': passwordConfirmation,
            }),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST $baseUrl/forgot-password -> ${response.statusCode}');

      debugPrint('FORGOT PASSWORD STATUS: ${response.statusCode}');
      debugPrint('FORGOT PASSWORD RESPONSE: ${response.body}');

      dynamic result;

      try {
        result = jsonDecode(response.body);
      } catch (_) {
        return {
          'success': false,
          'message':
              'Server mengembalikan response tidak valid '
              '(HTTP ${response.statusCode}).',
        };
      }

      if (response.statusCode == 200 &&
          result is Map<String, dynamic> &&
          result['success'] == true) {
        return {
          'success': true,
          'message':
              result['message']?.toString() ??
              'Password berhasil diperbarui. Silakan login kembali.',
        };
      }

      return {
        'success': false,
        'message':
            _extractErrorMessage(result) ??
            'Gagal memperbarui password (HTTP ${response.statusCode}).',
      };
    } catch (e) {
      debugPrint('ERROR FORGOT PASSWORD: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
      };
    }
  }

  static String? _extractErrorMessage(dynamic result) {
    if (result is! Map) return null;

    final message = result['message']?.toString();
    if (message != null && message.trim().isNotEmpty) {
      return message;
    }

    final errors = result['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value != null) {
          return value.toString();
        }
      }
    }

    for (final value in result.values) {
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
    }

    return null;
  }

  static Future<void> _safeGoogleSignOut() async {
    if (_googleInitFuture == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Abaikan error signOut Google agar proses logout tetap berjalan.
    }
  }

  static void logout() {
    token = null;
    user = null;
    _safeGoogleSignOut();
  }
}
