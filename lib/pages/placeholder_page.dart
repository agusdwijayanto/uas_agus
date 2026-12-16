import 'package:flutter/material.dart';

// Halaman kosong sementara, hanya menampilkan nama menu.
class PlaceholderPage extends StatelessWidget {
  final String judul;

  const PlaceholderPage({super.key, required this.judul});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Center(
        child: Text(judul, style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}
