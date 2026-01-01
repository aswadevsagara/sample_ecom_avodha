import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:avodha_ecom_app/models/user_model.dart';
import 'package:avodha_ecom_app/services/database_service.dart';

class AuthController extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<bool> checkIfLoggedIn() async {
    try {
      final users = DatabaseService.userBox.values.toList();
      if (users.isNotEmpty) {
        _currentUser = users.first;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error checking login: $e');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final users = DatabaseService.userBox.values.toList();
      
      // Find user by email
      User? foundUser;
      for (var user in users) {
        if (user.email == email && user.password == password) {
          foundUser = user;
          break;
        }
      }

      if (foundUser != null) {
        _currentUser = foundUser;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('Login error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signup(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if user already exists
      final users = DatabaseService.userBox.values.toList();
      for (var user in users) {
        if (user.email == email) {
          _isLoading = false;
          notifyListeners();
          return false; // User already exists
        }
      }

      // Create new user
      final newUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        password: password,
        joinedDate: DateTime.now(),
      );

      await DatabaseService.userBox.add(newUser);
      _currentUser = newUser;
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('Signup error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(String name, String phone, String address) async {
    if (_currentUser != null) {
      _currentUser!.name = name;
      _currentUser!.phone = phone;
      _currentUser!.address = address;
      
      // Find the user in the box and update it
      final users = DatabaseService.userBox.values.toList();
      for (int i = 0; i < users.length; i++) {
        if (users[i].email == _currentUser!.email) {
          await DatabaseService.userBox.putAt(i, _currentUser!);
          break;
        }
      }
      
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }

  bool isLoggedIn() {
    return _currentUser != null;
  }
}