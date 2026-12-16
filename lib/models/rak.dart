// Master rak. Kolom mengikuti tabel public.rak pada skema.
class Rak {
  final String id;
  final String kode;

  const Rak({required this.id, required this.kode});

  factory Rak.fromMap(Map<String, dynamic> map) =>
      Rak(id: map['id'] as String, kode: map['kode'] as String);
}
