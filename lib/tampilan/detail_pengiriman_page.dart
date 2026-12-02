import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';
import 'peta_armada_page.dart';

class DetailPengirimanPage extends StatefulWidget {
  final Pengiriman pengiriman;

  const DetailPengirimanPage({super.key, required this.pengiriman});

  @override
  State<DetailPengirimanPage> createState() => _DetailPengirimanPageState();
}

class _DetailPengirimanPageState extends State<DetailPengirimanPage> {
  final _layananLokasi = LayananLokasi();
  final _picker = ImagePicker();
  bool _sedangMemuatLokasi = false;

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          const Text(': '),
          Expanded(child: Text(nilai)),
        ],
      ),
    );
  }

  Future<void> _tandaiDiterima() async {
    setState(() => _sedangMemuatLokasi = true);
    try {
      final posisi = await _layananLokasi.posisiSekarang();
      if (!mounted) return;

      setState(() {
        widget.pengiriman.catatPenerimaan(
          latitude: posisi.latitude,
          longitude: posisi.longitude,
          ketelitian: posisi.accuracy,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status Diterima dicatat pada '
            '${posisi.latitude.toStringAsFixed(5)}, '
            '${posisi.longitude.toStringAsFixed(5)}',
          ),
        ),
      );
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mencatat lokasi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMemuatLokasi = false);
      }
    }
  }

  Future<void> _ambilFotoBukti(ImageSource sumber) async {
    try {
      final XFile? foto = await _picker.pickImage(
        source: sumber,
        imageQuality: 80,
      );
      if (foto == null) return;

      final bytes = await foto.readAsBytes();
      if (!mounted) return;

      setState(() {
        widget.pengiriman.simpanFotoBukti(bytes, namaFile: foto.name);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto bukti serah terima berhasil dilampirkan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    }
  }

  Future<void> _konfirmasiHapus() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Pengiriman?'),
          content: Text(
            'Apakah Anda yakin ingin menghapus pengiriman '
            '${widget.pengiriman.resi}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pengiriman;
    final tgl = p.tanggalKirim;

    return Scaffold(
      appBar: AppBar(title: Text(p.resi)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Pengiriman',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            _baris('Nomor Resi', p.resi),
            _baris('Status', p.status),
            _baris('Gudang Asal', p.asal.nama),
            _baris('Kota Tujuan', p.kotaTujuan),
            _baris('Tanggal Kirim', '${tgl.day}/${tgl.month}/${tgl.year}'),
            if (p.punyaKoordinatDiterima) ...[
              _baris(
                'Koordinat Terima',
                '${p.latitudeDiterima!.toStringAsFixed(6)}, '
                    '${p.longitudeDiterima!.toStringAsFixed(6)}',
              ),
              if (p.ketelitianDiterima != null)
                _baris(
                  'Ketelitian GPS',
                  '${p.ketelitianDiterima!.toStringAsFixed(0)} meter',
                ),
            ],

            const SizedBox(height: 16),
            Text(
              'Rincian Barang',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            _baris('Kode Barang', p.barang.kode),
            _baris('Nama Barang', p.barang.nama),
            _baris('Jumlah', '${p.jumlah} ${p.barang.satuan}'),
            _baris(
              'Nilai Barang',
              'Rp${p.nilaiBarang.toStringAsFixed(0)}',
            ),

            const SizedBox(height: 20),
            Text(
              'Konfirmasi & Bukti Serah Terima',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),

            if (p.status != 'Diterima')
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _sedangMemuatLokasi ? null : _tandaiDiterima,
                    icon: _sedangMemuatLokasi
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.where_to_vote),
                    label: Text(
                      _sedangMemuatLokasi
                          ? 'Membaca Koordinat Lokasi...'
                          : 'Tandai Diterima (Catat Lokasi)',
                    ),
                  ),
                ),
              ),

            if (p.punyaKoordinatDiterima)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PetaArmadaPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('Lihat Titik Penerimaan di Peta'),
                  ),
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _ambilFotoBukti(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Foto Kamera'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _ambilFotoBukti(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Pilih Galeri'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (p.fotoBuktiBytes != null) ...[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxHeight: 320),
                          color: Colors.black12,
                          child: Image.memory(
                            p.fotoBuktiBytes!,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Bukti terlampir: ${p.namaFileFoto ?? 'foto_serah_terima.jpg'}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ] else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Belum ada foto bukti serah terima.',
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _konfirmasiHapus,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Pengiriman'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke Daftar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}