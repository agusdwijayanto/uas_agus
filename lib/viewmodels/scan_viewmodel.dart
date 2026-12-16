import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScanViewModel extends ChangeNotifier {
  SupabaseClient get _db => Supabase.instance.client;

  String? _kode;
  String? _pesan;
  bool _memproses = false;
  bool _selesai = false;

  String? get kode => _kode;
  String? get pesan => _pesan;
  bool get memproses => _memproses;
  bool get selesai => _selesai;

  // Kamera mengirim frame terus-menerus; kode yang sama beruntun diabaikan
  // supaya hasil scan tidak ditimpa berkali-kali per detik.
  void terimaBarcode(String kode) {
    if (kode == _kode) return;
    _kode = kode;
    _pesan = null;
    _selesai = false;
    notifyListeners();
  }

  void reset() {
    _kode = null;
    _pesan = null;
    _selesai = false;
    notifyListeners();
  }

  // Koordinat jadi bukti lokasi keluar. Lokasi mati atau izin ditolak bukan
  // alasan menahan barang, jadi keluar tetap jalan tanpa koordinat dan
  // sebabnya diberitahukan lewat catatan.
  Future<({double? lat, double? lng, String? catatan})> _lokasi() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (
          lat: null,
          lng: null,
          catatan: 'Lokasi HP mati, keluar tanpa koordinat.',
        );
      }
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        return (
          lat: null,
          lng: null,
          catatan: 'Izin lokasi ditolak, keluar tanpa koordinat.',
        );
      }
      // Batas waktu supaya satelit yang tidak kunjung dapat tidak menahan
      // proses keluar barang.
      final posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 10),
        ),
      );
      return (lat: posisi.latitude, lng: posisi.longitude, catatan: null);
    } catch (_) {
      return (lat: null, lng: null, catatan: 'GPS gagal, keluar tanpa koordinat.');
    }
  }

  // Balikannya pesan galat, atau null kalau berhasil.
  Future<String?> keluarkan(String tujuan) async {
    final id = _kode;
    if (id == null) return 'Belum ada kemasan yang discan.';
    _memproses = true;
    _pesan = null;
    notifyListeners();
    try {
      final lokasi = await _lokasi();
      final hasil = await _db.rpc(
        'keluarkan_kemasan',
        params: {
          'p_id': id,
          'p_tujuan': tujuan.trim().isEmpty ? null : tujuan.trim(),
          'p_lat': lokasi.lat,
          'p_lng': lokasi.lng,
        },
      );
      final baris = (hasil as List).first as Map<String, dynamic>;
      _selesai = true;
      _pesan =
          'Keluar ${baris['qty']} pcs. ${lokasi.catatan ?? 'Koordinat tercatat.'}';
      return null;
    } on PostgrestException catch (e) {
      // Kemasan yang sudah keluar atau bukan milik akun ini ditolak di RPC.
      _pesan = 'Ditolak server: ${e.message}';
      return _pesan;
    } catch (e) {
      _pesan = 'Gagal keluar: $e';
      return _pesan;
    } finally {
      _memproses = false;
      notifyListeners();
    }
  }
}
