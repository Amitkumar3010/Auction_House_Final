import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    final res = await ApiService.login(email, password);
    _setLoading(false);
    if (res.success) {
      if (res.data['user'] != null) {
        _user = UserModel.fromJson(res.data['user']);
        _isAuthenticated = true;
        notifyListeners();
      }
      return true;
    }
    _error = res.message;
    notifyListeners();
    return false;
  }

  Future<bool> register(Map<String, dynamic> data, File? profileImage) async {
    _setLoading(true);
    _error = null;
    final res = await ApiService.register(data, profileImage);
    _setLoading(false);
    if (res.success) {
      if (res.data['user'] != null) {
        _user = UserModel.fromJson(res.data['user']);
        _isAuthenticated = true;
        notifyListeners();
      }
      return true;
    }
    _error = res.message;
    notifyListeners();
    return false;
  }

  Future<void> fetchProfile() async {
    _setLoading(true);
    final res = await ApiService.getProfile();
    _setLoading(false);
    if (res.success && res.data['user'] != null) {
      _user = UserModel.fromJson(res.data['user']);
      _isAuthenticated = true;
      notifyListeners();
    } else {
      _isAuthenticated = false;
      _user = null;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await ApiService.logout();
    _user = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
