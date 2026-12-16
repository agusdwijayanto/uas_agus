import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

// Konfigurasi Supabase: project flutterlab, sama dengan praktikum.
const String supabaseUrl = 'https://abateiobysegtdgklnwi.supabase.co';
const String supabaseAnonKey = 'sb_publishable_cuTjsQsW3gihnDZJOD_FzA_nN253Ezc';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // SDK ini yang menyimpan sesi login di HP, jadi user tidak login ulang
  // setiap aplikasi dibuka.
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const MyApp());
}
