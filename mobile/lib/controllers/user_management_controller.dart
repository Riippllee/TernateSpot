import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/user_management_service.dart';
import '../services/log_admin_service.dart';

class UserManagementController {
  final UserManagementService _service = UserManagementService();

  final LogAdminService _logAdminService = LogAdminService();

  // ==========================================
  // PENCATATAN AKTIVITAS ADMIN
  // ==========================================

  Future<void> _catatAktivitas(String aktivitas) async {
    try {
      await _logAdminService.tambahLogAdmin(aktivitas);
    } catch (e) {
      // Kegagalan log tidak membatalkan
      // proses utama yang sudah berhasil.
      debugPrint('Gagal mencatat aktivitas admin: $e');
    }
  }

  // ==========================================
  // MENGAMBIL SEMUA PENGGUNA
  // ==========================================

  Future<List<UserModel>> getAllUsers() async {
    return await _service.getAllUsers();
  }

  // ==========================================
  // MENGAMBIL PENGGUNA BERDASARKAN ID
  // ==========================================

  Future<UserModel?> getUserById(String idUser) async {
    return await _service.getUserById(idUser);
  }

  // ==========================================
  // MENGUBAH STATUS PENGGUNA
  // ==========================================

  Future<void> updateUserStatus(String idUser, bool status) async {
    debugPrint('CONTROLLER UPDATE DIPANGGIL');

    await _service.updateUserStatus(idUser, status);

    if (status) {
      await _catatAktivitas(
        'Pengguna: Admin mengaktifkan akun pengguna '
        '(ID: $idUser).',
      );
    } else {
      await _catatAktivitas(
        'Pengguna: Admin menonaktifkan akun pengguna '
        '(ID: $idUser).',
      );
    }

    debugPrint('CONTROLLER SELESAI');
  }

  // ==========================================
  // MENGHAPUS PROFIL PENGGUNA
  // ==========================================

  Future<void> deleteUserProfile(String idUser) async {
    await _service.deleteUserProfile(idUser);

    await _catatAktivitas(
      'Pengguna: Admin menghapus akun pengguna '
      '(ID: $idUser).',
    );
  }

  // ==========================================
  // MENAMBAHKAN PENGGUNA
  // ==========================================

  Future<void> createUser({
    required String nama,
    required String email,
    required String password,
  }) async {
    final namaBersih = nama.trim();
    final emailBersih = email.trim().toLowerCase();

    if (namaBersih.isEmpty) {
      throw Exception('Nama pengguna wajib diisi.');
    }

    if (emailBersih.isEmpty) {
      throw Exception('Email pengguna wajib diisi.');
    }

    if (password.length < 8) {
      throw Exception('Password minimal 8 karakter.');
    }

    await _service.createUser(
      nama: namaBersih,
      email: emailBersih,
      password: password,
    );

    // Password tidak boleh dimasukkan ke log.
    await _catatAktivitas(
      'Pengguna: Admin menambahkan akun pengguna '
      '($namaBersih - $emailBersih).',
    );
  }
}
