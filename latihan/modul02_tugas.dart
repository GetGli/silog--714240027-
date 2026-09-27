String tentukanKategori(double berat) {
  if (berat <= 5) {
    return 'Paket Kecil';
  } else if (berat <= 20) {
    return 'Paket Sedang';
  } else {
    return 'Kargo';
  }
}

double hitungTotalBerat(List<Map<String, Object>> kiriman) {
  double total = 0;

  for (final item in kiriman) {
    total += item['berat'] as double;
  }

  return total;
}

double hitungRataRataBerat(List<Map<String, Object>> kiriman) {
  final total = hitungTotalBerat(kiriman);
  return total / kiriman.length;
}

Map<String, Object> cariKirimanTerberat(List<Map<String, Object>> kiriman) {
  Map<String, Object> terberat = kiriman.first;

  for (final item in kiriman) {
    final beratItem = item['berat'] as double;
    final beratTerberat = terberat['berat'] as double;

    if (beratItem > beratTerberat) {
      terberat = item;
    }
  }

  return terberat;
}

Map<String, Object> cariKirimanTeringan(List<Map<String, Object>> kiriman) {
  Map<String, Object> teringan = kiriman.first;

  for (final item in kiriman) {
    final beratItem = item['berat'] as double;
    final beratTeringan = teringan['berat'] as double;

    if (beratItem < beratTeringan) {
      teringan = item;
    }
  }

  return teringan;
}

Map<String, int> hitungJumlahKategori(List<Map<String, Object>> kiriman) {
  final jumlahKategori = <String, int>{
    'Paket Kecil': 0,
    'Paket Sedang': 0,
    'Kargo': 0,
  };

  for (final item in kiriman) {
    final berat = item['berat'] as double;
    final kategori = tentukanKategori(berat);

    jumlahKategori[kategori] = (jumlahKategori[kategori] ?? 0) + 1;
  }

  return jumlahKategori;
}

void main() {
  final List<Map<String, Object>> kiriman = [
    {'resi': 'SLG-001', 'kota': 'Bandung', 'berat': 3.0},
    {'resi': 'SLG-002', 'kota': 'Surabaya', 'berat': 12.5},
    {'resi': 'SLG-003', 'kota': 'Makassar', 'berat': 7.2},
    {'resi': 'SLG-004', 'kota': 'Surabaya', 'berat': 4.8},
    {'resi': 'SLG-005', 'kota': 'Jayapura', 'berat': 18.0},
    {'resi': 'SLG-006', 'kota': 'Bandung', 'berat': 10.0},
    {'resi': 'SLG-007', 'kota': 'Makassar', 'berat': 5.5},
    {'resi': 'SLG-008', 'kota': 'Jayapura', 'berat': 25.0},
  ];

  final totalBerat = hitungTotalBerat(kiriman);
  final rataRataBerat = hitungRataRataBerat(kiriman);
  final terberat = cariKirimanTerberat(kiriman);
  final teringan = cariKirimanTeringan(kiriman);
  final jumlahKategori = hitungJumlahKategori(kiriman);

  print('--- Rekapitulasi Kiriman ---');
  print('Total berat : ${totalBerat.toStringAsFixed(2)} kg');
  print('Rata-rata berat : ${rataRataBerat.toStringAsFixed(2)} kg');

  print(
    'Kiriman terberat : '
    '${terberat['resi']} - '
    '${terberat['berat']} kg',
  );

  print(
    'Kiriman teringan : '
    '${teringan['resi']} - '
    '${teringan['berat']} kg',
  );

  print('\n--- Jumlah per Kategori ---');
  print('Paket Kecil : ${jumlahKategori['Paket Kecil']} kiriman');
  print('Paket Sedang : ${jumlahKategori['Paket Sedang']} kiriman');
  print('Kargo : ${jumlahKategori['Kargo']} kiriman');
}
