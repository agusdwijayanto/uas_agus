import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/mutasi.dart';

class RiwayatViewModel {
  SupabaseClient get _db => Supabase.instance.client;

  // Kode barang diambil terpisah lalu dipetakan di HP: lebih sederhana
  // daripada menggantungkan diri pada sintaks embed PostgREST.
  Future<List<({Mutasi mutasi, String kodeBarang})>> daftar({
    int batas = 200,
  }) async {
    final rowsMutasi = await _db
        .from('mutasi')
        .select()
        .order('waktu', ascending: false)
        .limit(batas);
    final rowsBarang = await _db.from('barang').select('id, kode');
    final kode = {
      for (final b in rowsBarang) b['id'] as String: b['kode'] as String,
    };
    return [
      for (final r in rowsMutasi)
        (
          mutasi: Mutasi.fromMap(r),
          kodeBarang: kode[r['barang_id']] ?? 'barang terhapus',
        ),
    ];
  }

  // Waktu dari server berbentuk UTC; ditampilkan dalam waktu perangkat.
  static String formatWaktu(DateTime waktu) {
    final w = waktu.toLocal();
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(w.day)}-${dua(w.month)}-${w.year} ${dua(w.hour)}:${dua(w.minute)}';
  }
}
