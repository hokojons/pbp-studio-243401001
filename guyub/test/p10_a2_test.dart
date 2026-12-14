import 'package:flutter_test/flutter_test.dart';

import 'bantu.dart';

void main() {
  testWidgets('A2: server menerima, status berubah di papan', (tester) async {
    final dikirim = <String>[];
    await tester.pumpWidget(
      aplikasi(
        () async => duaKartu(),
        kirim: (kode, status) async {
          dikirim.add('$kode $status');
          return 200;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu satu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pindah ke In Progress'));
    await tester.pumpAndSettle();
    expect(dikirim, ['G-1 In Progress']);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('In Progress'), findsOneWidget);
  });

  testWidgets('A2: server menolak, status tetap dan ada pesan', (tester) async {
    await tester.pumpWidget(
      aplikasi(() async => duaKartu(), kirim: (kode, status) async => 422),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu satu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pindah ke In Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal menyimpan ke server (422)'), findsOneWidget);
    expect(find.text('Status: To Do'), findsOneWidget);
  });

  testWidgets('A2: Selesai gagal tidak menutup layar', (tester) async {
    await tester.pumpWidget(
      aplikasi(
        () async => duaKartu(),
        kirim: (kode, status) async => throw Exception('mati'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu satu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Server tidak bisa dihubungi'), findsOneWidget);
    expect(find.text('Status: To Do'), findsOneWidget);
  });
}
