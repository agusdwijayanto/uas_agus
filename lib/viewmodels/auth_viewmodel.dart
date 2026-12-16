import 'package:supabase_flutter/supabase_flutter.dart';

// ViewModel login. Halaman hanya mengurus tampilan, urusan auth ada di sini.
class AuthViewModel {
  final _supabase = Supabase.instance.client;

  bool get sudahLogin => _supabase.auth.currentSession != null;

  String? get email => _supabase.auth.currentUser?.email;

  // Balikannya pesan error, atau null kalau login berhasil.
  Future<String?> login(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on AuthException catch (e) {
      return 'Login gagal: ${e.message}';
    } catch (e) {
      return 'Tidak bisa terhubung ke server: $e';
    }
  }

  // Balikannya pesan error, atau null kalau berhasil.
  // Kalau konfirmasi email diaktifkan di Supabase, signUp tidak
  // menghasilkan sesi; itu dilaporkan sebagai pesan, bukan error.
  Future<String?> daftar(String email, String password) async {
    try {
      final hasil = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
      );
      if (hasil.session == null) {
        return 'Akun dibuat. Cek email untuk konfirmasi, lalu login.';
      }
      return null;
    } on AuthException catch (e) {
      return 'Daftar gagal: ${e.message}';
    } catch (e) {
      return 'Tidak bisa terhubung ke server: $e';
    }
  }

  Future<void> logout() => _supabase.auth.signOut();
}
