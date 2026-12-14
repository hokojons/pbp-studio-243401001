import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guyub/nama_saya.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bantu.dart';

void main() {
  testWidgets('B1: nama disimpan dan terbaca lagi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(aplikasi(() async => duaKartu()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sari');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(await bacaNama(), 'Sari');
    expect(find.text('Nama disimpan: Sari'), findsOneWidget);
  });
}
