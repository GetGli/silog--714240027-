import 'package:flutter/material.dart';

class RingkasanPengiriman extends StatelessWidget {
  final int jumlahPengiriman;
  final double totalNilaiBarang;

  const RingkasanPengiriman({
    super.key,
    required this.jumlahPengiriman,
    required this.totalNilaiBarang,
  });

  String _formatRupiah(double nilai) {
    final angka = nilai.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (var i = 0; i < angka.length; i++) {
      buffer.write(angka[i]);

      final sisa = angka.length - i - 1;

      if (sisa > 0 && sisa % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Jumlah Pengiriman', style: teks.labelMedium),
                  const SizedBox(height: 6),
                  Text('$jumlahPengiriman', style: teks.headlineSmall),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 48,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Nilai Barang', style: teks.labelMedium),
                  const SizedBox(height: 6),
                  Text(_formatRupiah(totalNilaiBarang), style: teks.titleLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
