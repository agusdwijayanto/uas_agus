import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/barang.dart';
import '../models/rak.dart';
import '../viewmodels/terima_viewmodel.dart';

// QR label isinya hanya UUID kemasan, bukan isi barangnya.
class TerimaBarangPage extends StatefulWidget {
  const TerimaBarangPage({super.key});

  @override
  State<TerimaBarangPage> createState() => _TerimaBarangPageState();
}

class _TerimaBarangPageState extends State<TerimaBarangPage> {
  final _vm = TerimaViewModel();
  final _qty = TextEditingController();
  final _lot = TextEditingController();
  List<Barang> _barang = [];
  List<Rak> _rak = [];
  Barang? _pilihBarang;
  Rak? _pilihRak;
  bool _memuat = true;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _qty.dispose();
    _lot.dispose();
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
      final barang = await _vm.daftarBarang();
      final rak = await _vm.daftarRak();
      if (mounted) {
        setState(() {
          _barang = barang;
          _rak = rak;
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

  void _ubahPilihBarang(Barang? barang) {
    setState(() {
      _pilihBarang = barang;
      // Qty terisi dari isi_per_kemasan, masih boleh diubah.
      _qty.text = barang == null ? '' : '${barang.isiPerKemasan}';
    });
  }

  Future<void> _tambahRak() async {
    final controller = TextEditingController();
    final kode = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rak baru'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Kode rak'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (kode == null || kode.trim().isEmpty) return;
    try {
      await _vm.tambahRak(kode);
      final rak = await _vm.daftarRak();
      if (!mounted) return;
      setState(() {
        _rak = rak;
        _pilihRak = rak.firstWhere(
          (r) => r.kode == kode.trim(),
          orElse: () => rak.last,
        );
      });
      _pesan('Rak ${kode.trim()} ditambah');
    } catch (e) {
      _pesan('Gagal tambah rak: $e');
    }
  }

  Future<void> _simpan() async {
    final barang = _pilihBarang;
    final rak = _pilihRak;
    final qty = int.tryParse(_qty.text.trim());
    if (barang == null || rak == null) {
      _pesan('Pilih barang dan rak dulu');
      return;
    }
    if (qty == null || qty < 1) {
      _pesan('Qty minimal 1');
      return;
    }
    setState(() => _menyimpan = true);
    try {
      final id = await _vm.terima(
        barangId: barang.id,
        qty: qty,
        rakId: rak.id,
        lot: _lot.text,
      );
      if (!mounted) return;
      setState(() => _menyimpan = false);
      await _tampilLabel(id, barang, qty, rak.kode);
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _pesan('Gagal simpan: $e');
    }
  }

  Future<void> _tampilLabel(
    String id,
    Barang barang,
    int qty,
    String rak,
  ) async {
    // Dialog biasa dengan lebar tetap: AlertDialog menanyakan ukuran isi
    // lebih dulu, dan QR tidak bisa menjawabnya sehingga layarnya gelap.
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: 320,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(data: id, size: 220),
                const SizedBox(height: 12),
                Text(
                  '${barang.kode} — ${barang.nama}',
                  textAlign: TextAlign.center,
                ),
                Text('Qty $qty pcs'),
                Text('Rak $rak'),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terima Barang')),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_galat != null) Text('Gagal memuat: $_galat'),
                DropdownButtonFormField<Barang>(
                  initialValue: _pilihBarang,
                  decoration: const InputDecoration(labelText: 'Barang'),
                  items: [
                    for (final b in _barang)
                      DropdownMenuItem(
                        value: b,
                        child: Text('${b.kode} — ${b.nama}'),
                      ),
                  ],
                  onChanged: _ubahPilihBarang,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Qty (pcs)',
                    helperText: 'Terisi dari isi per kemasan, boleh diubah',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<Rak>(
                        initialValue: _pilihRak,
                        decoration: const InputDecoration(labelText: 'Rak'),
                        items: [
                          for (final r in _rak)
                            DropdownMenuItem(value: r, child: Text(r.kode)),
                        ],
                        onChanged: (r) => setState(() => _pilihRak = r),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Rak baru',
                      onPressed: _tambahRak,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _lot,
                  decoration: const InputDecoration(labelText: 'Lot (opsional)'),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _menyimpan ? null : _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _menyimpan
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : const Text('Simpan dan tampilkan label'),
                ),
              ],
            ),
    );
  }
}
