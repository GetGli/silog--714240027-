import 'package:flutter/material.dart';
import '../data/order_api.dart';
import '../data/order_cache.dart';
import '../model/order.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _api = OrderApi();
  final _cache = OrderCache();
  final _cariController = TextEditingController();

  late Future<List<Order>> _future;
  List<Order> _daftarOrder = [];
  String _kataKunci = '';
  String? _pesanPeringatan;

  @override
  void initState() {
    super.initState();
    // Future disimpan pada initState agar tidak dipanggil ulang setiap build()
    _future = _ambilDenganCadangan();
  }

  @override
  void dispose() {
    _cariController.dispose();
    _api.tutup();
    super.dispose();
  }

  /// Pola pengambilan data daring dengan cadangan lokal Sembast (Langkah F)
  Future<List<Order>> _ambilDenganCadangan() async {
    try {
      final daring = await _api.ambilDaftar();
      await _cache.simpanSemua(daring);
      _pesanPeringatan = null;
      _daftarOrder = List.from(daring);
      return _daftarOrder;
    } on GagalApi catch (e) {
      final lokal = await _cache.ambilSemua();
      if (lokal.isEmpty) rethrow;
      _pesanPeringatan = 'Menampilkan data tersimpan (offline). $e';
      _daftarOrder = List.from(lokal);
      return _daftarOrder;
    }
  }

  Future<void> _muatUlang() async {
    setState(() {
      _pesanPeringatan = null;
      _future = _ambilDenganCadangan();
    });
  }

  /// Membantu mengosongkan cache lokal saat menguji tampilan error penuh (Langkah E)
  Future<void> _hapusCacheLokal() async {
    await _cache.kosongkan();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cache lokal Sembast dikosongkan')),
    );
    _muatUlang();
  }

  /// POST: Mengirim contoh order baru ke layanan web
  Future<void> _kirimContoh() async {
    try {
      final hasil = await _api.kirimOrder(
        Order(
          idPelanggan: 7,
          judul: 'Order pengiriman Bandung - Surabaya',
          keterangan: '3 koli, berat total 42 kg, layanan reguler',
        ),
      );
      debugPrint('[POST 201] Order terkirim: $hasil');
      if (!mounted) return;
      setState(() {
        _daftarOrder.insert(0, hasil);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order terkirim dengan id ${hasil.id}')),
      );
    } on GagalApi catch (e) {
      debugPrint('[POST ERROR] $e (kode: ${e.kode})');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }

  /// PUT (Tugas Praktikum No. 2): Dialog & pembaruan data order
  Future<void> _editOrder(Order order) async {
    final judulCtrl = TextEditingController(text: order.judul);
    final ketCtrl = TextEditingController(text: order.keterangan);

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Order #${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judulCtrl,
              decoration: const InputDecoration(labelText: 'Judul Order'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: ketCtrl,
              decoration: const InputDecoration(labelText: 'Keterangan'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan (PUT)'),
          ),
        ],
      ),
    );

    if (simpan != true) return;

    try {
      final diperbarui = await _api.perbaruiOrder(
        Order(
          id: order.id,
          idPelanggan: order.idPelanggan,
          judul: judulCtrl.text.trim(),
          keterangan: ketCtrl.text.trim(),
        ),
      );
      debugPrint('[PUT 200] Order diperbarui: $diperbarui');
      if (!mounted) return;
      setState(() {
        final idx = _daftarOrder.indexWhere((item) => item.id == order.id);
        if (idx != -1) _daftarOrder[idx] = diperbarui;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${diperbarui.id} berhasil diperbarui')),
      );
    } on GagalApi catch (e) {
      debugPrint('[PUT ERROR] $e (kode: ${e.kode})');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui: $e')),
      );
    }
  }

  /// DELETE (Tugas Praktikum No. 2): Menghapus data order
  Future<void> _konfirmasiHapus(Order order) async {
    if (order.id == null) return;
    try {
      await _api.hapusOrder(order.id!);
      debugPrint('[DELETE 200] Order #${order.id} dihapus');
      if (!mounted) return;
      setState(() {
        _daftarOrder.removeWhere((item) => item.id == order.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${order.id} berhasil dihapus')),
      );
    } on GagalApi catch (e) {
      debugPrint('[DELETE ERROR] $e (kode: ${e.kode})');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order dari Layanan Web'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Kosongkan Cache Lokal',
            onPressed: _hapusCacheLokal,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _muatUlang,
          ),
        ],
      ),
      body: FutureBuilder<List<Order>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _muatUlang,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Filter pencarian berdasarkan kata kunci pada judul (Tugas Praktikum No. 1)
          final hasilFilter = _daftarOrder
              .where((o) =>
                  o.judul.toLowerCase().contains(_kataKunci.toLowerCase()))
              .toList();

          return Column(
            children: [
              // Banner peringatan saat memakai data cadangan Sembast
              if (_pesanPeringatan != null)
                Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _pesanPeringatan!,
                          style: TextStyle(color: Colors.amber.shade900),
                        ),
                      ),
                    ],
                  ),
                ),

              // Kolom pencarian kata kunci pada judul (Tugas Praktikum No. 1)
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _cariController,
                  decoration: InputDecoration(
                    hintText: 'Cari order berdasarkan judul...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _kataKunci.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _cariController.clear();
                              setState(() => _kataKunci = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                  onChanged: (val) => setState(() => _kataKunci = val),
                ),
              ),

              Expanded(
                child: hasilFilter.isEmpty
                    ? Center(
                        child: Text(
                          _daftarOrder.isEmpty
                              ? 'Belum ada order yang tercatat'
                              : 'Tidak ada order dengan judul "$_kataKunci"',
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _muatUlang,
                        child: ListView.separated(
                          itemCount: hasilFilter.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final o = hasilFilter[i];
                            return ListTile(
                              leading: CircleAvatar(
                                child: Text('${o.id ?? '-'}'),
                              ),
                              title: Text(
                                o.judul,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                o.keterangan,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Plg ${o.idPelanggan}'),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20),
                                    tooltip: 'Edit (PUT)',
                                    onPressed: () => _editOrder(o),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: Colors.red,
                                    ),
                                    tooltip: 'Hapus (DELETE)',
                                    onPressed: () => _konfirmasiHapus(o),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _kirimContoh,
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Kirim Order'),
      ),
    );
  }
}