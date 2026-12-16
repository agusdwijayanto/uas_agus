import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/dashboard_page.dart';
import 'pages/login_page.dart';
import 'viewmodels/notifikasi_viewmodel.dart';

// Notifikasi FCM yang masuk saat aplikasi sedang dibuka ditampilkan lewat
// SnackBar; SnackBar butuh ScaffoldMessenger tingkat aplikasi.
final pesanGlobal = GlobalKey<ScaffoldMessengerState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<RemoteMessage>? _langganan;

  @override
  void initState() {
    super.initState();
    _nyalakanNotifikasi();
  }

  Future<void> _nyalakanNotifikasi() async {
    await NotifikasiViewModel.siapkan();
    if (!NotifikasiViewModel.siap) return;
    _langganan = FirebaseMessaging.onMessage.listen((pesan) {
      final teks =
          pesan.notification?.title ??
          pesan.notification?.body ??
          'Pesan baru masuk';
      pesanGlobal.currentState?.showSnackBar(SnackBar(content: Text(teks)));
    });
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sesi tersimpan dibaca saat start: sudah login langsung ke dashboard.
    final sudahLogin = Supabase.instance.client.auth.currentSession != null;
    return MaterialApp(
      title: 'InOutGudang',
      scaffoldMessengerKey: pesanGlobal,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE8EAED)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: sudahLogin ? const DashboardPage() : const LoginPage(),
    );
  }
}
