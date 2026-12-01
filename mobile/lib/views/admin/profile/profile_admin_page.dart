import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ternatespot/views/admin/profile/keamanan_password.dart';
import 'package:ternatespot/views/admin/profile/riwayat.dart';
import 'package:ternatespot/views/auth/login_page.dart';
import 'package:ternatespot/services/destinasi_service.dart';
import 'package:image_picker/image_picker.dart';

const Color warnaLatar = Color(0xFFF3F6FC);
const Color warnaBiruUtama = Color(0xFF155EEF);
const Color warnaBiruGelap = Color(0xFF002B80);
const Color warnaTeksUtama = Color(0xFF101828);
const Color warnaTeksAbu = Color(0xFF667085);
const Color warnaGaris = Color(0xFFEAECF0);

class ProfileAdminPage extends StatefulWidget {
  const ProfileAdminPage({super.key});

  @override
  State<ProfileAdminPage> createState() => _ProfileAdminPageState();
}

class _ProfileAdminPageState extends State<ProfileAdminPage> {
  // Service statistik dari Supabase
  final DestinasiService _destinasiService = DestinasiService();
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _namaEditCtrl = TextEditingController();
  bool _isUploadingFoto = false;

  // Statistik profil admin
  int totalDestinasi = 0;
  int totalUlasan = 0;

  bool isLoadingStatistik = true;

  String namaAdmin = 'Admin';
  String roleAdmin = 'Super Administrator';
  String emailAdmin = '';
  String idAdmin = 'ADM-TERNATE-001';

  String? fotoProfilAdmin;
  bool isLoadingProfil = true;

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _ubahFotoProfilAdmin() async {
    if (_isUploadingFoto) return;

    try {
      final foto = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (foto == null || !mounted) return;

      final ekstensi = foto.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png'].contains(ekstensi)) {
        _tampilkanPesan('Foto harus berformat JPG atau PNG.');
        return;
      }

      final bytes = await foto.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        _tampilkanPesan('Ukuran foto maksimal 5 MB.');
        return;
      }

      if (!mounted) return;
      setState(() => _isUploadingFoto = true);

      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Sesi Admin tidak ditemukan.');
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${user.id}/avatar_$timestamp.$ekstensi';

      final contentType = ekstensi == 'png' ? 'image/png' : 'image/jpeg';

      // Upload foto ke Supabase Storage.
      await supabase.storage
          .from('foto-profil')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      final url = supabase.storage.from('foto-profil').getPublicUrl(path);

      // Simpan URL ke profil Admin.
      final hasil = await supabase
          .from('user')
          .update({
            'foto_profil': url,
            'tanggal_perubahan': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id_user', user.id)
          .select('id_user, foto_profil')
          .maybeSingle();

      if (hasil == null) {
        throw Exception('Data foto profil tidak berhasil diperbarui.');
      }

      if (!mounted) return;

      setState(() {
        fotoProfilAdmin = url;
      });

      _tampilkanPesan('Foto profil berhasil diperbarui.');
    } catch (e) {
      debugPrint('ERROR UPLOAD FOTO ADMIN: $e');

      if (!mounted) return;
      _tampilkanPesan('Gagal mengganti foto profil Admin.');
    } finally {
      if (mounted) {
        setState(() => _isUploadingFoto = false);
      }
    }
  }

