import 'package:flutter/material.dart';

import '../models/barang.dart';
import '../viewmodels/barang_viewmodel.dart';

// Detail barang: stok total dan stok per rak dari view Supabase.
class BarangDetailPage extends StatefulWidget {
  final Barang barang;

  const BarangDetailPage({super.key, required this.barang});

  @override
  State<BarangDetailPage> createState() => _BarangDetailPageState();
}

class _BarangDetailPageState extends State<BarangDetailPage> {
  final _vm = BarangViewModel();
  ({int kemasan, int pcs})? _total;
  List<({String kode, int kemasan, int pcs})> _perRak = [];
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
      final total = await _vm.stok(widget.barang.id);
      final perRak = await _vm.stokPerRak(widget.barang.id);
      if (mounted) {
        setState(() {
          _total = total;
          _perRak = perRak;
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
    final b = widget.barang;
    return Scaffold(
      appBar: AppBar(title: Text(b.kode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (b.fotoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(b.fotoUrl!, height: 180, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          Text(b.nama, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Isi per kemasan ${b.isiPerKemasan} pcs · stok min ${b.stokMin} pcs'),
          const SizedBox(height: 20),
          if (_memuat)
            const Center(child: CircularProgressIndicator())
          else if (_galat != null)
            Text('Gagal memuat stok: $_galat')
          else ...[
            _kartuTotal(),
            const SizedBox(height: 16),
            Text('Stok per rak', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_perRak.isEmpty)
              const Text('Belum ada kemasan di rak mana pun.')
            else
              for (final r in _perRak)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.shelves),
                  title: Text(r.kode),
                  subtitle: Text('${r.kemasan} kemasan'),
                  trailing: Text('${r.pcs} pcs'),
                ),
          ],
        ],
      ),
    );
  }

  Widget _kartuTotal() {
    final total = _total ?? (kemasan: 0, pcs: 0);
    final kurang = total.pcs < widget.barang.stokMin;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Stok total'),
            const SizedBox(height: 4),
            Text(
              '${total.kemasan} kemasan · ${total.pcs} pcs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (kurang)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Di bawah stok minimum',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
