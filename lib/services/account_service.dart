import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/account.dart';

class AccountService {
  static final AccountService instance = AccountService._internal();
  AccountService._internal();

  static const String _accountsKey = 'accounts';
  static const String _currentAccountKey = 'current_account_id';

  Future<List<Account>> getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_accountsKey);
    if (jsonStr == null) return [];
    final List list = json.decode(jsonStr) as List;
    return list
        .map((e) => Account.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveAccounts(List<Account> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = json.encode(accounts.map((a) => a.toJson()).toList());
    await prefs.setString(_accountsKey, jsonStr);
  }

  Future<Account?> getCurrentAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString(_currentAccountKey);
    final accounts = await getAccounts();
    if (currentId == null) {
      if (accounts.isNotEmpty) {
        await setCurrentAccount(accounts.first.id);
        return accounts.first;
      }
      return null;
    }

    if (accounts.isEmpty) return null;
    return accounts.firstWhere((a) => a.id == currentId,
        orElse: () => accounts.first);
  }

  Future<void> setCurrentAccount(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentAccountKey, id);
  }

  Future<void> addAccount(Account account) async {
    final accounts = await getAccounts();
    accounts.add(account);
    await _saveAccounts(accounts);
    await setCurrentAccount(account.id);
  }

  Future<void> updateAccount(Account updated) async {
    final accounts = await getAccounts();
    final idx = accounts.indexWhere((a) => a.id == updated.id);
    if (idx != -1) {
      accounts[idx] = updated;
      await _saveAccounts(accounts);
    }
  }

  Future<void> removeAccount(String id) async {
    final accounts = await getAccounts();
    accounts.removeWhere((a) => a.id == id);
    await _saveAccounts(accounts);
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString(_currentAccountKey);
    if (currentId == id) {
      if (accounts.isNotEmpty) {
        await setCurrentAccount(accounts.first.id);
      } else {
        await prefs.remove(_currentAccountKey);
      }
    }
  }

  // Helper: ensure at least one default account exists for backwards compatibility
  Future<void> ensureDefaultAccount() async {
    final accounts = await getAccounts();
    if (accounts.isEmpty) {
      final defaultAccount = Account(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'John Doe',
        email: 'john.doe@example.com',
      );
      await addAccount(defaultAccount);
    }
  }
}
