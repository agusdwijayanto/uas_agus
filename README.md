# InOutGudang

Aplikasi pergudangan untuk scan barang masuk dan keluar. Dibuat untuk UAS
Mobile Programming: Flutter dengan pola MVVM, backend Supabase.

Satu kemasan fisik = satu baris data dengan UUID sendiri. Label QR yang
dicetak berisi UUID itu saja, jadi satu QR hanya bisa keluar satu kali dan
scan dobel tidak mungkin mengubah stok dua kali.

## Fitur

- **Masuk dan daftar akun** — email dan kata sandi lewat Supabase Auth, sesi
  tersimpan di HP sehingga tidak perlu login ulang.
- **Dashboard** — jumlah barang, jumlah kemasan yang masih ada, total pcs,
  dan daftar barang yang stoknya di bawah stok minimum.
- **Barang** — daftar master barang, cari berdasarkan kode atau nama, tambah,
  ubah, hapus, foto dari kamera atau galeri.
- **Detail barang** — stok total dan stok per rak dari view `stok_per_barang`
  dan `stok_per_rak`.
- **Terima barang** — pilih barang (qty terisi otomatis dari isi per kemasan),
  pilih rak atau tambah rak baru, lot opsional. Disimpan lewat RPC
  `terima_kemasan`, lalu label QR ditampilkan untuk ditempel di kemasan.
- **Scan keluar** — kamera membaca QR, RPC `keluarkan_kemasan` menandai
  kemasan keluar dan mencatat tujuan serta koordinat GPS. Lokasi mati atau
  izin ditolak tetap boleh keluar, hanya tanpa koordinat.
- **Riwayat** — semua mutasi masuk dan keluar, terbaru di atas.
- **Profil** — email akun yang sedang masuk, token FCM perangkat, tombol keluar.
- **Notifikasi** — Firebase Cloud Messaging; pesan yang masuk saat aplikasi
  sedang dibuka langsung ditampilkan di layar.

## Cara menjalankan

1. Pasang Flutter (stable) dan Android SDK.
2. Siapkan project Supabase, lalu jalankan skema database di SQL Editor
   project tersebut: tabel `barang`, `rak`, `kemasan`, `mutasi`, view
   `stok_per_barang` dan `stok_per_rak`, RPC `terima_kemasan` dan
   `keluarkan_kemasan`, serta bucket `foto-barang`.
3. Isi `supabaseUrl` dan kunci publik Supabase di `lib/main.dart`, dan taruh
   `google-services.json` dari project Firebase di `android/app/`.
4. Jalankan:

```bash
flutter pub get
flutter run
```

Pemeriksaan tanpa perangkat:

```bash
flutter analyze
flutter test
```

## Akun demo

- Email: `demo@inoutgudang.app`
- Kata sandi: `InOutGudang#2026`

Akun itu bisa langsung dipakai mencoba seluruh alur: tambah barang, terima
barang sampai label QR muncul, lalu scan QR tersebut di menu Scan Keluar.

## Struktur

```
lib/
  models/      model tabel: barang, rak, kemasan, mutasi
  viewmodels/  logika per layar: auth, barang, terima, scan, riwayat, dashboard
  pages/       layar: login, daftar, dashboard, barang, terima, scan, riwayat, profil
tool/          skrip pembuat mockup dan ikon aplikasi
docs/mockup/   wireframe tiap halaman untuk laporan
```
