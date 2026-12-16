import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uas_agus/pages/placeholder_page.dart';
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

  testWidgets('PlaceholderPage menampilkan nama menu', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PlaceholderPage(judul: 'Barang')),
    );
    // Sekali di judul AppBar, sekali di badan halaman.
    expect(find.text('Barang'), findsNWidgets(2));
  });
}
