import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_constants.dart';

class ApiService {
  static const String _tokenKey = 'jwt_token';

  // ── Token management ──────────────────────────────

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── Headers ───────────────────────────────────────

  static Future<Map<String, String>> _headers({bool multipart = false}) async {
    final token = await getToken();
    return {
      if (!multipart) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── GET ───────────────────────────────────────────

  static Future<Map<String, dynamic>> get(String url) async {
    final headers = await _headers();
    final response = await http.get(Uri.parse(url), headers: headers);
    return _handleResponse(response);
  }

  // ── POST ──────────────────────────────────────────

  static Future<Map<String, dynamic>> post(
      String url, Map<String, dynamic> body) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // ── PUT ───────────────────────────────────────────

  static Future<Map<String, dynamic>> put(
      String url, Map<String, dynamic> body) async {
    final headers = await _headers();
    final response = await http.put(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // ── DELETE ────────────────────────────────────────

  static Future<Map<String, dynamic>> delete(String url) async {
    final headers = await _headers();
    final response = await http.delete(Uri.parse(url), headers: headers);
    return _handleResponse(response);
  }

  // ── POST multipart (image upload) ─────────────────

  static Future<Map<String, dynamic>> postMultipart(
    String url, {
    Map<String, String>? fields,
    File? imageFile,
    String imageFieldName = 'image',
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('POST', Uri.parse(url));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) request.fields.addAll(fields);
    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        imageFieldName,
        imageFile.path,
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  // ── PUT multipart ─────────────────────────────────

  static Future<Map<String, dynamic>> putMultipart(
    String url, {
    Map<String, String>? fields,
    File? imageFile,
    String imageFieldName = 'image',
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('PUT', Uri.parse(url));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) request.fields.addAll(fields);
    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        imageFieldName,
        imageFile.path,
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  // ── Response handler ──────────────────────────────

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw ApiException(
      message: body['message'] ?? 'An error occurred',
      statusCode: response.statusCode,
    );
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}