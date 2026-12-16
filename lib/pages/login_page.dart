import 'package:flutter/material.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'dashboard_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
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

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _pesan('Email dan password wajib diisi');
      return;
    }
    setState(() => _memproses = true);
    final error = await _vm.login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _memproses = false);
    if (error != null) {
      _pesan(error);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('InOutGudang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          const Icon(Icons.warehouse, size: 72, color: Colors.blue),
          const SizedBox(height: 8),
          const Center(child: Text('Masuk untuk mulai mengelola stok')),
          const SizedBox(height: 24),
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
              labelText: 'Password',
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
            onPressed: _memproses ? null : _login,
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
                : const Text('Login'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _memproses
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Daftar Akun Baru'),
          ),
        ],
      ),
    );
  }
}
