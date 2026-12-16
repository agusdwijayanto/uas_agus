// Master barang. Kolom mengikuti tabel public.barang pada skema.
class Barang {
  final String id;
  final String kode;
  final String nama;
  final int isiPerKemasan;
  final int stokMin;
  final String? fotoUrl;

  const Barang({
    required this.id,
    required this.kode,
    required this.nama,
    this.isiPerKemasan = 1,
    this.stokMin = 0,
    this.fotoUrl,
  });

  factory Barang.fromMap(Map<String, dynamic> map) => Barang(
    id: map['id'] as String,
    kode: map['kode'] as String,
    nama: map['nama'] as String,
    isiPerKemasan: map['isi_per_kemasan'] as int? ?? 1,
    stokMin: map['stok_min'] as int? ?? 0,
    fotoUrl: map['foto_url'] as String?,
  );
}
