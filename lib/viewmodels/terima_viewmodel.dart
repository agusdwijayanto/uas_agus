import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/barang.dart';
import '../models/rak.dart';

// ViewModel menu Terima Barang: master barang, master rak, dan RPC
// terima_kemasan.
class TerimaViewModel {
  final _db = Supabase.instance.client;

  String get _uid => _db.auth.currentUser!.id;

  Future<List<Barang>> daftarBarang() async {
    final rows = await _db.from('barang').select().order('kode');
    return rows.map(Barang.fromMap).toList();
  }

  Future<List<Rak>> daftarRak() async {
    final rows = await _db.from('rak').select().order('kode');
    return rows.map(Rak.fromMap).toList();
  }

  Future<void> tambahRak(String kode) async {
    await _db.from('rak').insert({'user_id': _uid, 'kode': kode.trim()});
  }

  // UUID dibuat di HP: QR label isinya id ini, dan RPC-nya menolak id
  // kembar sehingga tombol dobel tidak membuat kemasan dobel.
  Future<String> terima({
    required String barangId,
    required int qty,
    required String rakId,
    String? lot,
  }) async {
    final id = const Uuid().v4();
    await _db.rpc(
      'terima_kemasan',
      params: {
        'p_id': id,
        'p_barang_id': barangId,
        'p_qty': qty,
        'p_rak_id': rakId,
        'p_lot': (lot == null || lot.trim().isEmpty) ? null : lot.trim(),
      },
    );
    return id;
  }
}
