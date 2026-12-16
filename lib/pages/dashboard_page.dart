import 'package:flutter/material.dart';

import '../models/barang.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'barang_page.dart';
import 'login_page.dart';
import 'profil_page.dart';
import 'riwayat_page.dart';
import 'scan_keluar_page.dart';
import 'terima_barang_page.dart';

// Isi menu dashboard. Elemen ketiga null untuk menu Dashboard, karena
// halamannya ya halaman ini sendiri.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const _menu = <(String, IconData, Widget?)>[
    ('Dashboard', Icons.dashboard, null),
    ('Barang', Icons.inventory_2, BarangPage()),
    ('Terima Barang', Icons.move_to_inbox, TerimaBarangPage()),
    ('Scan Keluar', Icons.qr_code_scanner, ScanKeluarPage()),
    ('Riwayat', Icons.history, RiwayatPage()),
    ('Profil', Icons.person, ProfilPage()),
  ];

  final _vm = DashboardViewModel();
  ({
    int barang,
    int kemasan,
    int pcs,
    List<Barang> menipis,
    Map<String, int> pcsPerBarang,
  })?
  _ringkasan;
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final data = await _vm.ringkasan();
      if (mounted) {
        setState(() {
          _ringkasan = data;
          _memuat = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _galat = '$e';
          _memuat = false;
        });
      }
    }
  }

  // Angka ringkasan berubah sesudah halaman lain dipakai, jadi dihitung ulang.
  Future<void> _buka(Widget tujuan) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => tujuan));
    if (mounted) _muat();
  }

  Future<void> _keluar() async {
    await AuthViewModel().logout();
    if (!mounted) return;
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
            onPressed: _keluar,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Masuk sebagai ${AuthViewModel().email ?? '-'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _kartuRingkasan(),
            const SizedBox(height: 20),
            Text('Stok menipis', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _daftarMenipis(),
            const SizedBox(height: 20),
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
                      onTap: tujuan == null ? null : () => _buka(tujuan),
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
      ),
    );
  }

  Widget _kartuRingkasan() {
    if (_memuat) return const Center(child: CircularProgressIndicator());
    if (_galat != null) return Text('Gagal memuat ringkasan: $_galat');
    final r = _ringkasan!;
    return Row(
      children: [
        _angka('Barang', r.barang),
        const SizedBox(width: 8),
        _angka('Kemasan', r.kemasan),
        const SizedBox(width: 8),
        _angka('Pcs', r.pcs),
      ],
    );
  }

  Widget _angka(String label, int nilai) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Text(
                '$nilai',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _daftarMenipis() {
    if (_memuat || _galat != null) return const SizedBox.shrink();
    final menipis = _ringkasan!.menipis;
    if (menipis.isEmpty) return const Text('Semua stok di atas minimum.');
    return Column(
      children: [
        for (final b in menipis)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.warning_amber, color: Colors.orange),
            title: Text('${b.kode} — ${b.nama}'),
            subtitle: Text('Stok minimum ${b.stokMin} pcs'),
            trailing: Text('${_ringkasan!.pcsPerBarang[b.id] ?? 0} pcs'),
          ),
      ],
    );
  }
}
