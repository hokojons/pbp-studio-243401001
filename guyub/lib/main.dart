import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api.dart';
import 'detail_kartu.dart';
import 'isi_papan.dart';
import 'kartu_backlog.dart';
import 'nama_saya.dart';
import 'papan_model.dart';

const lebarDuaPanel = 840.0;

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => PapanModel()..muat(),
      child: MaterialApp(
        title: 'Guyub',
        // Warna dasar dari Figma Guyub; semua warna lain diturunkan Material 3.
        theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D5B)),
        home: const LayarPapan(),
      ),
    ),
  );
}

// Class ItemBacklog
class ItemBacklog {
  final String kode;
  final String judul;
  final String jenis;
  final int poin;
  String status; // Bisa berubah, dipakai di A4.
  final String? penanggungJawab;

  ItemBacklog(
    this.kode,
    this.judul,
    this.jenis,
    this.poin,
    this.status,
    this.penanggungJawab,
  );

  // Nama di server (penanggung_jawab) boleh berbeda dari nama field di Dart.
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
  // Form kartu baru, lalu pesan menurut kode status.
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

  // Nama disimpan dengan shared_preferences, lalu dipakai tombol Saya kerjakan.
  Future<void> bukaFormNama() async {
    final nama = TextEditingController(text: await bacaNama() ?? '');
    if (!mounted) return;
    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nama Anda'),
        content: TextField(controller: nama),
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
    if (simpan != true || nama.text.trim().isEmpty) return;
    await simpanNama(nama.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nama disimpan: ${nama.text.trim()}')),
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
            tooltip: 'Nama Anda',
            icon: const Icon(Icons.person),
          ),
          IconButton(
            onPressed: context.read<PapanModel>().muat,
            tooltip: 'Muat ulang dari server',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      // Lebar 840 ke atas: daftar di kiri, detail di kanan (breakpoint expanded Material 3).
      body: LayoutBuilder(
        builder: (context, ukuran) {
          final papan = context.watch<PapanModel>();
          if (ukuran.maxWidth < 600) return IsiPapan(papan: papan);
          // B1, 600-839 (tablet): satu kolom, tetapi tidak melebar penuh supaya mudah dibaca.
          if (ukuran.maxWidth < lebarDuaPanel) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: IsiPapan(papan: papan),
              ),
            );
          }
          // Di layar lebar, mengetuk kartu mengganti isi panel kanan, bukan membuka halaman.
          return Row(
            children: [
              Expanded(flex: 2, child: IsiPapan(papan: papan, lebar: true)),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 3,
                child: papan.terpilih == null
                    ? const Center(child: Text('Pilih satu kartu'))
                    : IsiDetail(
                        key: ValueKey(papan.kodeTerpilih),
                        item: papan.terpilih!,
                        diPanel: true,
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: bukaFormTambah,
        tooltip: 'Tambah kartu',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DaftarKartu extends StatelessWidget {
  const DaftarKartu({super.key, required this.items, this.lebar = false});

  final List<ItemBacklog> items;

  // true di layar lebar: ketukan memilih kartu untuk panel kanan.
  final bool lebar;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return KartuBacklog(
          item: item,
          // B2: kartu yang sedang dibuka di panel kanan ditandai.
          terpilih:
              lebar && item.kode == context.watch<PapanModel>().kodeTerpilih,
          onTap: () async {
            if (lebar) {
              context.read<PapanModel>().pilih(item.kode);
              return;
            }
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
