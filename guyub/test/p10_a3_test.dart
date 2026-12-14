import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantu.dart';

void main() {
  testWidgets('A3: tombol muat ulang meminta daftar lagi', (tester) async {
    var dimuat = 0;
    await tester.pumpWidget(
      aplikasi(() async {
        dimuat++;
        return duaKartu();
      }),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(dimuat, 2);
  });

  testWidgets('A3: batas waktu habis memberi pesan server sedang bangun', (
    tester,
  ) async {
    await tester.pumpWidget(
      aplikasi(() async => throw TimeoutException('lambat')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Server belum menjawab, mungkin sedang bangun. Coba lagi.'),
      findsOneWidget,
    );
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
