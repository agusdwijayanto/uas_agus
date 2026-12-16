import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../viewmodels/scan_viewmodel.dart';

// Irisan 1: kamera scanner hidup, hasil scan baru ditampilkan sebagai
// teks. Penyambungan ke database menyusul.
class ScanKeluarPage extends StatefulWidget {
  const ScanKeluarPage({super.key});

  @override
  State<ScanKeluarPage> createState() => _ScanKeluarPageState();
}

class _ScanKeluarPageState extends State<ScanKeluarPage> {
  final _vm = ScanViewModel();
  final _kamera = MobileScannerController();

  @override
  void initState() {
    super.initState();
    _vm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _kamera.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _terdeteksi(BarcodeCapture hasil) {
    if (hasil.barcodes.isEmpty) return;
    final kode = hasil.barcodes.first.rawValue;
    if (kode == null || kode.isEmpty) return;
    _vm.terimaBarcode(kode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Keluar')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _kamera,
              onDetect: _terdeteksi,
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hasil scan:'),
                const SizedBox(height: 4),
                Text(
                  _vm.hasilScan ?? '(belum ada)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _vm.reset,
                  child: const Text('Scan lagi'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
