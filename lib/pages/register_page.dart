import 'package:flutter/material.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'dashboard_page.dart';

// Daftar akun. Kalau konfirmasi email aktif di Supabase, signUp tidak
// memberi sesi, jadi pengguna diminta login sesudah konfirmasi.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _vm = AuthViewModel();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _memproses = false;
  bool _sembunyi = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _pesan(String teks) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _daftar() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _pesan('Email dan password wajib diisi');
      return;
    }
    if (_password.text.length < 6) {
      _pesan('Password minimal 6 karakter');
      return;
    }
    setState(() => _memproses = true);
    final pesan = await _vm.daftar(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _memproses = false);
    if (pesan != null) {
      _pesan(pesan);
      return;
    }
    // Sesi langsung ada: masuk dashboard tanpa login ulang.
    _pesan('Akun dibuat, selamat datang');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: _sembunyi,
            decoration: InputDecoration(
              labelText: 'Password (minimal 6 karakter)',
              suffixIcon: IconButton(
                icon: Icon(
                  _sembunyi ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () => setState(() => _sembunyi = !_sembunyi),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _memproses ? null : _daftar,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _memproses
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : const Text('Daftar dan Masuk'),
          ),
        ],
      ),
    );
  }
}
