import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantu.dart';

void main() {
  testWidgets('B1: lebar 700 satu kolom, paling lebar 600', (tester) async {
    await ukuranLayar(tester, 700);
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    expect(find.text('Pilih satu kartu'), findsNothing);
    expect(tester.getSize(find.byType(ListView)).width, 600);
  });
}
