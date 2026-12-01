import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ternatespot/views/auth/login_page.dart';
import 'package:ternatespot/services/destinasi_service.dart';

class KeamananPasswordAdminPage extends StatefulWidget {
  const KeamananPasswordAdminPage({super.key});

  @override
  State<KeamananPasswordAdminPage> createState() =>
      _KeamananPasswordAdminPageState();
}

class _KeamananPasswordAdminPageState extends State<KeamananPasswordAdminPage> {
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  // Controller ubah email.
  final _emailCtrl = TextEditingController();
  final _emailPasswordCtrl = TextEditingController();

  String? _currentEmail;

  bool _hideEmailPassword = true;
  bool _isUpdatingEmail = false;

  bool _hideOld = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final user = Supabase.instance.client.auth.currentUser;
    _currentEmail = user?.email;
  }

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    _emailCtrl.dispose();
    _emailPasswordCtrl.dispose();

    super.dispose();
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _simpan() async {
    if (_isSaving) return;

    final passwordLama = _oldCtrl.text.trim();
    final passwordBaru = _newCtrl.text;
    final konfirmasi = _confirmCtrl.text;

    if (passwordLama.isEmpty || passwordBaru.isEmpty || konfirmasi.isEmpty) {
      _tampilkanPesan('Harap isi semua kolom password.');
      return;
    }

    if (passwordBaru.length < 8) {
      _tampilkanPesan('Password baru minimal 8 karakter.');
      return;
    }

    if (passwordBaru != konfirmasi) {
      _tampilkanPesan('Konfirmasi password baru tidak cocok.');
      return;
    }

    if (passwordLama == passwordBaru) {
      _tampilkanPesan('Password baru harus berbeda dari password lama.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null || user.email == null) {
        throw Exception('Sesi administrator tidak ditemukan.');
      }

      // 1. Verifikasi password lama.
      await supabase.auth.signInWithPassword(
        email: user.email!,
        password: passwordLama,
      );

      // 2. Perbarui password di Supabase Auth.
      await supabase.auth.updateUser(UserAttributes(password: passwordBaru));

      if (!mounted) return;

      _oldCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();

      _tampilkanPesan('Password administrator berhasil diperbarui.');
    } on AuthException catch (e) {
      if (!mounted) return;

      _tampilkanPesan('Gagal memperbarui password: ${e.message}');
    } catch (e) {
      if (!mounted) return;

      _tampilkanPesan('Terjadi kesalahan saat memperbarui password.');

      debugPrint('ERROR UPDATE PASSWORD: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _ubahEmail() async {
    if (_isUpdatingEmail) return;

    final emailBaru = _emailCtrl.text.trim();
    final password = _emailPasswordCtrl.text;

    if (emailBaru.isEmpty || password.isEmpty) {
      _tampilkanPesan('Email baru dan password wajib diisi.');
      return;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(emailBaru)) {
      _tampilkanPesan('Format email tidak valid.');
      return;
    }

    if (emailBaru.toLowerCase() == (_currentEmail ?? '').toLowerCase()) {
      _tampilkanPesan('Email baru sama dengan email saat ini.');
      return;
    }

    setState(() => _isUpdatingEmail = true);
    String tahap = 'Memulai proses';
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      debugPrint('EMAIL AUTH: ${user?.email}');
      debugPrint('EMAIL BARU: $emailBaru');
      debugPrint('USER ID: ${user?.id}');
      if (user == null || user.email == null) {
        throw Exception('Sesi administrator tidak ditemukan.');
      }

      tahap = 'Verifikasi password lama';

      debugPrint('EMAIL AUTH: [${user.email}]');
      debugPrint('EMAIL BARU: [$emailBaru]');
      debugPrint('USER ID: ${user.id}');

      await supabase.auth.signInWithPassword(
        email: user.email!,
        password: password,
      );

      debugPrint('PASSWORD BERHASIL DIVERIFIKASI');
      debugPrint('MULAI UPDATE EMAIL');
      // Meminta Supabase mengubah email.
      tahap = 'Mengirim permintaan perubahan email';

      final hasil = await supabase.auth.updateUser(
        UserAttributes(email: emailBaru),
      );

      debugPrint('UPDATE EMAIL BERHASIL');
      debugPrint('USER SETELAH UPDATE: ${hasil.user?.email}');

      if (!mounted) return;

      _emailPasswordCtrl.clear();

      _tampilkanPesan(
        'Permintaan perubahan email berhasil. '
        'Silakan periksa email untuk melakukan konfirmasi.',
      );
    } on AuthException catch (e) {
      debugPrint('TAHAP GAGAL: $tahap');
      debugPrint('AUTH ERROR: ${e.message}');
      debugPrint('AUTH STATUS: ${e.statusCode}');
      debugPrint('AUTH CODE: ${e.code}');

      if (!mounted) return;

      _tampilkanPesan('Gagal pada tahap: $tahap. ${e.message}');
    } catch (e) {
      if (!mounted) return;

      debugPrint('ERROR UPDATE EMAIL: $e');
      _tampilkanPesan('Terjadi kesalahan saat mengubah email.');
    } finally {
      if (mounted) {
        setState(() => _isUpdatingEmail = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 165,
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
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Keamanan & Password',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Kelola proteksi akun administrator',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFDBEAFE),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 118, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            const SizedBox(height: 22),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                'UBAH EMAIL ADMINISTRATOR',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Email Saat Ini',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),

                    const SizedBox(height: 6),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.email_outlined,
                            color: Color(0xFF64748B),
                            size: 19,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _currentEmail ?? 'Email tidak tersedia',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      style: const TextStyle(fontSize: 13.5),
                      decoration: InputDecoration(
                        labelText: 'Email Baru',
                        labelStyle: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          size: 19,
                          color: Color(0xFF64748B),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2563EB),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _emailPasswordCtrl,
                      obscureText: _hideEmailPassword,
                      style: const TextStyle(fontSize: 13.5),
                      decoration: InputDecoration(
                        labelText: 'Password Saat Ini',
                        labelStyle: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          size: 19,
                          color: Color(0xFF64748B),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hideEmailPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 19,
                            color: const Color(0xFF64748B),
                          ),
                          onPressed: () {
                            setState(() {
                              _hideEmailPassword = !_hideEmailPassword;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2563EB),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Email baru harus dikonfirmasi melalui email verifikasi '
                      'yang dikirim oleh Supabase.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _isUpdatingEmail ? null : _ubahEmail,
                        icon: const Icon(Icons.mark_email_read_outlined),
                        label: Text(
                          _isUpdatingEmail ? 'Memproses...' : 'Perbarui Email',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                'UBAH KATA SANDI',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _inputSandi(
                      _oldCtrl,
                      'Password Saat Ini',
                      _hideOld,
                      () => setState(() => _hideOld = !_hideOld),
                    ),
                    const SizedBox(height: 12),
                    _inputSandi(
                      _newCtrl,
                      'Password Baru',
                      _hideNew,
                      () => setState(() => _hideNew = !_hideNew),
                    ),
                    const SizedBox(height: 12),
                    _inputSandi(
                      _confirmCtrl,
                      'Konfirmasi Password Baru',
                      _hideConfirm,
                      () => setState(() => _hideConfirm = !_hideConfirm),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 14,
                          color: Color(0xFF64748B),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Gunakan minimal 8 karakter dengan kombinasi huruf & angka.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _simpan,
                        icon: const Icon(Icons.lock_reset_rounded, size: 20),
                        label: Text(
                          _isSaving ? 'Memproses...' : 'Perbarui Password',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                'PERANGKAT & SESI AKTIF',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.smartphone_rounded,
                        color: Color(0xFF2563EB),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pixel 5 • Android Emulator',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Ternate, Maluku Utara • Aktif sekarang',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Utama',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _inputSandi(
    TextEditingController ctrl,
    String label,
    bool hide,
    VoidCallback onTapEye,
  ) {
    return TextField(
      controller: ctrl,
      obscureText: hide,
      style: const TextStyle(fontSize: 13.5),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          size: 19,
          color: Color(0xFF64748B),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 19,
            color: const Color(0xFF64748B),
          ),
          onPressed: onTapEye,
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
        ),
      ),
    );
  }
}
