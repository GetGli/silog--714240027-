import 'layanan_pengiriman.dart';

class PengirimanTruk extends LayananPengiriman with Terlacak {
  final bool ekspres;

  PengirimanTruk({
    required super.kodeLayanan,
    required super.jarakKm,
    required super.beratKg,
    this.ekspres = false,
  });

  @override
  double hitungTarif() {
    const tarifDasarPerKm = 4500;
    const tarifPerKg = 1200;

    final tarif = (jarakKm * tarifDasarPerKm) + (beratKg * tarifPerKg);

    return ekspres ? tarif * 1.5 : tarif;
  }

  @override
  int estimasiHari() {
    final hari = (jarakKm / 450).ceil();
    return ekspres ? (hari / 2).ceil() : hari;
  }
}

class PengirimanKeretaApi extends LayananPengiriman with Terlacak {
  final String stasiunAsal;
  final String stasiunTujuan;

  PengirimanKeretaApi({
    required super.kodeLayanan,
    required super.jarakKm,
    required super.beratKg,
    required this.stasiunAsal,
    required this.stasiunTujuan,
  });

  @override
  double hitungTarif() {
    const tarifPerKmKg = 95;
    const biayaBongkarMuat = 250000;

    return (jarakKm * beratKg * tarifPerKmKg / 100) + biayaBongkarMuat;
  }

  @override
  int estimasiHari() => (jarakKm / 700).ceil() + 1;

  @override
  String ringkasan() => '${super.ringkasan()} | $stasiunAsal-$stasiunTujuan';
}

class PengirimanKapal extends LayananPengiriman with Terlacak, Terasuransi {
  final double volumeM3;
  final bool petiKemas;

  PengirimanKapal({
    required super.kodeLayanan,
    required super.jarakKm,
    required super.beratKg,
    required this.volumeM3,
    this.petiKemas = true,
  });

  @override
  double hitungTarif() {
    const tarifPerM3 = 850000;
    const biayaPelabuhan = 1750000;

    final tarif = (volumeM3 * tarifPerM3) + biayaPelabuhan;

    return petiKemas ? tarif : tarif * 1.2;
  }

  @override
  int estimasiHari() => (jarakKm / 320).ceil() + 3;
}

class PengirimanUdara extends LayananPengiriman with Terlacak, Terasuransi {
  final double panjangCm;
  final double lebarCm;
  final double tinggiCm;

  static const double faktorVolumetrik = 6000;
  static const double tarifPerKg = 12000;
  static const double biayaBandara = 500000;

  PengirimanUdara({
    required super.kodeLayanan,
    required super.jarakKm,
    required super.beratKg,
    required this.panjangCm,
    required this.lebarCm,
    required this.tinggiCm,
  });

  double get beratVolumetrikKg =>
      (panjangCm * lebarCm * tinggiCm) / faktorVolumetrik;

  double get beratTertagihKg =>
      beratKg > beratVolumetrikKg ? beratKg : beratVolumetrikKg;

  @override
  double hitungTarif() => (beratTertagihKg * tarifPerKg) + biayaBandara;

  @override
  int estimasiHari() => (jarakKm / 1000).ceil() + 1;

  @override
  String ringkasan() {
    return '${super.ringkasan()} | '
        'Volumetrik: ${beratVolumetrikKg.toStringAsFixed(2)} kg | '
        'Berat tagih: ${beratTertagihKg.toStringAsFixed(2)} kg';
  }
}
