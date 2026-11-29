import 'package:shared_preferences/shared_preferences.dart';

const kunciNama = 'nama_saya';

Future<String?> bacaNama() async {
  final simpanan = await SharedPreferences.getInstance();
  return simpanan.getString(kunciNama);
}

Future<void> simpanNama(String nama) async {
  final simpanan = await SharedPreferences.getInstance();
  await simpanan.setString(kunciNama, nama);
}
