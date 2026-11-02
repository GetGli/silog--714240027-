import 'package:flutter/material.dart';

import '../data/data_contoh.dart';
import '../model/pengiriman.dart';
import '../widget/kartu_pengiriman.dart';
import '../widget/ringkasan_pengiriman.dart';
import 'detail_pengiriman_page.dart';

class DaftarPengirimanPage extends StatelessWidget {
  const DaftarPengirimanPage({super.key});

  Widget _daftarPengiriman(BuildContext context, List<Pengiriman> daftar) {
    if (daftar.isEmpty) {
      return const Center(
        child: Text('Tidak ada pengiriman untuk status ini.'),
      );
    }

    return ListView.builder(
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final item = daftar[index];

        return KartuPengiriman(
          pengiriman: item,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPengirimanPage(pengiriman: item),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final semua = dataPengiriman;

    final dalamPerjalanan = dataPengiriman
        .where((item) => item.status == 'Dalam Perjalanan')
        .toList();

    final diterima = dataPengiriman
        .where((item) => item.status == 'Diterima')
        .toList();

    final totalNilaiBarang = dataPengiriman.fold<double>(
      0,
      (total, item) => total + item.nilaiBarang,
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Daftar Pengiriman'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {},
              tooltip: 'Cari resi',
            ),
          ],
        ),
        body: Column(
          children: [
            RingkasanPengiriman(
              jumlahPengiriman: dataPengiriman.length,
              totalNilaiBarang: totalNilaiBarang,
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Semua'),
                Tab(text: 'Dalam Perjalanan'),
                Tab(text: 'Diterima'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _daftarPengiriman(context, semua),
                  _daftarPengiriman(context, dalamPerjalanan),
                  _daftarPengiriman(context, diterima),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Pengiriman Baru'),
        ),
      ),
    );
  }
}
