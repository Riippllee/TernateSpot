import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../models/kategori_model.dart';
import '../models/destinasi_model.dart';
import '../models/galeri_model.dart';
import '../services/destinasi_service.dart';
import '../services/log_admin_service.dart';

import 'dart:typed_data';

class DestinasiController extends ChangeNotifier {
  final DestinasiService _service = DestinasiService();

  final LogAdminService _logAdminService = LogAdminService();

  // ============================================
  // PENCATATAN AKTIVITAS ADMIN
  // ============================================

  Future<void> _catatAktivitas(String aktivitas) async {
    try {
      await _logAdminService.tambahLogAdmin(aktivitas);
    } catch (e) {
      debugPrint('Gagal mencatat aktivitas admin: $e');
    }
  }
  // ============================================
  // STATE KATEGORI
  // ============================================

  List<KategoriModel> _listKategori = [];
  bool _isLoadingKategori = false;

  // ============================================
  // STATE DESTINASI
  // ============================================

  List<DestinasiModel> _listDestinasi = [];
  bool _isLoadingDestinasi = false;

  // Menyimpan ringkasan rating berdasarkan ID destinasi.
  Map<int, RingkasanUlasanDestinasi> _ringkasanUlasanDestinasi = {};

  // Error khusus pengambilan rating.
  String? _errorRatingMessage;

  // ============================================
  // STATE GALERI
  // ============================================

  List<GaleriModel> _listGaleri = [];
  bool _isLoadingGaleri = false;

  // ============================================
  // STATE UMUM
  // ============================================

  String? _errorMessage;
  bool _isSuccess = false;

  // ============================================
  // GETTERS
  // ============================================

  List<KategoriModel> get listKategori => _listKategori;
  bool get isLoadingKategori => _isLoadingKategori;

  List<DestinasiModel> get listDestinasi => _listDestinasi;
  bool get isLoadingDestinasi => _isLoadingDestinasi;

  List<GaleriModel> get listGaleri => _listGaleri;
  bool get isLoadingGaleri => _isLoadingGaleri;

  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  String? get errorRatingMessage => _errorRatingMessage;

  // Mengambil nilai rata-rata rating destinasi.
  String getRatingDestinasi(int idDestinasi) {
    final ringkasan = _ringkasanUlasanDestinasi[idDestinasi];

    if (ringkasan == null || ringkasan.jumlahUlasan == 0) {
      return '-';
    }

    return ringkasan.rataRata.toStringAsFixed(1);
  }

  // Mengambil jumlah ulasan destinasi.
  int getJumlahUlasanDestinasi(int idDestinasi) {
    final ringkasan = _ringkasanUlasanDestinasi[idDestinasi];

    return ringkasan?.jumlahUlasan ?? 0;
  }

  // ============================================
  // KATEGORI CONTROLLER
  // ============================================

  Future<void> loadKategori() async {
    _isLoadingKategori = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _listKategori = await _service.getAllKategori();
    } catch (e) {
      _errorMessage = 'Gagal memuat kategori: $e';
    }

