import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool isDemoLoggedIn = false;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  static final Map<String, Map<String, String>> _demoUsers = {}; // email -> {password, name}

  String? currentDemoEmail;
  String? currentDemoName;

  User? get currentUser {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance.currentUser;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      if (Firebase.apps.isEmpty) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (!_demoUsers.containsKey(email)) {
          _setError('No user found for that email. Please create an account first.');
          _setLoading(false);
          return false;
        }
        if (_demoUsers[email]?['password'] != password) {
          _setError('Wrong credentials provided.');
          _setLoading(false);
          return false;
        }
        currentDemoEmail = email;
        currentDemoName = _demoUsers[email]?['name'];
        isDemoLoggedIn = true;
        _setLoading(false);
        return true;
      }
      await _authService.signInWithEmail(email, password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        _setError('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        _setError('Wrong credentials provided.');
      } else {
        _setError(e.message ?? 'Authentication failed.');
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred.');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      if (Firebase.apps.isEmpty) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_demoUsers.containsKey(email)) {
          _setError('An account already exists for that email.');
          _setLoading(false);
          return false;
        }
        _demoUsers[email] = {'password': password, 'name': name};
        currentDemoEmail = email;
        currentDemoName = name;
        isDemoLoggedIn = true;
        _setLoading(false);
        return true;
      }
      await _authService.registerWithEmail(name, email, password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        _setError('An account already exists for that email.');
      } else if (e.code == 'weak-password') {
        _setError('The password provided is too weak.');
      } else {
        _setError(e.message ?? 'Registration failed.');
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred.');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    if (Firebase.apps.isEmpty) {
      isDemoLoggedIn = false;
      currentDemoEmail = null;
      currentDemoName = null;
      notifyListeners();
      return;
    }
    await _authService.signOut();
    notifyListeners();
  }
}
