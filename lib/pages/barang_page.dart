import 'package:flutter/material.dart';

import '../models/barang.dart';
import '../viewmodels/barang_viewmodel.dart';
import 'barang_detail_page.dart';
import 'barang_form_page.dart';

class BarangPage extends StatefulWidget {
  const BarangPage({super.key});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final _vm = BarangViewModel();
  final _cari = TextEditingController();
  List<Barang> _semua = [];
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _cari.addListener(() => setState(() {}));
    _muat();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _pesan(String teks) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final data = await _vm.daftar();
      if (mounted) {
        setState(() {
          _semua = data;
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

  Future<void> _bukaForm([Barang? barang]) async {
    final pesan = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => BarangFormPage(barang: barang)),
    );
    if (pesan == null) return;
    _pesan(pesan);
    _muat();
  }

  Future<void> _hapus(Barang barang) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus ${barang.kode}?'),
        content: const Text(
          'Barang yang masih punya kemasan ditolak database, jadi hapus '
          'kemasannya dulu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    try {
      await _vm.hapus(barang.id);
      _pesan('Barang ${barang.kode} dihapus');
      _muat();
    } catch (e) {
      _pesan('Gagal hapus: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = BarangViewModel.cari(_semua, _cari.text);
    return Scaffold(
      appBar: AppBar(title: const Text('Barang')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _cari,
              decoration: const InputDecoration(
                labelText: 'Cari kode atau nama',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(child: _isi(data)),
        ],
      ),
    );
  }

  Widget _isi(List<Barang> data) {
    if (_memuat) return const Center(child: CircularProgressIndicator());
    if (_galat != null) return Center(child: Text('Gagal memuat: $_galat'));
    if (data.isEmpty) {
      return const Center(child: Text('Belum ada barang. Tekan + untuk menambah.'));
    }
    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (context, i) {
        final barang = data[i];
        return ListTile(
          leading: _foto(barang),
          title: Text('${barang.kode} — ${barang.nama}'),
          subtitle: Text(
            'Isi/kemasan ${barang.isiPerKemasan} · stok min ${barang.stokMin}',
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BarangDetailPage(barang: barang),
            ),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (pilih) => pilih == 'ubah' ? _bukaForm(barang) : _hapus(barang),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'ubah', child: Text('Ubah')),
              PopupMenuItem(value: 'hapus', child: Text('Hapus')),
            ],
          ),
        );
      },
    );
  }

  Widget _foto(Barang barang) {
    final url = barang.fotoUrl;
    if (url == null) {
      return const CircleAvatar(child: Icon(Icons.inventory_2));
    }
    return CircleAvatar(backgroundImage: NetworkImage(url));
  }
}
