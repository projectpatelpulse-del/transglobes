import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/supervisor_account.dart';
import '../core/repositories/auth_repository.dart';

class SupervisorAuthProvider with ChangeNotifier {
  final AuthRepository _repo = AuthRepository();
  
  SupervisorAccount? _account;
  String? _token;
  bool _isLoading = false;
  String? _error;

  SupervisorAccount? get account => _account;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _account != null && _token != null;

  SupervisorAuthProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('supervisor_token');
    final accountJson = prefs.getString('supervisor_account');
    
    if (_token != null && accountJson != null) {
      _account = SupervisorAccount.fromMap(json.decode(accountJson));
      notifyListeners();
    }
  }

  Future<void> _saveSession(String token, SupervisorAccount account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('supervisor_token', token);
    await prefs.setString('supervisor_account', json.encode(account.toMap()));
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repo.login(email.trim(), password);
      if (data['success'] == true) {
        _token = data['token'];
        _account = SupervisorAccount.fromMap(data['data'] ?? data['supervisor']);
        await _saveSession(_token!, _account!);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['message'] ?? 'Login failed';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repo.register(name, email.trim(), password);
      if (data['success'] == true) {
        // Option 1: Auto login after register
        // Option 2: Just return true and navigate to login
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['message'] ?? 'Registration failed';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('supervisor_token');
    await prefs.remove('supervisor_account');
    _token = null;
    _account = null;
    notifyListeners();
  }
}
