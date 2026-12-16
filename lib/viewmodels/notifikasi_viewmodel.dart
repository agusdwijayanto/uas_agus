import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Firebase butuh android/app/google-services.json. Selama file itu belum
// ada, semua panggilan Firebase gagal dan itu ditelan di sini supaya
// aplikasi tetap jalan; halaman Profil yang memberi tahu tokennya kosong.
class NotifikasiViewModel {
  static bool _siap = false;

  static bool get siap => _siap;

  static Future<void> siapkan() async {
    try {
      await Firebase.initializeApp();
      await FirebaseMessaging.instance.requestPermission();
      _siap = true;
    } catch (_) {
      _siap = false;
    }
  }

  static Future<String?> token() async {
    if (!_siap) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }
}
