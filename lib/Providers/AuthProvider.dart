// --------------------------- Providers -------------------------------
import 'package:flutter/material.dart';

import '../Models/User.dart';
import '../Repositories/MockApiService.dart';

class AuthProvider with ChangeNotifier {
  final MockApiService api;
  User? user;
  bool loading = false;
  String? error;

  AuthProvider(this.api);

  Future<void> login(String username, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await api.login(username, password);
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  void logout() {
    user = null;
    notifyListeners();
  }
}
