import 'package:flutter_test/flutter_test.dart';

import 'package:uas_agus/models/barang.dart';
import 'package:uas_agus/viewmodels/barang_viewmodel.dart';
import 'package:uas_agus/viewmodels/dashboard_viewmodel.dart';
import 'package:uas_agus/viewmodels/riwayat_viewmodel.dart';
import 'package:uas_agus/viewmodels/scan_viewmodel.dart';

void main() {
  test('ScanViewModel menyimpan hasil scan dan mengabaikan kode kembar', () {
    final vm = ScanViewModel();
    expect(vm.kode, isNull);
    vm.terimaBarcode('KEMASAN-1');
    expect(vm.kode, 'KEMASAN-1');
    vm.terimaBarcode('KEMASAN-1');
    expect(vm.kode, 'KEMASAN-1');
    vm.terimaBarcode('KEMASAN-2');
    expect(vm.kode, 'KEMASAN-2');
    vm.reset();
    expect(vm.kode, isNull);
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

  test('stok menipis dihitung dari pcs versus stok minimum', () {
    const kurang = Barang(id: '1', kode: 'A', nama: 'Angkur', stokMin: 10);
    const pas = Barang(id: '2', kode: 'B', nama: 'Baut', stokMin: 10);
    const tanpaKemasan = Barang(id: '3', kode: 'C', nama: 'Cat', stokMin: 1);

    final menipis = DashboardViewModel.menipis(
      [kurang, pas, tanpaKemasan],
      {'1': 4, '2': 10},
    );

    // Barang tanpa kemasan tidak muncul di view, jadi pcs-nya nol.
    expect(menipis.map((b) => b.kode), ['A', 'C']);
  });

  test('waktu riwayat ditulis dua digit', () {
    expect(
      RiwayatViewModel.formatWaktu(DateTime(2026, 12, 5, 9, 7)),
      '05-12-2026 09:07',
    );
  });
}
