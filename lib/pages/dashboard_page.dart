import 'package:flutter/material.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'login_page.dart';
import 'placeholder_page.dart';
import 'scan_keluar_page.dart';

// Kerangka dashboard: enam menu. Yang belum dikerjakan masih
// menampilkan halaman kosong berisi nama menunya.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _menu = <(String, IconData, Widget?)>[
    ('Dashboard', Icons.dashboard, null),
    ('Barang', Icons.inventory_2, PlaceholderPage(judul: 'Barang')),
    (
      'Terima Barang',
      Icons.move_to_inbox,
      PlaceholderPage(judul: 'Terima Barang'),
    ),
    ('Scan Keluar', Icons.qr_code_scanner, ScanKeluarPage()),
    ('Riwayat', Icons.history, PlaceholderPage(judul: 'Riwayat')),
    ('Profil', Icons.person, PlaceholderPage(judul: 'Profil')),
  ];

  Future<void> _keluar(BuildContext context) async {
    await AuthViewModel().logout();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InOutGudang'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => _keluar(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Masuk sebagai ${AuthViewModel().email ?? '-'}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final (judul, ikon, tujuan) in _menu)
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: tujuan == null
                        ? null // Dashboard: sudah di halaman ini.
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => tujuan),
                          ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(ikon, size: 40, color: Colors.blue),
                        const SizedBox(height: 8),
                        Text(judul, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
