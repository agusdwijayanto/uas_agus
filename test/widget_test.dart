import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uas_agus/models/barang.dart';
import 'package:uas_agus/pages/placeholder_page.dart';
import 'package:uas_agus/viewmodels/barang_viewmodel.dart';
import 'package:uas_agus/viewmodels/scan_viewmodel.dart';

void main() {
  test('ScanViewModel menyimpan hasil scan', () {
    final vm = ScanViewModel();
    expect(vm.hasilScan, isNull);
    vm.terimaBarcode('KEMASAN-1');
    expect(vm.hasilScan, 'KEMASAN-1');
    vm.reset();
    expect(vm.hasilScan, isNull);
  });

  test('Barang.fromMap membaca kolom skema', () {
    final b = Barang.fromMap({
      'id': 'x',
      'kode': 'TSAT 4X12 MC3',
      'nama': 'Pipa Besi',
      'isi_per_kemasan': 12,
      'stok_min': 5,
      'foto_url': null,
    });
    expect(b.kode, 'TSAT 4X12 MC3');
    expect(b.isiPerKemasan, 12);
    expect(b.stokMin, 5);
    expect(b.fotoUrl, isNull);
  });

  test('pencarian barang cocok di kode dan nama, abaikan huruf besar', () {
    const pipa = Barang(id: '1', kode: 'TSAT 4X12 MC3', nama: 'Pipa Besi');
    const baut = Barang(id: '2', kode: 'BAUT-8', nama: 'Baut 8mm');
    final semua = [pipa, baut];

    expect(BarangViewModel.cari(semua, '').length, 2);
    expect(BarangViewModel.cari(semua, '  ').length, 2);
    expect(BarangViewModel.cari(semua, 'tsat'), [pipa]);
    expect(BarangViewModel.cari(semua, 'BAUT').single.kode, 'BAUT-8');
    expect(BarangViewModel.cari(semua, 'baut 8mm'), [baut]);
    expect(BarangViewModel.cari(semua, 'tidak ada'), isEmpty);
  });

  testWidgets('PlaceholderPage menampilkan nama menu', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PlaceholderPage(judul: 'Riwayat')),
    );
    // Sekali di judul AppBar, sekali di badan halaman.
    expect(find.text('Riwayat'), findsNWidgets(2));
  });
}
