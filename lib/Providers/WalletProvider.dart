// ignore: file_names
import 'package:flutter/material.dart';
import '../Models/User.dart';
import '../Repositories/MockApiService.dart';

class WalletProvider with ChangeNotifier {
  final MockApiService api;
  Account? account;
  List<TransactionModel> transactions = [];
  bool loading = false;
  String? error;

  WalletProvider(this.api);

  Future<void> refresh(String token) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final acc = await api.getAccount(token);
      final txs = await api.getTransactions(token);
      account = acc;
      transactions = txs;
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<TransactionModel?> sendTransfer({
    required String token,
    required String toAccount,
    required double amount,
    String note = '',
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final tx = await api.transfer(
          token: token, toAccount: toAccount, amount: amount, note: note);
      // refresh local state quickly
      account = await api.getAccount(token);
      transactions = await api.getTransactions(token);
      loading = false;
      notifyListeners();
      return tx;
    } catch (e) {
      error = e.toString();
      loading = false;
      notifyListeners();
      return null;
    }
  }
}
