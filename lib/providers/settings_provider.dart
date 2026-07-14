import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Quản lý cài đặt: dark mode, ngân sách tháng, tài khoản đồng bộ.
/// Lưu bằng SharedPreferences.
class SettingsProvider with ChangeNotifier {
  bool _darkMode = false;
  double _monthlyBudget = 0;
  String? _account;
  bool _hideBalance = false;

  bool get darkMode => _darkMode;
  double get monthlyBudget => _monthlyBudget;
  String? get account => _account;
  bool get isLoggedIn => _account != null && _account!.isNotEmpty;
  bool get hideBalance => _hideBalance;

  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _darkMode = p.getBool('darkMode') ?? false;
    _monthlyBudget = p.getDouble('monthlyBudget') ?? 0;
    _account = p.getString('account');
    _hideBalance = p.getBool('hideBalance') ?? false;
    notifyListeners();
  }

  Future<void> toggleHideBalance() async {
    _hideBalance = !_hideBalance;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('hideBalance', _hideBalance);
  }

  Future<void> toggleDark(bool v) async {
    _darkMode = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('darkMode', v);
  }

  Future<void> setBudget(double v) async {
    _monthlyBudget = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setDouble('monthlyBudget', v);
  }

  Future<void> setAccount(String? name) async {
    _account = name;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    if (name == null || name.isEmpty) {
      await p.remove('account');
    } else {
      await p.setString('account', name);
    }
  }
}
