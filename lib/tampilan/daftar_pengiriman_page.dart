import 'package:flutter/material.dart';

import '../data/data_contoh.dart';
import '../data/stok_repository.dart';
import '../model/pengiriman.dart';
import '../widget/kartu_pengiriman.dart';
import '../widget/ringkasan_pengiriman.dart';
import 'detail_pengiriman_page.dart';
import 'form_pengiriman_page.dart';
import 'order_page.dart';
import 'peta_armada_page.dart';
import 'pindai_page.dart';
import 'stok_page.dart';

class DaftarPengirimanPage extends StatefulWidget {
  final bool modeGelap;
  final ValueChanged<bool> onModeGelapChanged;

  const DaftarPengirimanPage({
    super.key,
    required this.modeGelap,
    required this.onModeGelapChanged,
  });

  @override
  State<DaftarPengirimanPage> createState() => _DaftarPengirimanPageState();
}

class _DaftarPengirimanPageState extends State<DaftarPengirimanPage> {
  late List<Pengiriman> _daftar;
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _daftar = List<Pengiriman>.from(dataPengiriman);
  }

  List<Pengiriman> get _hasilSaring => _filterStatus == 'Semua'
      ? _daftar
      : _daftar.where((p) => p.status == _filterStatus).toList();

  Future<void> _bukaFormulir() async {
    final hasil = await Navigator.push<Pengiriman>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPengirimanPage(daftarSaatIni: _daftar),
      ),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() => _daftar.insert(0, hasil));
      dataPengiriman.insert(0, hasil);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengiriman ${hasil.resi} berhasil ditambahkan'),
        ),
      );
    }
  }

  Widget _daftarPengiriman(BuildContext context) {
    final daftar = _hasilSaring;

    if (daftar.isEmpty) {
      return const Center(child: Text('Tidak ada data pengiriman'));
    }

    return ListView.builder(
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final item = daftar[index];

        return KartuPengiriman(
          pengiriman: item,
          onTap: () async {
            final dihapus = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPengirimanPage(pengiriman: item),
              ),
            );

            if (!mounted || !context.mounted) return;

            if (dihapus == true) {
              setState(() {
                _daftar.removeWhere((p) => p.resi == item.resi);
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pengiriman ${item.resi} berhasil dihapus'),
                ),
              );
            } else {
              setState(() {});
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const opsi = ['Semua', 'Menunggu Pickup', 'Dalam Perjalanan', 'Diterima'];

    final totalNilaiBarang = _daftar.fold<double>(
      0,
      (total, item) => total + item.nilaiBarang,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengiriman'),
        actions: [
          IconButton(
            tooltip: 'Pindai Kode Barang',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () async {
              final hasil = await Navigator.push<List<String>>(
                context,
                MaterialPageRoute(builder: (_) => const PindaiPage()),
              );
              if (!context.mounted || hasil == null || hasil.isEmpty) return;

              final gudang = await StokRepository.instance.tambahDariPemindaian(
                hasil,
              );
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${hasil.length} barang terpindai ditambahkan (+1 unit) ke gudang $gudang',
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Posisi Armada',
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PetaArmadaPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Order Layanan Web',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderPage()),
              );
            },
          ),
          IconButton(
            tooltip: widget.modeGelap
                ? 'Aktifkan Mode Terang'
                : 'Aktifkan Mode Gelap',
            icon: Icon(widget.modeGelap ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              widget.onModeGelapChanged(!widget.modeGelap);
            },
          ),
          IconButton(
            tooltip: 'Manajemen Stok Gudang',
            icon: const Icon(Icons.warehouse),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StokPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          RingkasanPengiriman(
            jumlahPengiriman: _daftar.length,
            totalNilaiBarang: totalNilaiBarang,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: opsi.map((o) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(o),
                    selected: _filterStatus == o,
                    onSelected: (_) {
                      setState(() => _filterStatus = o);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Text(
            'Menampilkan ${_hasilSaring.length} dari ${_daftar.length} data',
          ),
          Expanded(child: _daftarPengiriman(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormulir,
        icon: const Icon(Icons.add),
        label: const Text('Pengiriman Baru'),
      ),
    );
  }
}