  void _editProfil() {
    _namaEditCtrl.text = namaAdmin;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 12, 16, 20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF084298),
                        warnaBiruGelap,
                        warnaBiruUtama,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.manage_accounts_rounded,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit Profil Admin',
                                  style: TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Perbarui nama tampilan administrator',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFDBEAFE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              size: 18,
                              color: warnaBiruUtama,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Peran: Super Administrator (Level 1)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: warnaBiruGelap,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Nama Tampilan',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: warnaTeksUtama,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _namaEditCtrl,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: warnaTeksUtama,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Masukkan nama administrator',
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            color: warnaBiruUtama,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: warnaBiruUtama,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: warnaTeksAbu,
                                  side: const BorderSide(
                                    color: Color(0xFFCBD5E1),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                child: const Text(
                                  'Batal',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final namaBaru = _namaEditCtrl.text.trim();

                                  if (namaBaru.isEmpty) {
                                    _tampilkanPesan(
                                      'Nama administrator tidak boleh kosong.',
                                    );
                                    return;
                                  }

                                  try {
                                    final supabase = Supabase.instance.client;
                                    final currentUser =
                                        supabase.auth.currentUser;

                                    if (currentUser == null) {
                                      throw Exception(
                                        'Sesi administrator tidak ditemukan.',
                                      );
                                    }

                                    final hasil = await supabase
                                        .from('user')
                                        .update({
                                          'nama': namaBaru,
                                          'tanggal_perubahan': DateTime.now()
                                              .toUtc()
                                              .toIso8601String(),
                                        })
                                        .eq('id_user', currentUser.id)
                                        .select('id_user, nama')
                                        .maybeSingle();

                                    if (hasil == null) {
                                      throw Exception(
                                        'Profil tidak diperbarui. Periksa ID pengguna dan kebijakan RLS Supabase.',
                                      );
                                    }

                                    if (!mounted) return;

                                    Navigator.of(ctx).pop();

                                    await _loadProfilAdmin();

                                    if (!mounted) return;

                                    _tampilkanPesan(
                                      'Profil administrator berhasil diperbarui.',
                                    );
                                  } catch (e) {
                                    debugPrint('ERROR UPDATE PROFIL ADMIN: $e');

                                    if (!mounted) return;

                                    _tampilkanPesan(
                                      'Gagal memperbarui profil: $e',
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 19,
                                ),
                                label: const Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: warnaBiruUtama,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _tampilkanTentang(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.explore_rounded,
                size: 34,
                color: warnaBiruUtama,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'TernateSpot',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: warnaTeksUtama,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Versi 1.0.0 • Build 2026.11',
              style: TextStyle(fontSize: 12, color: warnaTeksAbu),
            ),
            const SizedBox(height: 14),
            const Text(
              'Sistem informasi pariwisata Kota Ternate untuk mempermudah pengelolaan destinasi wisata dan moderasi ulasan pengunjung.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pengembang',
                        style: TextStyle(fontSize: 12.5, color: warnaTeksAbu),
                      ),
                      Text(
                        'Tim TernateSpot',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Institusi',
                        style: TextStyle(fontSize: 12.5, color: warnaTeksAbu),
                      ),
                      Text(
                        'Universitas Khairun',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: warnaBiruUtama,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tutup',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _konfirmasiLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        content: const Text(
          'Sesi administrator Anda akan diakhiri. Anda perlu masuk kembali untuk mengelola TernateSpot.',
          style: TextStyle(fontSize: 13.5, color: warnaTeksAbu),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: warnaTeksAbu)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD92D20),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();

              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  // ============================================
  // LOAD STATISTIK PROFIL ADMIN
  // ============================================
  @override
  void dispose() {
    _namaEditCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadStatistikProfil();
    _loadProfilAdmin();
  }

  Future<void> _loadProfilAdmin() async {
    try {
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      if (currentUser == null) return;

      final response = await supabase
          .from('user')
          .select('id_user, nama, email, foto_profil, role')
          .eq('id_user', currentUser.id)
          .maybeSingle();

      if (!mounted) return;

      if (response == null) {
        _tampilkanPesan('Data profil administrator tidak ditemukan.');
        return;
      }

      setState(() {
        namaAdmin = response['nama'] ?? 'Admin';

        // Email Auth menjadi sumber utama.
        emailAdmin = currentUser.email ?? response['email'] ?? '';

        fotoProfilAdmin = response['foto_profil'];

        final role = response['role']?.toString() ?? 'admin';

        roleAdmin = role == 'admin' ? 'Super Administrator' : role;

        isLoadingProfil = false;
      });
    } catch (e) {
      debugPrint('ERROR LOAD PROFIL ADMIN: $e');

      if (!mounted) return;

      setState(() {
        isLoadingProfil = false;
      });

      _tampilkanPesan('Gagal memuat profil administrator.');
    }
  }

  Future<void> _loadStatistikProfil() async {
    try {
      final statistik = await _destinasiService.getDashboardStatistics();

      if (!mounted) return;

      setState(() {
        totalDestinasi = statistik['total_destinasi'] ?? 0;
        totalUlasan = statistik['total_ulasan'] ?? 0;
        isLoadingStatistik = false;
      });
    } catch (e, stackTrace) {
      // Hindari interpolasi objek exception pada Flutter Web.
      debugPrint('GAGAL MEMUAT STATISTIK PROFIL ADMIN');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        isLoadingStatistik = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaLatar,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HEADER LENGKUNG + FLOATING PROFILE CARD
            _buildHeaderDanKartuProfil(),

            // 2. KONTEN UTAMA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BARIS RINGKASAN MINI (TANPA UPTIME)
                  _buildRingkasanMini(),
                  const SizedBox(height: 22),

                  // LABEL SECTION
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'PENGATURAN & INFORMASI',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: warnaTeksAbu,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),

                  // GRUP MENU UTAMA DENGAN STATUS BADGE
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: warnaGaris),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF101828).withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildItemMenu(
                          icon: Icons.lock_outline_rounded,
                          iconColor: warnaBiruUtama,
                          iconBg: const Color(0xFFEFF4FF),
                          title: 'Keamanan & Password',
                          subtitle: 'Proteksi akun & autentikasi',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const KeamananPasswordAdminPage(),
                              ),
                            );

                            if (!mounted) return;

