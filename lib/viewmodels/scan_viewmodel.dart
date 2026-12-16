import 'package:flutter/foundation.dart';

// ViewModel scan keluar. Irisan 1: baru menyimpan teks hasil scan,
// belum menyentuh database.
class ScanViewModel extends ChangeNotifier {
  String? _hasilScan;

  String? get hasilScan => _hasilScan;

  // Kode yang sama beruntun diabaikan supaya frame kamera tidak
  // menimpa hasil scan berkali-kali per detik.
  void terimaBarcode(String kode) {
    if (kode == _hasilScan) return;
    _hasilScan = kode;
    notifyListeners();
  }

  void reset() {
    _hasilScan = null;
    notifyListeners();
  }
}
