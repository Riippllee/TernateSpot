import 'package:flutter/material.dart';

import '../models/log_admin_model.dart';
import '../services/log_admin_service.dart';

class LogAdminController extends ChangeNotifier {
  final LogAdminService _service = LogAdminService();

  // ============================================
  // STATE
  // ============================================

  List<LogAdminModel> _listLogAdmin = [];

  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;

  // ============================================
  // GETTERS
  // ============================================

  List<LogAdminModel> get listLogAdmin => _listLogAdmin;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isSuccess => _isSuccess;

  // ============================================
  // LOAD LOG ADMIN
  // ============================================

  Future<void> loadLogAdmin() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _listLogAdmin = await _service.getLogAdmin();
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat aktivitas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================
  // TAMBAH LOG ADMIN
  // ============================================

  Future<bool> tambahLogAdmin(String aktivitas) async {
    _errorMessage = null;
    _isSuccess = false;

    try {
      await _service.tambahLogAdmin(aktivitas);

      await loadLogAdmin();

      _isSuccess = true;
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan riwayat aktivitas: $e';
      _isSuccess = false;

      notifyListeners();

      return false;
    }
  }

  // ============================================
  // HAPUS LOG ADMIN
  // ============================================

  Future<bool> hapusLogAdmin(int idLog) async {
    _errorMessage = null;
    _isSuccess = false;

    try {
      await _service.hapusLogAdmin(idLog);

      await loadLogAdmin();

      _isSuccess = true;
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus riwayat aktivitas: $e';
      _isSuccess = false;

      notifyListeners();

      return false;
    }
  }
}
