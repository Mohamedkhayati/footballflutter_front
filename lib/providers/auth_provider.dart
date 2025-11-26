import 'package:flutter/material.dart';
import 'package:football_management_app/services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool isAuthenticated = false;

  Future<void> login(String username, String password) async {
    await ApiService().login(username, password);
    isAuthenticated = true;
    notifyListeners();
  }

  Future<void> register(String username, String password, String email) async {
    await ApiService().register(username, password, email);
  }

  Future<void> logout() async {
    await ApiService().removeToken();
    isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> checkAuthStatus() async {
    String? token = await ApiService().getToken();
    isAuthenticated = token != null;
    return isAuthenticated;
  }
}