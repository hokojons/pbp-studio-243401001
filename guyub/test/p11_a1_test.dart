import 'package:flutter_test/flutter_test.dart';

import 'bantu.dart';

void main() {
  testWidgets('A1: lebar 1200 dua panel', (tester) async {
    await ukuranLayar(tester, 1200);
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    expect(find.text('Kartu satu'), findsOneWidget);
    expect(find.text('Pilih satu kartu'), findsOneWidget);
  });

  testWidgets('A1: lebar 400 satu panel seperti sebelumnya', (tester) async {
    await ukuranLayar(tester, 400);
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    expect(find.text('Kartu satu'), findsOneWidget);
    expect(find.text('Pilih satu kartu'), findsNothing);
  });
}
