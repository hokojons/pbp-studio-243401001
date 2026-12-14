import 'package:flutter_test/flutter_test.dart';
import 'package:guyub/detail_kartu.dart';

import 'bantu.dart';

void main() {
  testWidgets('A2: lebar 1200, ketuk kartu mengganti panel kanan', (
    tester,
  ) async {
    await ukuranLayar(tester, 1200);
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu dua'));
    await tester.pumpAndSettle();
    expect(
      find.byType(DetailKartu),
      findsNothing,
    ); // tidak membuka halaman baru
    expect(find.text('Kode: G-2'), findsOneWidget);
    await tester.tap(find.text('Kartu satu'));
    await tester.pumpAndSettle();
    expect(find.text('Kode: G-1'), findsOneWidget);
    expect(find.text('Kode: G-2'), findsNothing);
  });

  testWidgets('A2: pindah status di panel ikut mengubah daftar', (
    tester,
  ) async {
    await ukuranLayar(tester, 1200);
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu satu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pindah ke In Progress'));
    await tester.pumpAndSettle();
    expect(find.text('In Progress'), findsOneWidget); // trailing di daftar
    expect(find.text('Status: In Progress'), findsOneWidget); // panel
  });

  testWidgets('A2: Selesai di panel mengosongkan panel', (tester) async {
    await ukuranLayar(tester, 1200);
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu satu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih satu kartu'), findsOneWidget);
  });
}