    _isLoadingKategori = false;
    notifyListeners();
  }

  Future<bool> tambahKategori(String namaKategori) async {
    _isLoadingKategori = true;
    notifyListeners();

    try {
      final kategori = KategoriModel(
        idKategori: 0,
        namaKategori: namaKategori,
        tanggalDaftar: DateTime.now(),
      );

      await _service.tambahKategori(kategori);
      await loadKategori();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah kategori: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  Future<bool> updateKategori(int id, String namaKategori) async {
    _isLoadingKategori = true;
    notifyListeners();

    try {
      final kategori = KategoriModel(
        idKategori: id,
        namaKategori: namaKategori,
        tanggalDaftar: DateTime.now(),
      );

      await _service.updateKategori(id, kategori);
      await loadKategori();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal update kategori: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  Future<bool> hapusKategori(int id) async {
    _isLoadingKategori = true;
    notifyListeners();

    try {
      await _service.hapusKategori(id);
      await loadKategori();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal hapus kategori: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  // ============================================
  // DESTINASI CONTROLLER
  // ============================================

  // Load destinasi sekaligus ringkasan rating.
  Future<void> loadDestinasi() async {
    _isLoadingDestinasi = true;
    _errorMessage = null;
    _errorRatingMessage = null;

    notifyListeners();

    try {
      // 1. Ambil seluruh data destinasi.
      _listDestinasi = await _service.getAllDestinasi();

      // 2. Ambil rating dan jumlah ulasan dari Supabase.
      try {
        _ringkasanUlasanDestinasi = await _service
            .getRingkasanUlasanDestinasi();
      } catch (e) {
        // Kegagalan rating tidak menghilangkan daftar destinasi.
        _errorRatingMessage = 'Gagal memuat rating dan ulasan: $e';

        debugPrint(_errorRatingMessage);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat destinasi: $e';
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners();
    }
  }

  // ============================================
  // TAMBAH DESTINASI
  // ============================================

  Future<bool> tambahDestinasi(DestinasiModel destinasi) async {
    _isLoadingDestinasi = true;
    notifyListeners();

try {
  await _service.tambahDestinasi(destinasi);

  await _catatAktivitas(
    'Destinasi|Menambahkan Destinasi Baru|Admin menambahkan data destinasi ke katalog.',
  );

  await loadDestinasi();

  _isSuccess = true;
  return true;
}
      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah destinasi: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners();
    }
  }

  // Menambahkan destinasi dan mengembalikan data baru.
  Future<DestinasiModel?> tambahDestinasiDanAmbilData(
    DestinasiModel destinasi,
  ) async {
    _isLoadingDestinasi = true;
    _errorMessage = null;
    _isSuccess = false;

    notifyListeners();

    try {
      final destinasiBaru = await _service.tambahDestinasi(destinasi);

      _isSuccess = true;
      return destinasiBaru;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan destinasi: $e';
      _isSuccess = false;
      return null;
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners();
    }
  }

  // ============================================
  // UPDATE DESTINASI
  // ============================================

  Future<bool> updateDestinasi(int id, DestinasiModel destinasi) async {
    _isLoadingDestinasi = true;
    notifyListeners();

    try {
      await _service.updateDestinasi(id, destinasi);
      await loadDestinasi();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal update destinasi: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners();
    }
  }

  // ============================================
  // HAPUS DESTINASI
  // ============================================

  Future<bool> hapusDestinasi(int id) async {
    _isLoadingDestinasi = true;
    notifyListeners();

    try {
      await _service.hapusDestinasi(id);
      await loadDestinasi();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal hapus destinasi: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners();
    }
  }

  // ============================================
  // GALERI CONTROLLER
  // ============================================

  Future<void> loadGaleri(int idDestinasi) async {
    _isLoadingGaleri = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _listGaleri = await _service.getGaleriByDestinasi(idDestinasi);
    } catch (e) {
      _errorMessage = 'Gagal memuat galeri: $e';
    }

    _isLoadingGaleri = false;
    notifyListeners();
  }

  // ============================================
  // TAMBAH GALERI DENGAN UPLOAD
  // ============================================

  Future<bool> tambahGaleriDenganUpload(
    int idDestinasi,
    String urlGambar,
    String keterangan,
  ) async {
    _isLoadingGaleri = true;
    notifyListeners();

    try {
      final galeri = GaleriModel(
        idGaleri: 0,
        idDestinasi: idDestinasi,
        urlGambar: urlGambar,
        keterangan: keterangan,
        tanggalDibuat: DateTime.now(),
      );

      await _service.tambahGaleri(galeri);
      await loadGaleri(idDestinasi);

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah galeri: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingGaleri = false;
      notifyListeners();
    }
  }

  // ============================================
  // HAPUS GALERI
  // ============================================

  Future<bool> hapusGaleri(int idGaleri, int idDestinasi) async {
    _isLoadingGaleri = true;
    notifyListeners();

    try {
      final storageBerhasil = await _service.hapusGaleriBesertaGambar(idGaleri);

      await loadGaleri(idDestinasi);

      if (!storageBerhasil) {
        _errorMessage =
            'Foto berhasil dihapus dari database, '
            'tetapi file di Storage belum terhapus.';

        _isSuccess = false;
        return false;
      }

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal hapus galeri: $e';
      _isSuccess = false;
      return false;
    } finally {
      _isLoadingGaleri = false;
      notifyListeners();
    }
  }

  // ============================================
  // UPLOAD GAMBAR
  // ============================================

  Future<String?> uploadGambar(Uint8List file) async {
    try {
      final url = await _service.uploadGambar(file, 'foto-destinasi');

      return url;
    } catch (e) {
      _errorMessage = 'Gagal upload gambar: $e';
      return null;
    }
  }
}
