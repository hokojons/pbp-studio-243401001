import 'dart:async';

import 'package:flutter/foundation.dart';

import 'api.dart';
import 'main.dart';

typedef AmbilItem = Future<List<ItemBacklog>> Function();
typedef KirimStatus = Future<int> Function(String kode, String status);
typedef KirimNama = Future<int> Function(String kode, String nama);

class PapanModel extends ChangeNotifier {
  PapanModel({
    this.ambil = ambilSemuaItem,
    this.kirim = ubahStatusDiServer,
    this.kirimNama = ambilKartuDiServer,
  });

  final AmbilItem ambil;
  final KirimStatus kirim;
  final KirimNama kirimNama;

  List<ItemBacklog> _items = [];
  bool _sedangMuat = false;
  String? _pesanError;

  List<ItemBacklog> get items => _items;
  bool get sedangMuat => _sedangMuat;
  String? get pesanError => _pesanError;

  Future<void> muat() async {
    _sedangMuat = true;
    _pesanError = null;
    notifyListeners();
    try {
      _items = await ambil();
    } on TimeoutException {
      _pesanError = 'Server belum menjawab, mungkin sedang bangun. Coba lagi.';
    } catch (e) {
      _pesanError = 'Server tidak bisa dihubungi';
    }
    _sedangMuat = false;
    notifyListeners();
  }

  Future<String?> ubahStatus(String kode, String statusBaru) async {
    try {
      final kodeJawaban = await kirim(kode, statusBaru);
      if (kodeJawaban != 200) return 'Gagal menyimpan ke server ($kodeJawaban)';
    } catch (e) {
      return 'Server tidak bisa dihubungi';
    }
    final item = _items.firstWhere((item) => item.kode == kode);
    item.status = statusBaru;
    notifyListeners();
    return null;
  }

  Future<String?> pegangKartu(String kode, String nama) async {
    try {
      final kodeJawaban = await kirimNama(kode, nama);
      if (kodeJawaban != 200) return 'Gagal menyimpan ke server ($kodeJawaban)';
    } catch (e) {
      return 'Server tidak bisa dihubungi';
    }
    await muat();
    return null;
  }
}
