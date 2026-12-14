import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guyub/main.dart';
import 'package:guyub/papan_model.dart';
import 'package:provider/provider.dart';

List<ItemBacklog> duaKartu() => [
  ItemBacklog('G-1', 'Kartu satu', 'story', 3, 'To Do', 'Sekar'),
  ItemBacklog('G-2', 'Kartu dua', 'bug', 2, 'Review', null),
];

// Bawaan kirim di test: server palsu yang selalu menerima, supaya test tidak memakai internet.
Widget aplikasi(AmbilItem ambil, {KirimStatus? kirim, KirimNama? kirimNama}) =>
    ChangeNotifierProvider(
      create: (context) => PapanModel(
        ambil: ambil,
        kirim: kirim ?? (kode, status) async => 200,
        kirimNama: kirimNama ?? (kode, nama) async => 200,
      )..muat(),
      child: const MaterialApp(home: LayarPapan()),
    );

// Lebar layar test dalam piksel logis (P11).
Future<void> ukuranLayar(WidgetTester tester, double lebar) async {
  tester.view.physicalSize = Size(lebar, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
