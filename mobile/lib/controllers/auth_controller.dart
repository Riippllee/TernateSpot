import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
// ==========================================
// USER CONTROLLER
// ==========================================

class UserController {
  final UserService _service = UserService();

  Future<UserModel?> getProfile(String userId) async {
    return await _service.getUserProfile(userId);
  }
}

// ==========================================
// AUTH CONTROLLER
// ==========================================

class AuthController {
  final AuthService _authService = AuthService();

  // LOGIN EMAIL DAN PASSWORD
  Future<AuthResponse> login(String email, String password) async {
    final emailBersih = email.trim().toLowerCase();

    if (emailBersih.isEmpty) {
      throw Exception('Email tidak boleh kosong');
    }

    if (password.isEmpty) {
      throw Exception('Password tidak boleh kosong');
    }

    return await _authService.login(emailBersih, password);
  }

  // LOGIN GOOGLE
  Future<void> loginWithGoogle() async {
    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      debugPrint('Error Google Login: $e');
      rethrow;
    }
  }

  // REGISTER USER
  Future<AuthResponse> register(
    String nama,
    String email,
    String password,
  ) async {
    final namaBersih = nama.trim();
    final emailBersih = email.trim().toLowerCase();

    if (namaBersih.isEmpty) {
      throw Exception('Nama tidak boleh kosong');
    }

    if (emailBersih.isEmpty) {
      throw Exception('Email tidak boleh kosong');
    }

    if (password.isEmpty) {
      throw Exception('Password tidak boleh kosong');
    }

    return await _authService.signUp(namaBersih, emailBersih, password);
  }

  // LUPA PASSWORD
  Future<void> forgotPassword(String email) async {
    final emailBersih = email.trim().toLowerCase();

    if (emailBersih.isEmpty) {
      throw Exception('Email tidak boleh kosong');
    }

    await _authService.forgotPassword(emailBersih);
  }

  // RESET PASSWORD
  Future<bool> resetPassword(String email) async {
    final emailBersih = email.trim().toLowerCase();

    if (emailBersih.isEmpty) {
      return false;
    }

    try {
      await _authService.resetPassword(emailBersih);
      return true;
    } catch (e) {
      debugPrint('Error reset password: $e');
      return false;
    }
  }
}
