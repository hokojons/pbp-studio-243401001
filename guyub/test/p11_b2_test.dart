import 'package:flutter_test/flutter_test.dart';
import 'package:guyub/kartu_backlog.dart';

import 'bantu.dart';

void main() {
  testWidgets(
    'B2: kartu terpilih ditandai dan tetap terpilih sesudah muat ulang',
    (tester) async {
      await ukuranLayar(tester, 1200);
      await tester.pumpWidget(aplikasi(() async => duaKartu()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kartu dua'));
      await tester.pumpAndSettle();
      KartuBacklog tile(String judul) =>
          tester.widget(find.widgetWithText(KartuBacklog, judul));
      expect(tile('Kartu dua').terpilih, isTrue);
      expect(tile('Kartu satu').terpilih, isFalse);

      await tester.tap(find.byTooltip('Muat ulang dari server'));
      await tester.pumpAndSettle();
      expect(tile('Kartu dua').terpilih, isTrue);
      expect(find.text('Kode: G-2'), findsOneWidget);
    },
  );
}
