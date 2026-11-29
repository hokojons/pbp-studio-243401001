import 'dart:convert';

import 'package:http/http.dart' as http;

import 'main.dart';

const alamatServer = 'https://guyub.joelmedia.my.id';

const batasWaktu = Duration(seconds: 20);

Future<List<ItemBacklog>> ambilSemuaItem() async {
  final jawaban = await http
      .get(Uri.parse('$alamatServer/item'))
      .timeout(batasWaktu);
  if (jawaban.statusCode != 200) {
    throw Exception('Server menjawab ${jawaban.statusCode}');
  }
  final List<dynamic> data = jsonDecode(jawaban.body);
  return data.map((json) => ItemBacklog.fromJson(json)).toList();
}

Future<int> tambahItem(String judul, int poin) async {
  final jawaban = await http.post(
    Uri.parse('$alamatServer/item'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'judul': judul, 'poin': poin}),
  );
  return jawaban.statusCode;
}

Future<int> ubahStatusDiServer(String kode, String status) async {
  final jawaban = await http
      .patch(
        Uri.parse('$alamatServer/item/$kode'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      )
      .timeout(batasWaktu);
  return jawaban.statusCode;
}

Future<int> ambilKartuDiServer(String kode, String nama) async {
  final jawaban = await http
      .patch(
        Uri.parse('$alamatServer/item/$kode'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'penanggung_jawab': nama}),
      )
      .timeout(batasWaktu);
  return jawaban.statusCode;
}

Future<List<ItemBacklog>> ambilContoh() async => [
  ItemBacklog('GYB-001', 'Halaman menu roti', 'story', 5, 'Done', 'Sekar'),
  ItemBacklog('GYB-002', 'Form pesanan', 'story', 5, 'Review', 'Bayu'),
  ItemBacklog(
    'GYB-003',
    'Tombol pesan tidak aktif',
    'bug',
    2,
    'In Progress',
    'Dimas',
  ),
  ItemBacklog('GYB-004', 'Ongkir per kecamatan', 'story', 3, 'To Do', 'Bayu'),
  ItemBacklog('GYB-005', 'Foto produk lambat dimuat', 'bug', 2, 'To Do', null),
];
