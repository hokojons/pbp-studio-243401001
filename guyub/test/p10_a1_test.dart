import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:guyub/api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('A1: PATCH ke /item/{kode} dengan status dalam JSON', () async {
    late http.Request diminta;
    final klien = MockClient((r) async {
      diminta = r;
      return http.Response('{}', 200);
    });
    final kode = await http.runWithClient(
      () => ubahStatusDiServer('GYB-004', 'Done'),
      () => klien,
    );
    expect(kode, 200);
    expect(diminta.method, 'PATCH');
    expect(diminta.url.path, '/item/GYB-004');
    expect(diminta.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(diminta.body), {'status': 'Done'});
  });
}
