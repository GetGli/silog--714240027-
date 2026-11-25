import 'package:silog_app/layanan/layanan_pengiriman.dart';
import 'package:silog_app/layanan/moda.dart';

bool memilikiTerasuransi(Object objek) {
  return objek is Terasuransi;
}

void main() {
  final List<LayananPengiriman> daftarLayanan = [
    PengirimanTruk(kodeLayanan: 'TRK-REG', jarakKm: 780, beratKg: 1200),
    PengirimanTruk(
      kodeLayanan: 'TRK-EXP',
      jarakKm: 780,
      beratKg: 1200,
      ekspres: true,
    ),
    PengirimanKeretaApi(
      kodeLayanan: 'KA-CARGO',
      jarakKm: 780,
      beratKg: 1200,
      stasiunAsal: 'Kiaracondong',
      stasiunTujuan: 'Pasar Turi',
    ),
    PengirimanKapal(
      kodeLayanan: 'KPL-PETI',
      jarakKm: 1450,
      beratKg: 1200,
      volumeM3: 8.5,
    ),
    PengirimanUdara(
      kodeLayanan: 'UDR-REG',
      jarakKm: 1450,
      beratKg: 8,
      panjangCm: 60,
      lebarCm: 40,
      tinggiCm: 30,
    ),
  ];

  print('=== Perbandingan Layanan Pengiriman ===');

  for (final layanan in daftarLayanan) {
    print(layanan.ringkasan());
  }

  // Urutkan layanan berdasarkan tarif, dari termurah ke termahal.
  daftarLayanan.sort((a, b) => a.hitungTarif().compareTo(b.hitungTarif()));

  print('\nLayanan termurah : ${daftarLayanan.first.kodeLayanan}');

  // Cari layanan dengan estimasi hari paling sedikit.
  print(
    'Layanan tercepat : '
    '${daftarLayanan.reduce((a, b) => a.estimasiHari() <= b.estimasiHari() ? a : b).kodeLayanan}',
  );

  // Pengujian mixin Terlacak.
  final truk = daftarLayanan.whereType<PengirimanTruk>().first;

  truk.catatPosisi('Gudang Utama Bandung');
  truk.catatPosisi('Rest Area KM 207');
  truk.catatPosisi('Gudang Transit Semarang');

  print('\nRiwayat posisi ${truk.kodeLayanan}:');

  for (final riwayat in truk.riwayat) {
    print(' $riwayat');
  }

  print('Posisi terakhir: ${truk.posisiTerakhir()}');

  // Pengujian mixin Terasuransi.
  print('\n=== Pengujian Mixin Terasuransi ===');

  final kereta = daftarLayanan.whereType<PengirimanKeretaApi>().first;
  final kapal = daftarLayanan.whereType<PengirimanKapal>().first;
  final udara = daftarLayanan.whereType<PengirimanUdara>().first;

  print(
    'PengirimanTruk memiliki Terasuransi? '
    '${memilikiTerasuransi(truk)}',
  );
  print(
    'PengirimanKeretaApi memiliki Terasuransi? '
    '${memilikiTerasuransi(kereta)}',
  );
  print(
    'PengirimanKapal memiliki Terasuransi? '
    '${memilikiTerasuransi(kapal)}',
  );
  print(
    'PengirimanUdara memiliki Terasuransi? '
    '${memilikiTerasuransi(udara)}',
  );

  const nilaiBarang = 10000000.0;

  print(
    'Premi asuransi kapal: '
    'Rp${kapal.hitungPremi(nilaiBarang).toStringAsFixed(0)}',
  );
  print(
    'Premi asuransi udara: '
    'Rp${udara.hitungPremi(nilaiBarang).toStringAsFixed(0)}',
  );
}
