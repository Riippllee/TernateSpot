import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ternatespot/views/admin/profile/keamanan_password.dart';
import 'package:ternatespot/views/auth/login_page.dart';
import 'package:ternatespot/services/destinasi_service.dart';

class RiwayatAktivitasAdminPage extends StatefulWidget {
  const RiwayatAktivitasAdminPage({super.key});

  @override
  State<RiwayatAktivitasAdminPage> createState() =>
      _RiwayatAktivitasAdminPageState();
}

class _RiwayatAktivitasAdminPageState extends State<RiwayatAktivitasAdminPage> {
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final semuaLog = [
      [
        'Menyetujui Ulasan Pengunjung',
        'Ulasan pada Pantai Sulamadaha dipublikasikan.',
        'Ulasan',
        '10 menit lalu',
        Icons.rate_review_rounded,
        const Color(0xFF16A34A),
        const Color(0xFFDCFCE7),
      ],
      [
        'Memperbarui Data Destinasi',
        'Mengubah informasi jam buka Benteng Oranje.',
        'Destinasi',
        '1 jam lalu',
        Icons.edit_location_alt_rounded,
        const Color(0xFF2563EB),
        const Color(0xFFDBEAFE),
      ],
      [
        'Menambahkan Destinasi Baru',
        'Menambahkan Danau Tolire Besar ke katalog.',
        'Destinasi',
        '3 jam lalu',
        Icons.add_location_alt_rounded,
        const Color(0xFF7C3AED),
        const Color(0xFFEDE9FE),
      ],
      [
        'Verifikasi Akun Pengguna',
        'Mengaktifkan akun kontributor wisata lokal.',
        'Pengguna',
        'Kemarin',
        Icons.verified_user_rounded,
        const Color(0xFFD97706),
        const Color(0xFFFEF3C7),
      ],
    ];

    final tampil = _filter == 'Semua'
        ? semuaLog
        : semuaLog.where((e) => e[2] == _filter).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(8, 44, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF084298),
                  Color(0xFF0A58CA),
                  Color(0xFF2563EB),
                ],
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
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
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
                      children: ['Semua', 'Destinasi', 'Ulasan', 'Pengguna']
                          .map((kat) {
                            final aktif = _filter == kat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                onTap: () => setState(() => _filter = kat),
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
                          })
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: tampil.length,
              itemBuilder: (ctx, i) {
                final item = tampil[i];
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
                          color: item[6] as Color,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          item[4] as IconData,
                          color: item[5] as Color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item[0] as String,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                Text(
                                  item[3] as String,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item[1] as String,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF475569),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
