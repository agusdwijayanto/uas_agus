import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/barang.dart';

// ViewModel menu Barang: master barang, foto, dan stok dari view.
class BarangViewModel {
  final _db = Supabase.instance.client;

  String get _uid => _db.auth.currentUser!.id;

  Future<List<Barang>> daftar() async {
    final rows = await _db.from('barang').select().order('kode');
    return rows.map(Barang.fromMap).toList();
  }

  // Pencarian di sisi HP, murni fungsi supaya bisa diuji tanpa Supabase.
  // Data master biasanya sedikit, jadi tidak perlu bolak-balik ke server
  // untuk tiap ketikan.
  static List<Barang> cari(List<Barang> semua, String kata) {
    final k = kata.trim().toLowerCase();
    if (k.isEmpty) return semua;
    return semua
        .where(
          (b) =>
              b.kode.toLowerCase().contains(k) ||
              b.nama.toLowerCase().contains(k),
        )
        .toList();
  }

  Future<void> tambah({
    required String kode,
    required String nama,
    required int isiPerKemasan,
    required int stokMin,
    File? foto,
  }) async {
    final fotoUrl = foto == null ? null : await _unggahFoto(foto);
    await _db.from('barang').insert({
      'user_id': _uid,
      'kode': kode,
      'nama': nama,
      'isi_per_kemasan': isiPerKemasan,
      'stok_min': stokMin,
      'foto_url': ?fotoUrl,
    });
  }

  Future<void> ubah({
    required String id,
    required String kode,
    required String nama,
    required int isiPerKemasan,
    required int stokMin,
    File? foto,
  }) async {
    final fotoUrl = foto == null ? null : await _unggahFoto(foto);
    await _db
        .from('barang')
        .update({
          'kode': kode,
          'nama': nama,
          'isi_per_kemasan': isiPerKemasan,
          'stok_min': stokMin,
          'foto_url': ?fotoUrl,
        })
        .eq('id', id);
  }

  // Barang yang sudah punya kemasan ditolak database (on delete restrict);
  // pesan aslinya diteruskan supaya Tuanku tahu sebabnya.
  Future<void> hapus(String id) => _db.from('barang').delete().eq('id', id);

  // Foto disimpan di <user_id>/<uuid>.<ext> pada bucket publik foto-barang.
  Future<String> _unggahFoto(File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final path = '$_uid/${const Uuid().v4()}.$ext';
    final bucket = _db.storage.from('foto-barang');
    await bucket.upload(path, file);
    return bucket.getPublicUrl(path);
  }

  Future<({int kemasan, int pcs})> stok(String barangId) async {
    final rows = await _db
        .from('stok_per_barang')
        .select()
        .eq('barang_id', barangId);
    if (rows.isEmpty) return (kemasan: 0, pcs: 0);
    return (
      kemasan: rows.first['jumlah_kemasan'] as int,
      pcs: rows.first['total_pcs'] as int,
    );
  }

  Future<List<({String kode, int kemasan, int pcs})>> stokPerRak(
    String barangId,
  ) async {
    final rows = await _db
        .from('stok_per_rak')
        .select()
        .eq('barang_id', barangId);
    final rak = await _db.from('rak').select();
    final kodeRak = {
      for (final r in rak) r['id'] as String: r['kode'] as String,
    };
    return [
      for (final r in rows)
        (
          kode: kodeRak[r['rak_id']] ?? '-',
          kemasan: r['jumlah_kemasan'] as int,
          pcs: r['total_pcs'] as int,
        ),
    ];
  }
}