                            await _loadProfilAdmin();
                          },
                        ),
                        const Divider(
                          height: 1,
                          color: warnaGaris,
                          indent: 66,
                          endIndent: 16,
                        ),
                        _buildItemMenu(
                          icon: Icons.history_rounded,
                          iconColor: const Color(0xFF6938EF),
                          iconBg: const Color(0xFFF4F3FF),
                          title: 'Riwayat Aktivitas',
                          subtitle: 'Log perubahan & moderasi',
                          badgeText: 'Baru',
                          badgeBg: const Color(0xFFEFF4FF),
                          badgeColor: warnaBiruUtama,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const RiwayatAktivitasAdminPage(),
                              ),
                            );
                          },
                        ),
                        const Divider(
                          height: 1,
                          color: warnaGaris,
                          indent: 66,
                          endIndent: 16,
                        ),
                        _buildItemMenu(
                          icon: Icons.info_outline_rounded,
                          iconColor: const Color(0xFF0E9384),
                          iconBg: const Color(0xFFF0FDF9),
                          title: 'Tentang TernateSpot',
                          subtitle: 'Informasi sistem & pengembang',
                          badgeText: 'v1.0.0',
                          badgeBg: const Color(0xFFF2F4F7),
                          badgeColor: warnaTeksAbu,
                          onTap: () => _tampilkanTentang(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // TOMBOL KELUAR DARI AKUN
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFEE4E2)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD92D20).withOpacity(0.05),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _buildItemMenu(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFD92D20),
                      iconBg: const Color(0xFFFEF3F2),
                      title: 'Keluar dari Akun',
                      titleColor: const Color(0xFFD92D20),
                      subtitle: 'Akhiri sesi administrator saat ini',
                      chevronColor: const Color(0xFFD92D20).withOpacity(0.6),
                      onTap: _konfirmasiLogout,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // FOOTER ID ADMIN
                  Center(
                    child: Text(
                      'TernateSpot Administrator • ID: $idAdmin',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF98A2B3),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderDanKartuProfil() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Biru Lengkung di Bagian Atas
        Container(
          height: 215,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E68F6), warnaBiruGelap],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                top: -20,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                ),
              ),
              Positioned(
                left: -40,
                bottom: 10,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Isi Header + Kartu Putih Melayang
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profil Admin',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pusat kendali akun administrator',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withOpacity(0.82),
                  ),
                ),
                const SizedBox(height: 20),

                // Kartu Profil Putih Melayang
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: warnaGaris),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF002B80).withOpacity(0.10),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Avatar dengan Ring Gradien

                          GestureDetector(
                            onTap: _isUploadingFoto
                                ? null
                                : _ubahFotoProfilAdmin,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF2E90FA),
                                        warnaBiruUtama,
                                      ],
                                    ),
                                  ),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFEFF4FF),
                                    ),
                                    child: ClipOval(
                                      child:
                                          fotoProfilAdmin != null &&
                                              fotoProfilAdmin!.isNotEmpty
                                          ? Image.network(
                                              fotoProfilAdmin!,
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return const Icon(
                                                      Icons.person_rounded,
                                                      color: warnaBiruUtama,
                                                      size: 32,
                                                    );
                                                  },
                                            )
                                          : const Icon(
                                              Icons.person_rounded,
                                              color: warnaBiruUtama,
                                              size: 32,
                                            ),
                                    ),
                                  ),
                                ),

                                // Indikator proses upload / tombol kamera.
                                Positioned(
                                  right: -4,
                                  bottom: -4,
                                  child: Container(
                                    width: 27,
                                    height: 27,
                                    decoration: BoxDecoration(
                                      color: warnaBiruUtama,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: _isUploadingFoto
                                        ? const Padding(
                                            padding: EdgeInsets.all(5),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.camera_alt_rounded,
                                            size: 15,
                                            color: Colors.white,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 14),
                          // Info Nama, Role, dan Email
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        namaAdmin,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: warnaTeksUtama,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: warnaBiruUtama,
                                      size: 17,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  roleAdmin,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: warnaBiruUtama,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  emailAdmin,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: warnaTeksAbu,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Tombol Edit Profil di dalam kartu putih
                          Material(
                            color: const Color(0xFFEFF4FF),
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _editProfil,
                              child: const Padding(
                                padding: EdgeInsets.all(9),
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: warnaBiruUtama,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: warnaGaris),
                      const SizedBox(height: 12),

                      // Baris Status Akun di Bawah Kartu Profil
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF12B76A),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'AKTIF / ON DUTY',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF067647),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            'Akses Penuh • Level 1',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: warnaTeksAbu,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRingkasanMini() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: warnaGaris),
      ),
      child: Row(
        children: [
          _buildKolomStat(
            isLoadingStatistik ? '...' : '$totalDestinasi',
            'Destinasi',
            warnaBiruUtama,
          ),

          Container(width: 1, height: 28, color: warnaGaris),

          _buildKolomStat(
            isLoadingStatistik ? '...' : '$totalUlasan',
            'Ulasan',
            const Color(0xFF6938EF),
          ),
        ],
      ),
    );
  }

  Widget _buildKolomStat(String nilai, String label, Color warnaNilai) {
    return Expanded(
      child: Column(
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: warnaNilai,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: warnaTeksAbu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemMenu({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    Color titleColor = warnaTeksUtama,
    required String subtitle,
    String? badgeText,
    Color? badgeBg,
    Color? badgeColor,
    Color chevronColor = const Color(0xFF98A2B3),
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: warnaTeksAbu),
                  ),
                ],
              ),
            ),
            if (badgeText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded, color: chevronColor, size: 20),
          ],
        ),
      ),
    );
  }
}
