import 'package:flutter/material.dart';

import 'api.dart';

import 'package:provider/provider.dart';

import 'detail_kartu.dart';
import 'isi_papan.dart';
import 'nama_saya.dart';
import 'papan_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => PapanModel()..muat(),
      child: const MaterialApp(home: LayarPapan()),
    ),
  );
}

class ItemBacklog {
  final String kode;
  final String judul;
  final String jenis;
  final int poin;
  String status;
  final String? penanggungJawab;

  ItemBacklog(
    this.kode,
    this.judul,
    this.jenis,
    this.poin,
    this.status,
    this.penanggungJawab,
  );

  factory ItemBacklog.fromJson(Map<String, dynamic> json) {
    return ItemBacklog(
      json['kode'],
      json['judul'],
      json['jenis'],
      json['poin'],
      json['status'],
      json['penanggung_jawab'],
    );
  }
}

class LayarPapan extends StatefulWidget {
  const LayarPapan({super.key});

  @override
  State<LayarPapan> createState() => _LayarPapanState();
}

class _LayarPapanState extends State<LayarPapan> {
  Future<void> bukaFormTambah() async {
    final judul = TextEditingController();
    final poin = TextEditingController();
    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kartu baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judul,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            TextField(
              controller: poin,
              decoration: const InputDecoration(labelText: 'Poin'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (simpan != true) return;

    String pesan;
    try {
      final kode = await tambahItem(judul.text, int.tryParse(poin.text) ?? 0);
      if (kode == 201) {
        pesan = 'Kartu ditambahkan';
        if (!mounted) return;
        await context.read<PapanModel>().muat();
      } else if (kode == 422) {
        pesan = 'Judul wajib diisi dan poin paling kecil 1';
      } else {
        pesan = 'Server menjawab $kode';
      }
    } catch (e) {
      pesan = 'Server tidak bisa dihubungi';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> bukaFormNama() async {
    final namaAwal = await bacaNama() ?? '';
    if (!mounted) return;
    final controller = TextEditingController(text: namaAwal);
    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nama saya'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nama'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (simpan != true) return;
    final nama = controller.text.trim();
    if (nama.isEmpty) return;
    await simpanNama(nama);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nama disimpan: $nama')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guyub'),
        actions: [
          IconButton(
            onPressed: bukaFormNama,
            tooltip: 'Nama saya',
            icon: const Icon(Icons.person),
          ),
          IconButton(
            onPressed: context.read<PapanModel>().muat,
            tooltip: 'Muat ulang dari server',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: IsiPapan(papan: context.watch<PapanModel>()),
      floatingActionButton: FloatingActionButton(
        onPressed: bukaFormTambah,
        tooltip: 'Tambah kartu',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DaftarKartu extends StatelessWidget {
  const DaftarKartu({super.key, required this.items});

  final List<ItemBacklog> items;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return ListTile(
          title: Text(item.judul),
          subtitle: Text(
            '${item.kode} · ${item.penanggungJawab ?? 'belum ada penanggung jawab'}',
          ),
          trailing: Text(item.status),
          onTap: () async {
            final selesai = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (context) => DetailKartu(item: item)),
            );
            if (selesai != true || !context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('${item.judul} selesai')));
          },
        );
      },
    );
  }
}
