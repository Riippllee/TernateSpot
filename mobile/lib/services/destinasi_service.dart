import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/kategori_model.dart';
import '../models/destinasi_model.dart';
import '../models/galeri_model.dart';

// ============================================
// MODEL RINGKASAN RATING DESTINASI
// ============================================

class RingkasanUlasanDestinasi {
  final double rataRata;
  final int jumlahUlasan;

  const RingkasanUlasanDestinasi({
    required this.rataRata,
    required this.jumlahUlasan,
  });
}

class DestinasiService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ============================================
  // STATISTIK DASHBOARD ADMIN
  // ============================================

  Future<Map<String, int>> getDashboardStatistics() async {
    final results = await Future.wait<int>([
      _supabase.from('user').count(CountOption.exact),
      _supabase.from('destinasi').count(CountOption.exact),
      _supabase.from('ulasan').count(CountOption.exact),
      _supabase.from('galeri_destinasi').count(CountOption.exact),
    ]);

    return {
      'total_pengguna': results[0],
      'total_destinasi': results[1],
      'total_ulasan': results[2],
      'total_foto': results[3],
    };
  }

  // ============================================
  // MENGAMBIL RATING DAN ULASAN DESTINASI
  // ============================================

  Future<Map<int, RingkasanUlasanDestinasi>>
  getRingkasanUlasanDestinasi() async {
    try {
      // Mengambil rating yang sudah dipublikasikan.
      // Mengikuti struktur tabel ulasan pada branch USER.
      final response = await _supabase
          .from('ulasan')
          .select('id_destinasi, rating')
          .eq('status', true);

      final Map<int, int> totalRatingPerDestinasi = {};
      final Map<int, int> jumlahUlasanPerDestinasi = {};

      for (final item in response) {
        final idDestinasi = (item['id_destinasi'] as num?)?.toInt();

        final rating = (item['rating'] as num?)?.toInt();

        if (idDestinasi == null || rating == null || rating < 1 || rating > 5) {
          continue;
        }

        totalRatingPerDestinasi[idDestinasi] =
            (totalRatingPerDestinasi[idDestinasi] ?? 0) + rating;

        jumlahUlasanPerDestinasi[idDestinasi] =
            (jumlahUlasanPerDestinasi[idDestinasi] ?? 0) + 1;
      }

      final Map<int, RingkasanUlasanDestinasi> hasil = {};

      for (final idDestinasi in jumlahUlasanPerDestinasi.keys) {
        final jumlah = jumlahUlasanPerDestinasi[idDestinasi]!;
        final total = totalRatingPerDestinasi[idDestinasi] ?? 0;

        hasil[idDestinasi] = RingkasanUlasanDestinasi(
          rataRata: total / jumlah,
          jumlahUlasan: jumlah,
        );
      }

      return hasil;
    } catch (e) {
      debugPrint('ERROR MENGAMBIL RATING DESTINASI: $e');
      rethrow;
    }
  }

  // ============================================
  // DESTINASI PUBLIK
  // ============================================

  Future<List<DestinasiModel>> getDestinasiPublik() async {
    final response = await _supabase
        .from('destinasi')
        .select()
        .eq('status', true)
        .order('nama_destinasi');

    return (response as List)
        .map((json) => DestinasiModel.fromJson(json))
        .toList();
  }

  // ============================================
  // CRUD KATEGORI
  // ============================================

  Future<List<KategoriModel>> getAllKategori() async {
    final response = await _supabase
        .from('kategori')
        .select()
        .order('nama_kategori');

    return (response as List)
        .map((json) => KategoriModel.fromJson(json))
        .toList();
  }

  Future<void> tambahKategori(KategoriModel kategori) async {
    await _supabase.from('kategori').insert(kategori.toJson());
  }

  Future<void> updateKategori(int id, KategoriModel kategori) async {
    await _supabase
        .from('kategori')
        .update(kategori.toJson())
        .eq('id_kategori', id);
  }

  Future<void> hapusKategori(int id) async {
    await _supabase.from('kategori').delete().eq('id_kategori', id);
  }

  // ============================================
  // CRUD DESTINASI
  // ============================================

  Future<List<DestinasiModel>> getAllDestinasi() async {
    final response = await _supabase
        .from('destinasi')
        .select()
        .order('nama_destinasi');

    return (response as List)
        .map((json) => DestinasiModel.fromJson(json))
        .toList();
  }

  Future<DestinasiModel?> getDestinasiById(int id) async {
    final response = await _supabase
        .from('destinasi')
        .select()
        .eq('id_destinasi', id)
        .single();

    return DestinasiModel.fromJson(response);
  }

  Future<DestinasiModel> tambahDestinasi(DestinasiModel destinasi) async {
    final response = await _supabase
        .from('destinasi')
        .insert(destinasi.toJson())
        .select()
        .single();

    return DestinasiModel.fromJson(response);
  }

  Future<void> updateDestinasi(int id, DestinasiModel destinasi) async {
    // Ambil URL foto utama sebelum diperbarui.
    final dataLama = await _supabase
        .from('destinasi')
        .select('foto_utama')
        .eq('id_destinasi', id)
        .single();

    final fotoLama = dataLama['foto_utama'] as String;

    // Perbarui data destinasi dan pastikan barisnya berubah.
    final hasilUpdate = await _supabase
        .from('destinasi')
        .update(destinasi.toJson())
        .eq('id_destinasi', id)
        .select('id_destinasi');

    if (hasilUpdate.isEmpty) {
      throw Exception('Destinasi gagal diperbarui.');
    }

    // Jika foto utama diganti, bersihkan file lama.
    if (fotoLama.isNotEmpty && fotoLama != destinasi.fotoUtama) {
      try {
        final berhasil = await bersihkanGambarJikaTidakDigunakan(fotoLama);

        if (!berhasil) {
          debugPrint('Peringatan: foto utama lama belum berhasil dibersihkan.');
        }
      } catch (e) {
        debugPrint('Peringatan: gagal membersihkan foto lama: $e');
      }
    }
  }

  Future<void> hapusDestinasi(int id) async {
    // 1. Ambil foto utama.
    final destinasi = await _supabase
        .from('destinasi')
        .select('foto_utama')
        .eq('id_destinasi', id)
        .single();

    final fotoUtama = destinasi['foto_utama'] as String;

    // 2. Ambil URL seluruh foto galeri.
    final galeri = await _supabase
        .from('galeri_destinasi')
        .select('url_gambar')
        .eq('id_destinasi', id);

    final daftarUrlGambar = <String>{
      fotoUtama,
      ...galeri.map((item) => item['url_gambar'] as String),
    };

    // 3. Hapus data galeri.
    await _supabase.from('galeri_destinasi').delete().eq('id_destinasi', id);

    // 4. Hapus destinasi.
    final destinasiTerhapus = await _supabase
        .from('destinasi')
        .delete()
        .eq('id_destinasi', id)
        .select('id_destinasi');

    if (destinasiTerhapus.isEmpty) {
      throw Exception('Destinasi gagal dihapus.');
    }

    // 5. Bersihkan file gambar.
    final gambarGagalDibersihkan = <String>[];

    for (final url in daftarUrlGambar) {
      try {
        final berhasil = await bersihkanGambarJikaTidakDigunakan(url);

        if (!berhasil) {
          gambarGagalDibersihkan.add(url);
        }
      } catch (e) {
        gambarGagalDibersihkan.add(url);
      }
    }

    // 6. Laporkan jika ada file gagal dibersihkan.
    if (gambarGagalDibersihkan.isNotEmpty) {
      throw Exception(
        'Destinasi berhasil dihapus, tetapi '
        '${gambarGagalDibersihkan.length} file gambar '
        'belum berhasil dibersihkan dari Storage.',
      );
    }
  }

  // ============================================
  // CRUD GALERI
  // ============================================

  Future<List<GaleriModel>> getGaleriByDestinasi(int idDestinasi) async {
    final response = await _supabase
        .from('galeri_destinasi')
        .select()
        .eq('id_destinasi', idDestinasi)
        .order('tanggal_dibuat', ascending: false);

    return (response as List)
        .map((json) => GaleriModel.fromJson(json))
        .toList();
  }

  Future<void> tambahGaleri(GaleriModel galeri) async {
    await _supabase.from('galeri_destinasi').insert(galeri.toJson());
  }

  Future<void> hapusGaleri(int idGaleri) async {
    await _supabase.from('galeri_destinasi').delete().eq('id_galeri', idGaleri);
  }

  // ============================================
  // UPLOAD GAMBAR KE SUPABASE STORAGE
  // ============================================

  Future<String> uploadGambar(Uint8List bytes, String bucketName) async {
    try {
      String extension;
      String contentType;

      // Deteksi JPEG.
      if (bytes.length >= 3 &&
          bytes[0] == 0xFF &&
          bytes[1] == 0xD8 &&
          bytes[2] == 0xFF) {
        extension = 'jpg';
        contentType = 'image/jpeg';

        // Deteksi PNG.
      } else if (bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47 &&
          bytes[4] == 0x0D &&
          bytes[5] == 0x0A &&
          bytes[6] == 0x1A &&
          bytes[7] == 0x0A) {
        extension = 'png';
        contentType = 'image/png';
      } else {
        throw Exception('Format gambar tidak didukung. Gunakan JPG atau PNG.');
      }

      final fileName =
          'img_${DateTime.now().microsecondsSinceEpoch}.$extension';

      await _supabase.storage
          .from(bucketName)
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      return _supabase.storage.from(bucketName).getPublicUrl(fileName);
    } catch (e) {
      throw Exception('Gagal upload gambar: $e');
    }
  }

  Future<void> hapusGambar(String fileName, String bucketName) async {
    try {
      await _supabase.storage.from(bucketName).remove([fileName]);
    } catch (e) {
      throw Exception('Gagal hapus gambar: $e');
    }
  }

  // ============================================
  // MEMBERSIHKAN GAMBAR JIKA TIDAK DIGUNAKAN
  // ============================================

  Future<bool> bersihkanGambarJikaTidakDigunakan(String urlGambar) async {
    if (urlGambar.trim().isEmpty) return true;

    final galeriLain = await _supabase
        .from('galeri_destinasi')
        .select('id_galeri')
        .eq('url_gambar', urlGambar)
        .limit(1);

    final destinasiLain = await _supabase
        .from('destinasi')
        .select('id_destinasi')
        .eq('foto_utama', urlGambar)
        .limit(1);

    if (galeriLain.isNotEmpty || destinasiLain.isNotEmpty) {
      return true;
    }

    final uri = Uri.tryParse(urlGambar);

    if (uri == null) return true;

    final bucketUri = Uri.parse(
      _supabase.storage.from('foto-destinasi').getPublicUrl(''),
    );

    final prefix = bucketUri.path.endsWith('/')
        ? bucketUri.path
        : '${bucketUri.path}/';

    if (uri.origin != bucketUri.origin || !uri.path.startsWith(prefix)) {
      return true;
    }

    final pathGambar = Uri.decodeComponent(uri.path.substring(prefix.length));

    if (pathGambar.isEmpty) return true;

    try {
      await hapusGambar(pathGambar, 'foto-destinasi');
      return true;
    } catch (e) {
      return false;
    }
  }

  // ============================================
  // HAPUS GALERI BESERTA GAMBAR
  // ============================================

  Future<bool> hapusGaleriBesertaGambar(int idGaleri) async {
    // 1. Ambil informasi foto.
    final data = await _supabase
        .from('galeri_destinasi')
        .select('url_gambar')
        .eq('id_galeri', idGaleri)
        .single();

    final urlGambar = data['url_gambar'] as String;

    // 2. Hapus data galeri.
    final terhapus = await _supabase
        .from('galeri_destinasi')
        .delete()
        .eq('id_galeri', idGaleri)
        .select('id_galeri');

    if (terhapus.isEmpty) {
      throw Exception('Data galeri gagal dihapus.');
    }

    // 3. Periksa penggunaan URL di galeri lain.
    final galeriLain = await _supabase
        .from('galeri_destinasi')
        .select('id_galeri')
        .eq('url_gambar', urlGambar)
        .limit(1);

    // 4. Periksa penggunaan URL di foto utama.
    final fotoUtamaLain = await _supabase
        .from('destinasi')
        .select('id_destinasi')
        .eq('foto_utama', urlGambar)
        .limit(1);

    if (galeriLain.isNotEmpty || fotoUtamaLain.isNotEmpty) {
      return true;
    }

    // 5. Pastikan URL berasal dari bucket aplikasi.
    final uri = Uri.parse(urlGambar);

    final bucketUrl = Uri.parse(
      _supabase.storage.from('foto-destinasi').getPublicUrl(''),
    );

    final prefix = bucketUrl.path.endsWith('/')
        ? bucketUrl.path
        : '${bucketUrl.path}/';

    if (uri.origin != bucketUrl.origin || !uri.path.startsWith(prefix)) {
      return true;
    }

    final pathGambar = Uri.decodeComponent(uri.path.substring(prefix.length));

    if (pathGambar.isEmpty) return true;

    // 6. Hapus file Storage.
    try {
      await hapusGambar(pathGambar, 'foto-destinasi');
      return true;
    } catch (e) {
      return false;
    }
  }
}
