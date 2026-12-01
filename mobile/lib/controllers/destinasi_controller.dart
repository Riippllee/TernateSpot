import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../models/kategori_model.dart';
import '../models/destinasi_model.dart';
import '../models/galeri_model.dart';
import '../services/destinasi_service.dart';
import '../services/log_admin_service.dart';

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

  // ============================================
  // STATE RATING DAN ULASAN
  // ============================================

  Map<int, RingkasanUlasanDestinasi> _ringkasanUlasanDestinasi = {};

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

  // ============================================
  // GET RATING DESTINASI
  // ============================================

  String getRatingDestinasi(int idDestinasi) {
    final ringkasan = _ringkasanUlasanDestinasi[idDestinasi];

    if (ringkasan == null || ringkasan.jumlahUlasan == 0) {
      return '-';
    }

    return ringkasan.rataRata.toStringAsFixed(1);
  }

  // ============================================
  // GET JUMLAH ULASAN DESTINASI
  // ============================================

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
      debugPrint(_errorMessage);
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  Future<bool> tambahKategori(String namaKategori) async {
    _isLoadingKategori = true;
    _errorMessage = null;
    _isSuccess = false;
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
      debugPrint(_errorMessage);
      return false;
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  Future<bool> updateKategori(int id, String namaKategori) async {
    _isLoadingKategori = true;
    _errorMessage = null;
    _isSuccess = false;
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
      _errorMessage = 'Gagal memperbarui kategori: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
      return false;
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  Future<bool> hapusKategori(int id) async {
    _isLoadingKategori = true;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      await _service.hapusKategori(id);
      await loadKategori();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus kategori: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
      return false;
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  // ============================================
  // DESTINASI CONTROLLER
  // ============================================

  Future<void> loadDestinasi() async {
    _isLoadingDestinasi = true;
    _errorMessage = null;
    _errorRatingMessage = null;

    notifyListeners();

    try {
      // 1. Mengambil seluruh data destinasi.
      _listDestinasi = await _service.getAllDestinasi();

      // 2. Mengambil rating dan jumlah ulasan dari Supabase.
      try {
        _ringkasanUlasanDestinasi = await _service
            .getRingkasanUlasanDestinasi();
      } catch (e) {
        _errorRatingMessage = 'Gagal memuat rating dan ulasan: $e';

        debugPrint(_errorRatingMessage);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat destinasi: $e';
      debugPrint(_errorMessage);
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
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      await _service.tambahDestinasi(destinasi);
      await _catatAktivitas('Admin menambahkan destinasi baru.');

      await loadDestinasi();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah destinasi: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
      return false;
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners();
    }
  }

  // ============================================
  // TAMBAH DESTINASI DAN AMBIL DATA BARU
  // ============================================

  Future<DestinasiModel?> tambahDestinasiDanAmbilData(
    DestinasiModel destinasi,
  ) async {
    _isLoadingDestinasi = true;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      final DestinasiModel destinasiBaru = await _service.tambahDestinasi(
        destinasi,
      );
      await _catatAktivitas('Admin menambahkan destinasi baru.');
      await loadDestinasi();

      _isSuccess = true;

      return destinasiBaru;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan destinasi: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);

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
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      await _service.updateDestinasi(id, destinasi);
      await _catatAktivitas('Admin memperbarui data destinasi (ID: $id).');

      await loadDestinasi();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui destinasi: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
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
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      await _service.hapusDestinasi(id);
      await _catatAktivitas('Admin menghapus destinasi (ID: $id).');
      await loadDestinasi();

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus destinasi: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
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
      debugPrint(_errorMessage);
    } finally {
      _isLoadingGaleri = false;
      notifyListeners();
    }
  }

  // ============================================
  // TAMBAH GALERI
  // ============================================

  Future<bool> tambahGaleriDenganUpload(
    int idDestinasi,
    String urlGambar,
    String keterangan,
  ) async {
    _isLoadingGaleri = true;
    _errorMessage = null;
    _isSuccess = false;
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

      _listGaleri = await _service.getGaleriByDestinasi(idDestinasi);

      _isSuccess = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan foto galeri: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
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
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      final bool storageBerhasil = await _service.hapusGaleriBesertaGambar(
        idGaleri,
      );

      _listGaleri = await _service.getGaleriByDestinasi(idDestinasi);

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
      _errorMessage = 'Gagal menghapus foto galeri: $e';
      _isSuccess = false;
      debugPrint(_errorMessage);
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
    _errorMessage = null;

    try {
      final String url = await _service.uploadGambar(file, 'foto-destinasi');

      return url;
    } catch (e) {
      _errorMessage = 'Gagal mengunggah gambar: $e';
      debugPrint(_errorMessage);
      notifyListeners();

      return null;
    }
  }
}
