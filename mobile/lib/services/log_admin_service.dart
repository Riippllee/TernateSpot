import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/log_admin_model.dart';

class LogAdminService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ============================================
  // MENAMBAHKAN LOG ADMIN
  // ============================================

  Future<void> tambahLogAdmin(String aktivitas) async {
    final admin = _supabase.auth.currentUser;

    if (admin == null) {
      throw Exception('Admin belum login.');
    }

    if (aktivitas.trim().isEmpty) {
      throw Exception('Aktivitas tidak boleh kosong.');
    }

    await _supabase.from('log_admin').insert({
      'id_user': admin.id,
      'aktivitas': aktivitas.trim(),
      'tanggal_aktivitas': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // ============================================
  // MENGAMBIL SELURUH LOG ADMIN
  // ============================================

  Future<List<LogAdminModel>> getLogAdmin() async {
    final admin = _supabase.auth.currentUser;

    if (admin == null) {
      throw Exception('Admin belum login.');
    }

    final response = await _supabase
        .from('log_admin')
        .select()
        .eq('id_user', admin.id)
        .order('tanggal_aktivitas', ascending: false);

    return (response as List)
        .map((json) => LogAdminModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // ============================================
  // MENGHAPUS LOG ADMIN
  // ============================================

  Future<void> hapusLogAdmin(int idLog) async {
    await _supabase.from('log_admin').delete().eq('id_log', idLog);
  }
}
