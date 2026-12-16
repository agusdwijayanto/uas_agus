import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/barang.dart';
import '../viewmodels/barang_viewmodel.dart';

// Form tambah/ubah barang. Foto opsional, sumbernya kamera atau galeri.
class BarangFormPage extends StatefulWidget {
  final Barang? barang;

  const BarangFormPage({super.key, this.barang});

  @override
  State<BarangFormPage> createState() => _BarangFormPageState();
}

class _BarangFormPageState extends State<BarangFormPage> {
  final _vm = BarangViewModel();
  final _kode = TextEditingController();
  final _nama = TextEditingController();
  final _isi = TextEditingController(text: '1');
  final _stokMin = TextEditingController(text: '0');
  File? _foto;
  bool _menyimpan = false;

  bool get _baru => widget.barang == null;

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    if (b != null) {
      _kode.text = b.kode;
      _nama.text = b.nama;
      _isi.text = '${b.isiPerKemasan}';
      _stokMin.text = '${b.stokMin}';
    }
  }

  @override
  void dispose() {
    _kode.dispose();
    _nama.dispose();
    _isi.dispose();
    _stokMin.dispose();
    super.dispose();
  }

  void _pesan(String teks) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _pilihFoto(ImageSource sumber) async {
    try {
      final xfile = await ImagePicker().pickImage(
        source: sumber,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (xfile != null && mounted) setState(() => _foto = File(xfile.path));
    } catch (e) {
      _pesan('Gagal ambil foto: $e');
    }
  }

  Future<void> _kirim() async {
    final kode = _kode.text.trim();
    final nama = _nama.text.trim();
    final isi = int.tryParse(_isi.text.trim());
    final stokMin = int.tryParse(_stokMin.text.trim());
    if (kode.isEmpty || nama.isEmpty) {
      _pesan('Kode dan nama wajib diisi');
      return;
    }
    if (isi == null || isi < 1) {
      _pesan('Isi per kemasan minimal 1');
      return;
    }
    if (stokMin == null || stokMin < 0) {
      _pesan('Stok minimum tidak boleh negatif');
      return;
    }
    setState(() => _menyimpan = true);
    try {
      final b = widget.barang;
      if (b == null) {
        await _vm.tambah(
          kode: kode,
          nama: nama,
          isiPerKemasan: isi,
          stokMin: stokMin,
          foto: _foto,
        );
      } else {
        await _vm.ubah(
          id: b.id,
          kode: kode,
          nama: nama,
          isiPerKemasan: isi,
          stokMin: stokMin,
          foto: _foto,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        _pesan('Gagal simpan: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_baru ? 'Tambah Barang' : 'Ubah Barang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _kode,
            decoration: const InputDecoration(
              labelText: 'Kode barang',
              hintText: 'contoh: TSAT 4X12 MC3',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama barang'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _isi,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Isi per kemasan (pcs)'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _stokMin,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stok minimum (pcs)'),
          ),
          const SizedBox(height: 24),
          _previewFoto(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pilihFoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pilihFoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _menyimpan ? null : _kirim,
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
                : const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _previewFoto() {
    final url = widget.barang?.fotoUrl;
    final Widget isi;
    if (_foto != null) {
      isi = Image.file(_foto!, height: 160, fit: BoxFit.cover);
    } else if (url != null) {
      isi = Image.network(url, height: 160, fit: BoxFit.cover);
    } else {
      isi = const Center(child: Icon(Icons.image, size: 48));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 160,
        width: double.infinity,
        color: const Color(0xFFF0F1F4),
        child: isi,
      ),
    );
  }
}
