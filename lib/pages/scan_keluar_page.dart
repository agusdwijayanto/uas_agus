import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../viewmodels/scan_viewmodel.dart';

class ScanKeluarPage extends StatefulWidget {
  const ScanKeluarPage({super.key});

  @override
  State<ScanKeluarPage> createState() => _ScanKeluarPageState();
}

class _ScanKeluarPageState extends State<ScanKeluarPage> {
  final _vm = ScanViewModel();
  final _kamera = MobileScannerController();
  final _tujuan = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _kamera.dispose();
    _tujuan.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _terdeteksi(BarcodeCapture hasil) {
    if (hasil.barcodes.isEmpty) return;
    final kode = hasil.barcodes.first.rawValue;
    if (kode == null || kode.isEmpty) return;
    _vm.terimaBarcode(kode);
  }

  Future<void> _keluar() async {
    final galat = await _vm.keluarkan(_tujuan.text);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(galat ?? _vm.pesan ?? 'Selesai')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Keluar')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(controller: _kamera, onDetect: _terdeteksi),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kemasan hasil scan:'),
                const SizedBox(height: 4),
                Text(
                  _vm.kode ?? '(belum ada)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tujuan,
                  decoration: const InputDecoration(
                    labelText: 'Tujuan (opsional)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _vm.memproses ? null : _keluar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _vm.memproses
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Keluar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: _vm.memproses ? null : _vm.reset,
                      child: const Text('Scan lagi'),
                    ),
                  ],
                ),
                if (_vm.pesan != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _vm.pesan!,
                    style: TextStyle(
                      color: _vm.selesai ? Colors.green.shade700 : Colors.red,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
