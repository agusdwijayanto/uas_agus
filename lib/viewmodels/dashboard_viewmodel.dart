import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/barang.dart';

class DashboardViewModel {
  SupabaseClient get _db => Supabase.instance.client;

  Future<
    ({
      int barang,
      int kemasan,
      int pcs,
      List<Barang> menipis,
      Map<String, int> pcsPerBarang,
    })
  >
  ringkasan() async {
    final rowsBarang = await _db.from('barang').select().order('kode');
    final rowsStok = await _db.from('stok_per_barang').select();

    var kemasan = 0;
    var pcs = 0;
    final pcsPerBarang = <String, int>{};
    for (final r in rowsStok) {
      final id = r['barang_id'] as String;
      final total = r['total_pcs'] as int;
      kemasan += r['jumlah_kemasan'] as int;
      pcs += total;
      pcsPerBarang[id] = total;
    }

    final barang = rowsBarang.map(Barang.fromMap).toList();
    return (
      barang: barang.length,
      kemasan: kemasan,
      pcs: pcs,
      menipis: menipis(barang, pcsPerBarang),
      pcsPerBarang: pcsPerBarang,
    );
  }

  // stok_per_barang hanya memuat barang yang punya kemasan, jadi barang
  // tanpa kemasan dihitung nol pcs — dan itu justru paling menipis.
  static List<Barang> menipis(List<Barang> barang, Map<String, int> pcsPerBarang) {
    return [
      for (final b in barang)
        if ((pcsPerBarang[b.id] ?? 0) < b.stokMin) b,
    ];
  }
}
