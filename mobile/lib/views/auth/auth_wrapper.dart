import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ternatespot/views/admin/admin_shell.dart';
import 'package:ternatespot/views/admin/home_page.dart';

import 'splash_page.dart';
import 'login_page.dart';
import '../user/beranda_page.dart';
import 'reset_password_page.dart';
import '../../services/profile_service.dart';

// ==========================================
// AUTH WRAPPER - USER
// ==========================================

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final SupabaseClient _supabase = Supabase.instance.client;

  StreamSubscription<AuthState>? _authSubscription;

  late Widget _destination;

  bool _isLoading = false;
  bool _isPasswordRecovery = false;
  bool _isGuest = false;

  String? _errorMessage;

  int _resolutionId = 0;

  @override
  void initState() {
    super.initState();

    // Halaman pertama ketika aplikasi dibuka.
    _destination = _buildSplashPage();

    // Mendengarkan perubahan autentikasi Supabase.
    _authSubscription = _supabase.auth.onAuthStateChange.listen(
      _handleAuthState,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Supabase Auth Error: $error');

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _errorMessage = 'Terjadi kesalahan autentikasi: $error';
        });
      },
    );

    // Memeriksa sesi jika pengguna sebelumnya sudah login.
    if (_supabase.auth.currentSession != null) {
      _isLoading = true;
      unawaited(_initializeAuth());
    }
  }

  // ========================================
  // SPLASH SCREEN
  // ========================================

  Widget _buildSplashPage() {
    return SplashPage(onStart: _openLogin);
  }

  // Tombol Mulai Jelajah menuju halaman Login.
  void _openLogin() {
    if (!mounted) return;

    setState(() {
      _isGuest = false;
      _resolutionId++;
      _destination = LoginPage(onGuest: _openGuest);
      _isLoading = false;
      _errorMessage = null;
    });
  }

  void _openGuest() {
    if (!mounted || _supabase.auth.currentSession != null) {
      return;
    }

    Navigator.of(context).popUntil((route) => route.isFirst);

    setState(() {
      _resolutionId++;
      _isGuest = true;
      _isLoading = false;
      _errorMessage = null;

      _destination = BerandaPage(
        key: const ValueKey('guest'),
        onLoginRequested: _openLogin,
      );
    });
  }
  // ========================================
  // INITIALIZE AUTH
  // ========================================

  Future<void> _initializeAuth() async {
    if (_supabase.auth.currentSession != null) {
      await _resolveDestination();
    }
  }

  // ========================================
  // AUTH STATE LISTENER
  // ========================================

  void _handleAuthState(AuthState state) {
    if (!mounted) return;

    if (state.event == AuthChangeEvent.initialSession) {
      return;
    }

    if (state.event == AuthChangeEvent.passwordRecovery) {
      _resolutionId++;

      Navigator.of(context).popUntil((route) => route.isFirst);

      setState(() {
        _isGuest = false;
        _isPasswordRecovery = true;
        _isLoading = false;
        _errorMessage = null;
      });

      return;
    }

    if (state.event == AuthChangeEvent.signedOut) {
      _resolutionId++;

      Navigator.of(context).popUntil((route) => route.isFirst);

      setState(() {
        _isGuest = false;
        _isPasswordRecovery = false;

        _destination = LoginPage(onGuest: _openGuest);

        _isLoading = false;
        _errorMessage = null;
      });

      return;
    }

    if (_isPasswordRecovery) return;

    if (state.session != null) {
      if (_isGuest || _destination is LoginPage || _destination is SplashPage) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }

      setState(() {
        _isGuest = false;
        _isLoading = true;
        _errorMessage = null;
      });

      unawaited(_resolveDestination());
    }
  }

  // ========================================
  // MEMERIKSA PROFIL DAN ROLE USER
  // ========================================

  Future<void> _resolveDestination() async {
    final requestId = ++_resolutionId;

    try {
      // Memastikan profil pengguna tersedia.
      final profile = await ProfileService().ensureUserProfile();

      if (!mounted || requestId != _resolutionId) return;

      if (profile == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Profil pengguna tidak ditemukan atau gagal dimuat.';
        });

        return;
      }

      // Memeriksa status akun pengguna.
      if (profile['status'] == false) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Akun Anda sedang tidak aktif. Silakan hubungi Admin.';
        });

        return;
      }

      // Mengambil role pengguna dari Supabase.
      final String role = (profile['role'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      // Aplikasi ini difokuskan untuk pengguna biasa.
      // ========================================
      // NAVIGASI BERDASARKAN ROLE
      // ========================================

      if (!mounted || requestId != _resolutionId) return;

      if (role == 'admin') {
        setState(() {
          _destination = const AdminShell();
          _isLoading = false;
          _errorMessage = null;
        });

        debugPrint('ROLE: ADMIN');
        debugPrint('Navigasi ke Beranda Admin berhasil.');
      } else if (role == 'user') {
        setState(() {
          _destination = const BerandaPage();
          _isLoading = false;
          _errorMessage = null;
        });

        debugPrint('ROLE: USER');
        debugPrint('Navigasi ke Beranda User berhasil.');
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Role akun tidak dikenali. Hubungi Admin.';
        });

        debugPrint('ROLE TIDAK DIKENALI: $role');
      }
      debugPrint('ROLE USER: $role');
      debugPrint('Navigasi ke Beranda User berhasil.');
    } catch (e) {
      debugPrint('Error memuat profil: $e');

      if (!mounted || requestId != _resolutionId) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat data pengguna: $e';
      });
    }
  }

  // ========================================
  // COBA MEMUAT ULANG PROFIL
  // ========================================

  Future<void> _retryLoad() async {
    if (_supabase.auth.currentSession == null) {
      _openLogin();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await _resolveDestination();
  }

  // ========================================
  // LOGOUT
  // ========================================

  Future<void> _logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      debugPrint('Error logout: $e');
    }
  }

  // ========================================
  // LOADING PAGE
  // ========================================

  Widget _buildLoadingPage() {
    return const Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF0066FF)),
            SizedBox(height: 20),
            Text(
              'Memuat TernateSpot...',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // ERROR PAGE
  // ========================================

  Widget _buildErrorPage() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 20),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage ?? 'Terjadi kesalahan.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: _retryLoad,
                child: const Text('Coba Lagi'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _logout,
                child: const Text('Kembali ke Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================
  // BUILD
  // ========================================

  @override
  Widget build(BuildContext context) {
    if (_isPasswordRecovery) {
      return const ResetPasswordPage();
    }

    if (_isLoading) {
      return _buildLoadingPage();
    }

    if (_errorMessage != null) {
      return _buildErrorPage();
    }

    return _destination;
  }

  // ========================================
  // DISPOSE
  // ========================================

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
