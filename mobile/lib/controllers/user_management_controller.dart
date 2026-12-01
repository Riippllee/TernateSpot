import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/user_management_service.dart';
import '../services/log_admin_service.dart';

class UserManagementController {
  final UserManagementService _service = UserManagementService();
  final LogAdminService _logAdminService = LogAdminService();

  // ============================================
  // PENCATATAN AKTIVITAS ADMIN
  // ============================================

  Future<void> _catatAktivitas(String aktivitas) async {
    try {
      await _logAdminService.tambahLogAdmin(aktivitas);
    } catch (e) {
      // Kegagalan log tidak membatalkan proses utama.
      debugPrint('Gagal mencatat aktivitas admin: $e');
    }
  }

  // ============================================
  // MENGAMBIL SELURUH PENGGUNA
  // ============================================

  Future<List<UserModel>> getAllUsers() async {
    return await _service.getAllUsers();
  }

  // ============================================
  // MENGAMBIL PENGGUNA BERDASARKAN ID
  // ============================================

  Future<UserModel?> getUserById(String idUser) async {
    return await _service.getUserById(idUser);
  }

  // ============================================
  // MENGUBAH STATUS PENGGUNA
  // ============================================

  Future<void> updateUserStatus(String idUser, bool status) async {
    debugPrint("CONTROLLER UPDATE DIPANGGIL");

    await _service.updateUserStatus(idUser, status);

    // Catat aktivitas setelah update database berhasil.
    if (status) {
      await _catatAktivitas(
        'Pengguna: Admin mengaktifkan akun pengguna (ID: $idUser).',
      );
    } else {
      await _catatAktivitas(
        'Pengguna: Admin menonaktifkan akun pengguna (ID: $idUser).',
      );
    }

    debugPrint("CONTROLLER SELESAI");
  }

  // ============================================
  // MENGHAPUS PROFIL PENGGUNA
  // ============================================

  Future<void> deleteUserProfile(String idUser) async {
    await _service.deleteUserProfile(idUser);

    // Catat setelah penghapusan berhasil.
    await _catatAktivitas(
      'Pengguna: Admin menghapus akun pengguna (ID: $idUser).',
    );
  }

  // ============================================
  // MENAMBAHKAN PENGGUNA
  // ============================================

  Future<void> createUser({
    required String nama,
    required String email,
    required String password,
  }) async {
    await _service.createUser(nama: nama, email: email, password: password);

    // Password tidak pernah dimasukkan ke dalam log.
    await _catatAktivitas(
      'Pengguna: Admin menambahkan akun pengguna ($nama - $email).',
    );
  }
}
