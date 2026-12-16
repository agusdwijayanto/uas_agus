// Satu baris = satu kemasan fisik. Kolom mengikuti tabel public.kemasan.
class Kemasan {
  final String id;
  final String barangId;
  final int qty;
  final String rakId;
  final String? lot;
  final String status;

  const Kemasan({
    required this.id,
    required this.barangId,
    required this.qty,
    required this.rakId,
    this.lot,
    this.status = 'ada',
  });

  factory Kemasan.fromMap(Map<String, dynamic> map) => Kemasan(
    id: map['id'] as String,
    barangId: map['barang_id'] as String,
    qty: map['qty'] as int,
    rakId: map['rak_id'] as String,
    lot: map['lot'] as String?,
    status: map['status'] as String? ?? 'ada',
  );
}
