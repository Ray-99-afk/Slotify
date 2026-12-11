import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import 'api_config.dart';

class AuthService extends ChangeNotifier {
  UserModel? _appUser;
  UserModel? get appUser => _appUser;

  /// Used by the router to check if someone is logged in.
  bool get isLoggedIn => _appUser != null;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Sign in with email and password via the Python API.
  Future<void> signInWithEmailPassword(String email, String password) async {
    _setLoading(true);
    try {
      final response = await ApiConfig.post('/api/auth/login', {
        'email': email,
        'password': password,
      });

      // Store the JWT token for future requests
      ApiConfig.setToken(response['access_token']);

      // Parse the user object from the response
      _appUser = UserModel.fromJson(response['user']);
    } catch (e) {
      debugPrint("Sign in error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Register a new account via the Python API.
  Future<void> signUpWithEmailPassword(
    String email,
    String password,
    String name,
    String role,
  ) async {
    _setLoading(true);
    try {
      final response = await ApiConfig.post('/api/auth/register', {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      });

      // Store the JWT token
      ApiConfig.setToken(response['access_token']);

      // Parse the user object
      _appUser = UserModel.fromJson(response['user']);
    } catch (e) {
      debugPrint("Sign up error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Update the current user's profile.
  Future<void> updateProfile({String? name, String? phone}) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (phone != null) body['phone'] = phone;

      final response = await ApiConfig.put('/api/auth/me', body);
      _appUser = UserModel.fromJson(response);
      notifyListeners();
    } catch (e) {
      debugPrint("Update profile error: $e");
      rethrow;
    }
  }

  /// Toggle a shop in the user's favorites list.
  Future<void> toggleFavoriteShop(String shopId) async {
    if (_appUser == null) return;

    final currentFavorites = List<String>.from(_appUser!.savedShopIds);
    if (currentFavorites.contains(shopId)) {
      currentFavorites.remove(shopId);
    } else {
      currentFavorites.add(shopId);
    }

    try {
      final response = await ApiConfig.put('/api/auth/me', {
        'saved_shop_ids': currentFavorites,
      });
      _appUser = UserModel.fromJson(response);
      notifyListeners();
    } catch (e) {
      debugPrint("Toggle favorite error: $e");
    }
  }

  /// Password reset — calls the API (note: you'll need to add this endpoint
  /// to the Python backend if you need it; for now it's a placeholder).
  Future<void> sendPasswordResetEmail(String email) async {
    // TODO: Add a /api/auth/reset-password endpoint to the Python backend
    debugPrint("Password reset requested for: $email");
  }

  /// Sign out — clear the token and user data.
  Future<void> signOut() async {
    ApiConfig.setToken(null);
    _appUser = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
