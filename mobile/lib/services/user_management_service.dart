import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';

class UserManagementService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==========================================
  // MENGAMBIL SELURUH PENGGUNA
  // ==========================================

  Future<List<UserModel>> getAllUsers() async {
    final data = await _supabase.from('user').select();

    return data.map<UserModel>((json) => UserModel.fromJson(json)).toList();
  }

  // ==========================================
  // MENGAMBIL PENGGUNA BERDASARKAN ID
  // ==========================================

  Future<UserModel?> getUserById(String idUser) async {
    final data = await _supabase
        .from('user')
        .select()
        .eq('id_user', idUser)
        .maybeSingle();

    if (data == null) {
      return null;
    }

    return UserModel.fromJson(data);
  }

  // ==========================================
  // MEMERIKSA ROLE ADMIN
  // ==========================================

  Future<bool> _isAdmin(String idUser) async {
    final data = await _supabase
        .from('user')
        .select('role')
        .eq('id_user', idUser)
        .single();

    final role = data['role']?.toString().trim().toLowerCase();

    return role == 'admin' || role == 'administrator';
  }

  // ==========================================
  // MENGUBAH STATUS PENGGUNA
  // ==========================================

  Future<void> updateUserStatus(String idUser, bool status) async {
    // Akun Admin tidak boleh diaktifkan atau
    // dinonaktifkan melalui Manajemen Pengguna.
    if (await _isAdmin(idUser)) {
      throw Exception('Status akun Admin tidak dapat diubah.');
    }

    final response = await _supabase
        .from('user')
        .update({'status': status})
        .eq('id_user', idUser)
        .select('id_user');

    if (response.isEmpty) {
      throw Exception('Status pengguna gagal diperbarui.');
    }

    debugPrint('Status pengguna berhasil diperbarui: $idUser');
  }

  // ==========================================
  // MENGHAPUS PENGGUNA
  // ==========================================

  Future<void> deleteUserProfile(String idUser) async {
    // Mencegah penghapusan akun Admin dari UI.
    if (await _isAdmin(idUser)) {
      throw Exception('Akun Admin tidak dapat dihapus.');
    }

    final response = await _supabase.functions.invoke(
      'delete-user',
      body: {'userId': idUser},
    );

    final data = response.data;

    if (response.status < 200 || response.status >= 300) {
      throw Exception('Gagal menghapus pengguna: $data');
    }

    if (data is Map && data['error'] != null) {
      throw Exception(data['error'].toString());
    }

    debugPrint('Pengguna berhasil dihapus: $idUser');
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

    final response = await _supabase.functions.invoke(
      'create-user',
      body: {'nama': namaBersih, 'email': emailBersih, 'password': password},
    );

    final data = response.data;

    if (response.status < 200 || response.status >= 300) {
      final message = data is Map && data['error'] != null
          ? data['error'].toString()
          : 'Gagal membuat pengguna.';

      throw Exception(message);
    }

    if (data is Map && data['error'] != null) {
      throw Exception(data['error'].toString());
    }

    debugPrint('Pengguna berhasil ditambahkan: $emailBersih');
  }
}
