import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ternatespot/controllers/auth_controller.dart';
import 'package:ternatespot/views/auth/login_page.dart';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key, required this.onGuest});

  final VoidCallback onGuest;

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final konfirmasiController = TextEditingController();
  final authController = AuthController();

  bool passwordVisible = false;
  bool konfirmasiVisible = false;
  bool setuju = false;
  bool loading = false;
  bool googleLoading = false;

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    konfirmasiController.dispose();
    super.dispose();
  }

  // ==========================================
  // LOGO TERNATESPOT
  // Sama dengan logo pada halaman Login
  // ==========================================

  Widget _buildLogo() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 44,
            height: 37,
            child: CustomPaint(painter: TernateLogoPainter()),
          ),
          const SizedBox(width: 5),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'ternate',
                      style: TextStyle(
                        color: Color(0xFF26364D),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: 'Spot',
                      style: TextStyle(
                        color: Color(0xFF0875ED),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'WISATA KOTA TERNATE',
                style: TextStyle(
                  fontSize: 6.5,
                  color: Color(0xFF78869A),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _daftarDenganGoogle() async {
    if (loading || googleLoading) return;

    if (!setuju) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan setujui Syarat & Ketentuan terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => googleLoading = true);

    try {
      await authController.loginWithGoogle();

      // Navigasi ditangani oleh AuthWrapper.
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Pendaftaran Google gagal: $e')));
    } finally {
      if (mounted) {
        setState(() => googleLoading = false);
      }
    }
  }

  // ==========================================
  // TOMBOL GOOGLE
  // Sama dengan tombol pada halaman Login
  // ==========================================
  Widget _buildGoogleButton() {
    return OutlinedButton(
      onPressed: (loading || googleLoading) ? null : _daftarDenganGoogle,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
      child: googleLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('Asset/Image/Google.jpeg', height: 18, width: 18),
                const SizedBox(width: 8),
                const Text(
                  'Google',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
    );
  }
  // ==========================================
  // PROSES DAFTAR AKUN
  // ==========================================

  Future<void> daftarAkun() async {
    if (!_formKey.currentState!.validate()) return;

    if (!setuju) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan setujui Syarat & Ketentuan terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final response = await authController.register(
        namaController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      print("EMAIL YANG DIKIRIM: '${emailController.text}'");

      if (!mounted) return;

      if (response.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Pendaftaran berhasil! Silakan cek email untuk konfirmasi.',
            ),
          ),
        );
      }

      if (response.session == null &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // ==========================================
  // INPUT DECORATION
  // ==========================================

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB8C0CC), fontSize: 13),
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFFB8C0CC)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E9F2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E9F2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF1769E0), width: 1.5),
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FE),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // LOGO TERNATESPOT
                  _buildLogo(),

                  const SizedBox(height: 28),

                  // JUDUL
                  const Text(
                    'Buat Akun Baru',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF171717),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // SUBJUDUL
                  const Text(
                    'Daftar untuk mulai menjelajahi pesona\n'
                    'rempah Kota Ternate',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Color(0xFF9299A6),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ==================================
                  // TAB MASUK / DAFTAR
                  // ==================================
                  Container(
                    height: 42,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2ECFC),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: const Text(
                                'Masuk',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Text(
                              'Daftar Akun',
                              style: TextStyle(
                                color: Color(0xFF1769E0),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ==================================
                  // NAMA LENGKAP
                  // ==================================
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Nama Lengkap',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 7),

                  TextFormField(
                    controller: namaController,
                    textInputAction: TextInputAction.next,
                    decoration: inputDecoration(
                      hint: 'Masukkan nama lengkap anda',
                      icon: Icons.person_outline,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama lengkap wajib diisi';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // ==================================
                  // EMAIL
                  // ==================================
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Email',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 7),

                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.none,
                    autocorrect: false,
                    decoration: inputDecoration(
                      hint: 'nama@email.com',
                      icon: Icons.email_outlined,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email wajib diisi';
                      }

                      if (!value.contains('@')) {
                        return 'Masukkan email yang valid';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // ==================================
                  // KATA SANDI
                  // ==================================
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Kata Sandi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 7),

                  TextFormField(
                    controller: passwordController,
                    obscureText: !passwordVisible,
                    textInputAction: TextInputAction.next,
                    decoration: inputDecoration(
                      hint: 'Minimal 6 karakter',
                      icon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            passwordVisible = !passwordVisible;
                          });
                        },
                        icon: Icon(
                          passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 18,
                          color: const Color(0xFF9AA3B2),
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kata sandi wajib diisi';
                      }

                      if (value.length < 6) {
                        return 'Minimal 6 karakter';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // ==================================
                  // KONFIRMASI KATA SANDI
                  // ==================================
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Konfirmasi Kata Sandi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 7),

                  TextFormField(
                    controller: konfirmasiController,
                    obscureText: !konfirmasiVisible,
                    textInputAction: TextInputAction.done,
                    decoration: inputDecoration(
                      hint: 'Ulangi kata sandi',
                      icon: Icons.verified_user_outlined,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            konfirmasiVisible = !konfirmasiVisible;
                          });
                        },
                        icon: Icon(
                          konfirmasiVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 18,
                          color: const Color(0xFF9AA3B2),
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Konfirmasi kata sandi';
                      }

                      if (value != passwordController.text) {
                        return 'Kata sandi tidak sama';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 10),

                  // ==================================
                  // CHECKBOX PERSETUJUAN
                  // ==================================
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: setuju,
                          onChanged: (value) {
                            setState(() {
                              setuju = value ?? false;
                            });
                          },
                          activeColor: const Color(0xFF1769E0),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF8A919E),
                              height: 1.3,
                            ),
                            children: [
                              TextSpan(text: 'Saya menyetujui '),
                              TextSpan(
                                text: 'Syarat & Ketentuan',
                                style: TextStyle(
                                  color: Color(0xFF1769E0),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(text: ' serta '),
                              TextSpan(
                                text: 'Kebijakan Privasi',
                                style: TextStyle(
                                  color: Color(0xFF1769E0),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(text: ' TernateSpot.'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ================================== 
                  // TOMBOL DAFTAR SEKARANG
                  // ==================================
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: (loading || googleLoading) ? null : daftarAkun,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1769E0),
                        disabledBackgroundColor: Colors.grey.shade400,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Daftar Sekarang',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 17),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================
                  // PEMBATAS GOOGLE
                  // ==================================
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'atau daftar dengan',
                          style: TextStyle(
                            color: Color(0xFFADB3BD),
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // ==================================
                  // TOMBOL GOOGLE
                  // ==================================
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: _buildGoogleButton(),
                  ),

                  const SizedBox(height: 18),

                  // ==================================
                  // LINK LOGIN
                  // ==================================
                  const Text.rich(
                    TextSpan(
                      style: TextStyle(color: Color(0xFF9299A6), fontSize: 11),
                      children: [
                        TextSpan(text: 'Sudah punya akun? '),
                        TextSpan(
                          text: 'Masuk Sekarang',
                          style: TextStyle(
                            color: Color(0xFF1769E0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // ==================================
                  // JELAJAH SEBAGAI TAMU
                  // ==================================
                  TextButton.icon(
                    onPressed: (loading || googleLoading)
                        ? null
                        : widget.onGuest,
                    icon: const Icon(
                      Icons.account_circle_outlined,
                      size: 17,
                      color: Color(0xFF87909E),
                    ),
                    label: const Text(
                      'Jelajah sebagai Tamu',
                      style: TextStyle(color: Color(0xFF87909E), fontSize: 11),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFEAF0F9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
