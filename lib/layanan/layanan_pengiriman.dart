mixin Terlacak {
  final List<String> _riwayat = [];

  List<String> get riwayat => List.unmodifiable(_riwayat);

  void catatPosisi(String lokasi) {
    final waktu = DateTime.now().toIso8601String().substring(11, 16);
    _riwayat.add('[$waktu] $lokasi');
  }

  String posisiTerakhir() =>
      _riwayat.isEmpty ? 'Belum ada data posisi' : _riwayat.last;
}

abstract class LayananPengiriman {
  final String kodeLayanan;
  final double jarakKm;
  final double beratKg;

  LayananPengiriman({
    required this.kodeLayanan,
    required this.jarakKm,
    required this.beratKg,
  });

  /// Wajib diimplementasikan oleh setiap moda pengiriman.
  double hitungTarif();

  /// Wajib diimplementasikan oleh setiap moda pengiriman.
  int estimasiHari();

  /// Ringkasan umum yang diwarisi seluruh kelas turunan.
  String ringkasan() {
    final tarif = hitungTarif().toStringAsFixed(0);

    return '$kodeLayanan | ${jarakKm.toStringAsFixed(0)} km | '
        '${beratKg.toStringAsFixed(1)} kg | Rp$tarif | '
        '${estimasiHari()} hari';
  }
}

mixin Terasuransi {
  // Persentase premi 0,5%; dapat disesuaikan dengan ketentuan tugas.
  final double persentasePremi = 0.005;

  double hitungPremi(double nilaiBarang) {
    if (nilaiBarang < 0) {
      throw ArgumentError('Nilai barang tidak boleh negatif.');
    }

    return nilaiBarang * persentasePremi;
  }
}
