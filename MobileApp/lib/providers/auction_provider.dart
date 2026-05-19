import 'dart:io';
import 'package:flutter/material.dart';
import '../models/auction_model.dart';
import '../services/api_service.dart';

class AuctionProvider extends ChangeNotifier {
  List<AuctionModel> _auctions = [];
  List<AuctionModel> _myAuctions = [];
  AuctionModel? _selectedAuction;
  bool _isLoading = false;
  String? _error;
  List<dynamic> _leaderboard = [];
  List<dynamic> _paymentProofs = [];
  List<dynamic> _allUsers = [];
  List<dynamic> _monthlyRevenue = [];

  List<AuctionModel> get auctions => _auctions;
  List<AuctionModel> get myAuctions => _myAuctions;
  AuctionModel? get selectedAuction => _selectedAuction;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<dynamic> get leaderboard => _leaderboard;
  List<dynamic> get paymentProofs => _paymentProofs;
  List<dynamic> get allUsers => _allUsers;
  List<dynamic> get monthlyRevenue => _monthlyRevenue;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  Future<void> fetchAllAuctions() async {
    _setLoading(true);
    final res = await ApiService.getAllAuctions();
    _setLoading(false);
    if (res.success) {
      final list = res.data['items'] as List? ?? res.data['auctions'] as List? ?? [];
      _auctions = list.map((e) => AuctionModel.fromJson(e)).toList();
      notifyListeners();
    } else {
      _error = res.message;
      notifyListeners();
    }
  }

  Future<void> fetchAuctionDetail(String id) async {
    _setLoading(true);
    final res = await ApiService.getAuctionDetail(id);
    _setLoading(false);
    if (res.success) {
      final auctionData = res.data['auctionItem'] ?? res.data['auction'] ?? res.data;
      _selectedAuction = AuctionModel.fromJson(auctionData);
      notifyListeners();
    } else {
      _error = res.message;
      notifyListeners();
    }
  }

  Future<void> fetchMyAuctions() async {
    _setLoading(true);
    final res = await ApiService.getMyAuctions();
    _setLoading(false);
    if (res.success) {
      final list = res.data['myAuctions'] as List? ?? res.data['items'] as List? ?? [];
      _myAuctions = list.map((e) => AuctionModel.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<bool> createAuction(Map<String, dynamic> data, File? image) async {
    _setLoading(true);
    final res = await ApiService.createAuction(data, image);
    _setLoading(false);
    if (res.success) {
      await fetchAllAuctions();
      return true;
    }
    _error = res.message;
    notifyListeners();
    return false;
  }

  Future<bool> deleteAuction(String id) async {
    _setLoading(true);
    final res = await ApiService.deleteAuction(id);
    _setLoading(false);
    if (res.success) {
      _myAuctions.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    }
    _error = res.message;
    notifyListeners();
    return false;
  }

  Future<bool> placeBid(String auctionId, double amount) async {
    _setLoading(true);
    final res = await ApiService.placeBid(auctionId, amount);
    _setLoading(false);
    if (res.success) {
      await fetchAuctionDetail(auctionId);
      return true;
    }
    _error = res.message;
    notifyListeners();
    return false;
  }

  Future<bool> submitCommissionProof(File file, double amount) async {
    _setLoading(true);
    final res = await ApiService.submitCommissionProof(file, amount);
    _setLoading(false);
    if (res.success) return true;
    _error = res.message;
    notifyListeners();
    return false;
  }

  Future<void> fetchLeaderboard() async {
    final res = await ApiService.getLeaderboard();
    if (res.success) {
      _leaderboard = res.data['leaderboard'] as List? ?? [];
      notifyListeners();
    }
  }

  Future<void> fetchPaymentProofs() async {
    final res = await ApiService.getAllPaymentProofs();
    if (res.success) {
      _paymentProofs = res.data['paymentProofs'] as List? ?? [];
      notifyListeners();
    }
  }

  Future<void> fetchAllUsers() async {
    final res = await ApiService.getAllUsers();
    if (res.success) {
      _allUsers = res.data['users'] as List? ?? [];
      notifyListeners();
    }
  }

  Future<void> fetchMonthlyRevenue() async {
    final res = await ApiService.getMonthlyRevenue();
    if (res.success) {
      _monthlyRevenue = res.data['totalMonthlyRevenue'] as List? ?? [];
      notifyListeners();
    }
  }

  Future<bool> updatePaymentProofStatus(String id, String status, String comment) async {
    final res = await ApiService.updatePaymentProofStatus(id, status, comment);
    if (res.success) {
      await fetchPaymentProofs();
      return true;
    }
    return false;
  }

  Future<bool> deletePaymentProof(String id) async {
    final res = await ApiService.deletePaymentProof(id);
    if (res.success) {
      _paymentProofs.removeWhere((p) => p['_id'] == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> superAdminDeleteAuction(String id) async {
    final res = await ApiService.superAdminDeleteAuction(id);
    if (res.success) {
      _auctions.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
