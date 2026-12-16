// Jejak pergerakan barang. Kolom mengikuti tabel public.mutasi.
class Mutasi {
  final String id;
  final String kemasanId;
  final String barangId;
  final String tipe; // 'masuk' atau 'keluar'
  final int qty;
  final String? tujuan;
  final DateTime waktu;

  const Mutasi({
    required this.id,
    required this.kemasanId,
    required this.barangId,
    required this.tipe,
    required this.qty,
    required this.waktu,
    this.tujuan,
  });

  factory Mutasi.fromMap(Map<String, dynamic> map) => Mutasi(
    id: map['id'] as String,
    kemasanId: map['kemasan_id'] as String,
    barangId: map['barang_id'] as String,
    tipe: map['tipe'] as String,
    qty: map['qty'] as int,
    tujuan: map['tujuan'] as String?,
    waktu: DateTime.parse(map['waktu'] as String),
  );
}
