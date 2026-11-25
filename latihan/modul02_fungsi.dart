double beratVolumetrik(double p, double l, double t, {double faktor = 6000}) =>
    (p * l * t) / faktor;

double beratTertagih({required double aktual, required double volumetrik}) =>
    aktual > volumetrik ? aktual : volumetrik;

double hitungOngkir({
  required double berat,
  required double tarifPerKg,
  bool asuransi = false,
  double persenAsuransi = 0.005,
  double nilaiBarang = 0,
}) {
  double biaya = berat * tarifPerKg;

  if (asuransi) {
    biaya += nilaiBarang * persenAsuransi;
  }

  return biaya;
}

String rupiah(double nilai) => 'Rp${nilai.toStringAsFixed(0)}';

int estimasiHariSampai(String kota) {
  final estimasi = <String, int>{
    'Bandung': 1,
    'Surabaya': 2,
    'Makassar': 4,
    'Jayapura': 7,
  };

  return estimasi[kota] ?? 5;
}

void main() {
  final volumetrik = beratVolumetrik(45, 30, 25);

  final tertagih = beratTertagih(aktual: 12.4, volumetrik: volumetrik);

  final ongkir = hitungOngkir(
    berat: tertagih,
    tarifPerKg: 8500,
    asuransi: false,
    nilaiBarang: 2500000,
  );

  print('Berat tertagih : ${tertagih.toStringAsFixed(2)} kg');
  print('Ongkos kirim : ${rupiah(ongkir)}');

  print('Estimasi sampai : ${estimasiHariSampai('Surabaya')} hari');
}
