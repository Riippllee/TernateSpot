
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
<<<<<<< HEAD
import 'package:ternatespot/views/auth/splash_page.dart';
=======

import 'views/auth/auth_wrapper.dart';
>>>>>>> c9c05da88f5b65168c929ffdbc2f7afa33942faf

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase.
  await Supabase.initialize(
    url: 'https://ciarqtbkgdmupfiuuvab.supabase.co',
    publishableKey: 'sb_publishable_xh9OxC4GQLHuhv46L8MjQQ_5TeP1IG_',
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
<<<<<<< HEAD
      home: SplashPage(), // Menampilkan LoginPage di emulator
=======
      title: 'TernateSpot',
      home: AuthWrapper(),
>>>>>>> c9c05da88f5b65168c929ffdbc2f7afa33942faf
    );
  }
}
