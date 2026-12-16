import 'package:flutter/material.dart';

import '../models/mutasi.dart';
import '../viewmodels/riwayat_viewmodel.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final _vm = RiwayatViewModel();
  List<({Mutasi mutasi, String kodeBarang})> _data = [];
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
      final data = await _vm.daftar();
      if (mounted) {
        setState(() {
          _data = data;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: _isi(),
      ),
    );
  }

  Widget _isi() {
    if (_memuat) return const Center(child: CircularProgressIndicator());
    if (_galat != null) return Center(child: Text('Gagal memuat: $_galat'));
    if (_data.isEmpty) return const Center(child: Text('Belum ada mutasi.'));
    return ListView.separated(
      itemCount: _data.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final baris = _data[i];
        final masuk = baris.mutasi.tipe == 'masuk';
        return ListTile(
          leading: Icon(
            masuk ? Icons.login : Icons.logout,
            color: masuk ? Colors.green : Colors.red,
          ),
          title: Text('${baris.kodeBarang} · ${baris.mutasi.qty} pcs'),
          subtitle: Text(
            [
              masuk ? 'Masuk' : 'Keluar',
              if (baris.mutasi.tujuan != null) 'Tujuan ${baris.mutasi.tujuan}',
              RiwayatViewModel.formatWaktu(baris.mutasi.waktu),
            ].join(' · '),
          ),
        );
      },
    );
  }
}
