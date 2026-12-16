import 'package:flutter/material.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/notifikasi_viewmodel.dart';
import 'login_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _auth = AuthViewModel();
  String? _token;
  bool _memuatToken = true;

  @override
  void initState() {
    super.initState();
    _ambilToken();
  }

  Future<void> _ambilToken() async {
    final token = await NotifikasiViewModel.token();
    if (mounted) {
      setState(() {
        _token = token;
        _memuatToken = false;
      });
    }
  }

  Future<void> _keluar() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.account_circle, size: 72, color: Colors.blue),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _auth.email ?? '-',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 24),
          const Text('Token FCM'),
          const SizedBox(height: 4),
          if (_memuatToken)
            const LinearProgressIndicator()
          else
            SelectableText(
              _token ??
                  'Belum ada. Firebase butuh android/app/google-services.json.',
              style: const TextStyle(fontSize: 13),
            ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _keluar,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
