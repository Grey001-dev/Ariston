import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthService {
  final String baseUrl = dotenv.env['BASE_URL']!;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static Future<void>? _googleInitFuture;

  Future<void> initGoogleSignIn() {
    return _googleInitFuture ??= _initGoogle().catchError((e) {
      _googleInitFuture = null;
      throw e;
    });
  }

  Future<void> _initGoogle() async {
    final clientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'];

    if (clientId == null || clientId.trim().isEmpty) {
      throw Exception(
        'GOOGLE_WEB_CLIENT_ID is missing. Check your .env file and that it is listed under assets in pubspec.yaml.',
      );
    }

    await _googleSignIn.initialize(
      serverClientId: clientId.trim(),
    );
  }

  Map<String, dynamic> _decode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/routes/register'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final data = _decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'token': data['token'],
          'username': data['name'],
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/routes/login'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = _decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'token': data['token'],
          'username': data['name'],
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      await initGoogleSignIn();
    } catch (e) {
      return {'success': false, 'message': 'Google sign in setup error: $e'};
    }

    late final GoogleSignInAccount googleUser;

    try {
      googleUser = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
        debugPrint('GOOGLE ERROR code=${e.code} description=${e.description} details=${e.details}');
        return {
          'success': false,
          'message': 'Google error: ${e.code} | ${e.description}',
        };
      } catch (e){
        return {'success': false, 'message': 'Google sign in error: $e'};
    }
    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      return {'success': false, 'message': 'Could not get Google ID token'};
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/routes/google'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({'idToken': idToken}),
      );

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');

      final data = _decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'token': data['token'],
          'username': data['name'],
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Google login failed (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<void> signOutGoogle() async {
    try {
      await initGoogleSignIn();
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Google sign out error: $e');
    }
  }
}