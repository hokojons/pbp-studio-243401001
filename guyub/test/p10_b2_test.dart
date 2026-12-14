import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bantu.dart';

void main() {
  testWidgets('B2: Saya kerjakan mengirim nama tersimpan', (tester) async {
    SharedPreferences.setMockInitialValues({'nama_saya': 'Sari'});
    final dikirim = <String>[];
    await tester.pumpWidget(
      aplikasi(
        () async => duaKartu(),
        kirimNama: (kode, nama) async {
          dikirim.add('$kode $nama');
          return 200;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu dua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saya kerjakan'));
    await tester.pumpAndSettle();
    expect(dikirim, ['G-2 Sari']);
    expect(find.text('Kartu dua dipegang Sari'), findsOneWidget);
  });

  testWidgets('B2: tanpa nama tersimpan, tidak ada yang dikirim', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final dikirim = <String>[];
    await tester.pumpWidget(
      aplikasi(
        () async => duaKartu(),
        kirimNama: (kode, nama) async {
          dikirim.add(nama);
          return 200;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kartu dua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saya kerjakan'));
    await tester.pumpAndSettle();
    expect(dikirim, isEmpty);
    expect(
      find.text('Isi nama Anda dulu lewat tombol orang di papan'),
      findsOneWidget,
    );
  });
}
