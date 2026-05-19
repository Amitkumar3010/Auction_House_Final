 import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ─── LOCAL DEVELOPMENT ───────────────────────────────────────────
  // Android Emulator  →  http://10.0.2.2:5000/api/v1
  // iOS Simulator     →  http://localhost:5000/api/v1
  // Physical device   →  http://YOUR_LOCAL_IP:5000/api/v1
  static const String baseUrl = 'http://10.0.2.2:5000/api/v1'; // Android emulator

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<Map<String, String>> _headers({bool multipart = false}) async {
    final token = await _getToken();
    final headers = <String, String>{};
    if (!multipart) {
      headers['Content-Type'] = 'application/json';
    }
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
      headers['Cookie'] = 'token=$token';
    }
    return headers;
  }

  // ─────────────── AUTH / USER ───────────────

  static Future<ApiResponse> register(Map<String, dynamic> data, File? profileImage) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/user/register'));
    if (token != null) request.headers['Cookie'] = 'token=$token';

    data.forEach((key, value) {
      if (value != null) request.fields[key] = value.toString();
    });

    if (profileImage != null) {
      request.files.add(await http.MultipartFile.fromPath('profileImage', profileImage.path));
    }

    try {
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        if (body['token'] != null) await _saveToken(body['token']);
        return ApiResponse(success: true, data: body);
      }
      return ApiResponse(success: false, message: body['message'] ?? 'Registration failed');
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (body['token'] != null) await _saveToken(body['token']);
        return ApiResponse(success: true, data: body);
      }
      return ApiResponse(success: false, message: body['message'] ?? 'Login failed');
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> logout() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/user/logout'), headers: headers);
      await clearToken();
      return ApiResponse(success: response.statusCode == 200);
    } catch (e) {
      await clearToken();
      return ApiResponse(success: true);
    }
  }

  static Future<ApiResponse> getProfile() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/user/me'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> getLeaderboard() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/user/leaderboard'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  // ─────────────── AUCTIONS ───────────────

  static Future<ApiResponse> getAllAuctions() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auctionitem/allitems'));
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> getAuctionDetail(String id) async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/auctionitem/auction/$id'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> getMyAuctions() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/auctionitem/myitems'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> createAuction(Map<String, dynamic> data, File? image) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/auctionitem/create'));
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Cookie'] = 'token=$token';
    }
    data.forEach((key, value) {
      if (value != null) request.fields[key] = value.toString();
    });
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }
    try {
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return ApiResponse(success: true, data: body);
      }
      return ApiResponse(success: false, message: body['message'] ?? 'Failed to create auction');
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> deleteAuction(String id) async {
    try {
      final headers = await _headers();
      final response = await http.delete(Uri.parse('$baseUrl/auctionitem/delete/$id'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> republishAuction(String id, String startTime, String endTime) async {
    try {
      final headers = await _headers();
      final response = await http.put(
        Uri.parse('$baseUrl/auctionitem/item/republish/$id'),
        headers: headers,
        body: jsonEncode({'startTime': startTime, 'endTime': endTime}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  // ─────────────── BIDS ───────────────

  static Future<ApiResponse> placeBid(String auctionId, double amount) async {
    try {
      final headers = await _headers();
      final response = await http.post(
        Uri.parse('$baseUrl/bid/place/$auctionId'),
        headers: headers,
        body: jsonEncode({'amount': amount}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return ApiResponse(success: true, data: body);
      }
      return ApiResponse(success: false, message: body['message'] ?? 'Bid failed');
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  // ─────────────── COMMISSION ───────────────

  static Future<ApiResponse> submitCommissionProof(File proofFile, double amount) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/commission/proof'));
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Cookie'] = 'token=$token';
    }
    request.fields['amount'] = amount.toString();
    request.files.add(await http.MultipartFile.fromPath('proof', proofFile.path));
    try {
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse(success: true, data: body);
      }
      return ApiResponse(success: false, message: body['message'] ?? 'Submission failed');
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  // ─────────────── SUPER ADMIN ───────────────

  static Future<ApiResponse> getAllUsers() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/superadmin/users/getall'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> getAllPaymentProofs() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/superadmin/paymentproofs/getall'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> getMonthlyRevenue() async {
    try {
      final headers = await _headers();
      final response = await http.get(Uri.parse('$baseUrl/superadmin/monthlyincome'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> updatePaymentProofStatus(String id, String status, String adminComment) async {
    try {
      final headers = await _headers();
      final response = await http.put(
        Uri.parse('$baseUrl/superadmin/paymentproofs/status/update/$id'),
        headers: headers,
        body: jsonEncode({'status': status, 'adminComment': adminComment}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> deletePaymentProof(String id) async {
    try {
      final headers = await _headers();
      final response = await http.delete(Uri.parse('$baseUrl/superadmin/paymentproofs/delete/$id'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }

  static Future<ApiResponse> superAdminDeleteAuction(String id) async {
    try {
      final headers = await _headers();
      final response = await http.delete(Uri.parse('$baseUrl/superadmin/auctionitem/delete/$id'), headers: headers);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) return ApiResponse(success: true, data: body);
      return ApiResponse(success: false, message: body['message']);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString());
    }
  }
}

class ApiResponse {
  final bool success;
  final dynamic data;
  final String? message;

  ApiResponse({required this.success, this.data, this.message});
}
