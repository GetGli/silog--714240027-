import 'package:flutter/material.dart';

import '../data/preferensi.dart';
import '../data/stok_repository.dart';
import '../model/stok.dart';
import 'form_stok_page.dart';
import 'pindai_page.dart';

class StokPage extends StatefulWidget {
  const StokPage({super.key});

  @override
  State<StokPage> createState() => _StokPageState();
}

class _StokPageState extends State<StokPage> {
  final _repository = StokRepository.instance;
  final _preferensi = Preferensi();
  final _pencarianC = TextEditingController();

  List<Stok> _daftar = [];
  String _kodeGudang = 'GD-BDG';
  String _kataKunci = '';

  bool _memuat = true;
  int _nomorPencarian = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
    });

    final gudang = await _preferensi.ambilGudangTerakhir();

    final daftar = await _repository.ambilSemua(
      kodeGudang: gudang,
      kataKunci: _kataKunci,
    );

    if (!mounted) return;

    setState(() {
      _kodeGudang = gudang;
      _daftar = daftar;
      _memuat = false;
    });
  }

  Future<void> _bukaFormStok() async {
    final hasil = await Navigator.push<Stok>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FormStokPage(daftarSaatIni: _daftar, kodeGudang: _kodeGudang),
      ),
    );

    if (!mounted || hasil == null) return;

    await _repository.simpan(hasil);
    await _muat();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Stok ${hasil.namaBarang} berhasil ditambahkan')),
    );
  }

  Future<void> _ubahJumlah(Stok stok, int perubahan) async {
    final jumlahBaru = stok.jumlah + perubahan;

    if (jumlahBaru < 0) return;

    await _repository.perbarui(stok.salinDengan(jumlah: jumlahBaru));

    await _muat();
  }

  Future<void> _hapus(Stok stok) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Stok'),
        content: Text('Apakah Anda yakin ingin menghapus ${stok.namaBarang}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && stok.id != null) {
      await _repository.hapus(stok.id!);
      await _muat();
    }
  }

  Future<void> _cariBarang(String kataKunci) async {
    final nomorSekarang = ++_nomorPencarian;

    setState(() {
      _kataKunci = kataKunci;
    });

    final daftar = await _repository.ambilSemua(
      kodeGudang: _kodeGudang,
      kataKunci: kataKunci,
    );

    if (!mounted || nomorSekarang != _nomorPencarian) return;

    setState(() {
      _daftar = daftar;
    });
  }

  Future<void> _bersihkanPencarian() async {
    _pencarianC.clear();
    await _cariBarang('');
  }

  @override
  Widget build(BuildContext context) {
    final totalStok = _daftar.fold<int>(
      0,
      (total, stok) => total + stok.jumlah,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Stok Gudang'),
        actions: [
          IconButton(
            tooltip: 'Pindai Tambah Stok',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () async {
              final hasil = await Navigator.push<List<String>>(
                context,
                MaterialPageRoute(builder: (_) => const PindaiPage()),
              );
              if (!mounted || hasil == null || hasil.isEmpty) return;

              final gudang = await _repository.tambahDariPemindaian(hasil);
              if (!mounted) return;

              await _muat();
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${hasil.length} barang ditambahkan (+1 unit) ke gudang $gudang',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(16),
                  child: ListTile(
                    leading: const Icon(Icons.warehouse, size: 36),
                    title: Text('Gudang $_kodeGudang'),
                    subtitle: Text('Total ${_daftar.length} jenis barang'),
                    trailing: Text(
                      '$totalStok unit',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _pencarianC,
                    onChanged: _cariBarang,
                    decoration: InputDecoration(
                      hintText: 'Cari nama barang...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _kataKunci.isNotEmpty
                          ? IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close),
                              onPressed: _bersihkanPencarian,
                            )
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: _daftar.isEmpty
                      ? Center(
                          child: Text(
                            _kataKunci.trim().isNotEmpty
                                ? 'Tidak ada barang yang cocok dengan pencarian.'
                                : 'Belum ada data stok.\n'
                                      'Tekan tombol + untuk menambahkan data.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _daftar.length,
                          itemBuilder: (context, index) {
                            final stok = _daftar[index];

                            return Card(
                              child: ListTile(
                                title: Text(stok.namaBarang),
                                subtitle: Text(
                                  'Kode: ${stok.kodeBarang}\n'
                                  'Gudang: ${stok.kodeGudang}',
                                ),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                      onPressed: stok.jumlah > 0
                                          ? () => _ubahJumlah(stok, -1)
                                          : null,
                                    ),
                                    Text(
                                      '${stok.jumlah}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                      onPressed: () => _ubahJumlah(stok, 1),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _hapus(stok),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _memuat ? null : _bukaFormStok,
        tooltip: 'Tambah Stok',
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _pencarianC.dispose();
    super.dispose();
  }
}
