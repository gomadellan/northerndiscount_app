import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/deal.dart';
import '../models/coupon.dart';

class ApiService {
  static const _tokenKey = 'auth_token';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json', 'Accept': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Auth
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await saveToken(data['token']);
      return data;
    }
    throw Exception(data['message'] ?? 'Erreur de connexion');
  }

  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/register'),
      headers: await _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password, 'password_confirmation': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) {
      await saveToken(data['token']);
      return data;
    }
    throw Exception(data['message'] ?? 'Erreur d\'inscription');
  }

  static Future<void> logout() async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/logout'),
      headers: await _headers(auth: true),
    );
    if (res.statusCode == 200) await clearToken();
  }

  static Future<Map<String, dynamic>?> getMe() async {
    final token = await getToken();
    if (token == null) return null;
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/me'),
      headers: await _headers(auth: true),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }

  // Deals
  static Future<List<Deal>> getDeals({String? search, String? category, String? city, int page = 1}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/deals').replace(queryParameters: {
      if (search != null) 'search': search,
      if (category != null) 'category': category,
      if (city != null) 'city': city,
      'page': page.toString(),
    });
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['data'] as List).map((e) => Deal.fromJson(e)).toList();
    }
    throw Exception('Impossible de charger les offres');
  }

  static Future<List<Deal>> getFeaturedDeals() async {
    final res = await http.get(Uri.parse('${AppConfig.baseUrl}/deals/featured'), headers: await _headers());
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((e) => Deal.fromJson(e)).toList();
    }
    return [];
  }

  static Future<List<Deal>> getHotDeals() async {
    final res = await http.get(Uri.parse('${AppConfig.baseUrl}/deals/hot'), headers: await _headers());
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((e) => Deal.fromJson(e)).toList();
    }
    return [];
  }

  static Future<Deal> getDeal(String slug) async {
    final res = await http.get(Uri.parse('${AppConfig.baseUrl}/deals/$slug'), headers: await _headers());
    if (res.statusCode == 200) return Deal.fromJson(jsonDecode(res.body));
    throw Exception('Offre introuvable');
  }

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final res = await http.get(Uri.parse('${AppConfig.baseUrl}/categories'), headers: await _headers());
    if (res.statusCode == 200) return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    return [];
  }

  // User
  static Future<List<Coupon>> getMyCoupons() async {
    final res = await http.get(Uri.parse('${AppConfig.baseUrl}/my-coupons'), headers: await _headers(auth: true));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((e) => Coupon.fromJson(e)).toList();
    }
    throw Exception('Impossible de charger les coupons');
  }

  // Checkout
  static Future<String> createPaymentIntent(String dealSlug, int quantity) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/checkout/$dealSlug/intent'),
      headers: await _headers(auth: true),
      body: jsonEncode({'quantity': quantity}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data['clientSecret'];
    throw Exception(data['error'] ?? 'Erreur de paiement');
  }

  static Future<void> updateFcmToken(String fcmToken) async {
    try {
      final token = await getToken();
      if (token == null) return;
      await http.post(
        Uri.parse('${AppConfig.baseUrl}/fcm-token'),
        headers: await _headers(auth: true),
        body: jsonEncode({'token': fcmToken}),
      );
    } catch (_) {}
  }
}
