import 'package:flutter/material.dart';

import '../../../controllers/log_admin_controller.dart';
import '../../../models/log_admin_model.dart';
import '../../../controllers/log_admin_controller.dart';

class RiwayatAktivitasAdminPage extends StatefulWidget {
  const RiwayatAktivitasAdminPage({super.key});

  @override
  State<RiwayatAktivitasAdminPage> createState() =>
      _RiwayatAktivitasAdminPageState();
}

class _RiwayatAktivitasAdminPageState extends State<RiwayatAktivitasAdminPage> {
  late final LogAdminController _controller;

  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();

    _controller = LogAdminController();
    _controller.loadLogAdmin();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ============================================
  // MEMBACA KATEGORI AKTIVITAS
  // ============================================

  String _ambilKategori(String aktivitas) {
    final bagian = aktivitas.split('|');

    if (bagian.length >= 3) {
      return bagian[0].trim();
    }

    final teks = aktivitas.toLowerCase();

    if (teks.contains('ulasan') ||
        teks.contains('rating') ||
        teks.contains('komentar')) {
      return 'Ulasan';
    }

    if (teks.contains('pengguna') || teks.contains('akun')) {
      return 'Pengguna';
    }

    return 'Destinasi';
  }

  // ============================================
  // MEMBACA JUDUL AKTIVITAS
  // ============================================

  String _ambilJudul(String aktivitas) {
    final bagian = aktivitas.split('|');

    if (bagian.length >= 3) {
      return bagian[1].trim();
    }

    return aktivitas;
  }

  // ============================================
  // MEMBACA DESKRIPSI AKTIVITAS
  // ============================================

  String _ambilDeskripsi(String aktivitas) {
    final bagian = aktivitas.split('|');

    if (bagian.length >= 3) {
      return bagian.sublist(2).join('|').trim();
    }

    return 'Aktivitas administrator pada sistem TernateSpot.';
  }

  // ============================================
  // FORMAT WAKTU
  // ============================================

  String _formatWaktu(DateTime tanggal) {
    final sekarang = DateTime.now();
    final selisih = sekarang.difference(tanggal);

    if (selisih.isNegative) {
      return 'Baru saja';
    }

    if (selisih.inSeconds < 60) {
      return 'Baru saja';
    }

    if (selisih.inMinutes < 60) {
      return '${selisih.inMinutes} menit lalu';
    }

    if (selisih.inHours < 24) {
      return '${selisih.inHours} jam lalu';
    }

    if (selisih.inDays == 1) {
      return 'Kemarin';
    }

    if (selisih.inDays < 7) {
      return '${selisih.inDays} hari lalu';
    }

    return '${tanggal.day}/${tanggal.month}/${tanggal.year}';
  }

  // ============================================
  // WARNA DAN IKON AKTIVITAS
  // ============================================

  IconData _ambilIkon(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'ulasan':
        return Icons.rate_review_rounded;

      case 'pengguna':
        return Icons.verified_user_rounded;

      default:
        return Icons.edit_location_alt_rounded;
    }
  }

  Color _ambilWarna(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'ulasan':
        return const Color(0xFF16A34A);

      case 'pengguna':
        return const Color(0xFFD97706);

      default:
        return const Color(0xFF2563EB);
    }
  }

  Color _ambilWarnaLatar(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'ulasan':
        return const Color(0xFFDCFCE7);

      case 'pengguna':
        return const Color(0xFFFEF3C7);

      default:
        return const Color(0xFFDBEAFE);
    }
  }

  // ============================================
  // MEMBUAT KARTU RIWAYAT
  // ============================================

  Widget _buildKartuLog(LogAdminModel item) {
    final kategori = _ambilKategori(item.aktivitas);
    final judul = _ambilJudul(item.aktivitas);
    final deskripsi = _ambilDeskripsi(item.aktivitas);

    final warna = _ambilWarna(kategori);
    final warnaLatar = _ambilWarnaLatar(kategori);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: warnaLatar,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(_ambilIkon(kategori), color: warna, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        judul,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _formatWaktu(item.tanggalAktivitas),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  deskripsi,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF475569),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: warnaLatar,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    kategori,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: warna,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // TAMPILAN KETIKA DATA KOSONG
  // ============================================

  Widget _buildDataKosong() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_rounded, size: 55, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              'Belum Ada Riwayat Aktivitas',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Aktivitas administrator akan muncul di sini '
              'setelah dilakukan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // HEADER
  // ============================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 44, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF084298), Color(0xFF0A58CA), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Aktivitas',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Log perubahan data & moderasi sistem',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFDBEAFE),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Destinasi', 'Ulasan', 'Pengguna'].map((
                  kat,
                ) {
                  final aktif = _filter == kat;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _filter = kat;
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: aktif
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          kat,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: aktif
                                ? const Color(0xFF0A58CA)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // BUILD UTAMA
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Column(
        children: [
          _buildHeader(),

          Expanded(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                if (_controller.isLoading && _controller.listLogAdmin.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0A58CA)),
                  );
                }

                if (_controller.errorMessage != null &&
                    _controller.listLogAdmin.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 45,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _controller.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _controller.loadLogAdmin,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final semuaLog = _controller.listLogAdmin;

                final tampil = _filter == 'Semua'
                    ? semuaLog
                    : semuaLog.where((item) {
                        return _ambilKategori(item.aktivitas) == _filter;
                      }).toList();

                return RefreshIndicator(
                  color: const Color(0xFF0A58CA),
                  onRefresh: _controller.loadLogAdmin,
                  child: tampil.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.45,
                              child: _buildDataKosong(),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(20),
                          itemCount: tampil.length,
                          itemBuilder: (ctx, i) {
                            return _buildKartuLog(tampil[i]);
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
