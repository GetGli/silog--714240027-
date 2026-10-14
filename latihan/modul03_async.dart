// ignore_for_file: avoid_print
class ResiTidakDitemukan implements Exception {
  final String resi;

  ResiTidakDitemukan(this.resi);

  @override
  String toString() => 'Resi $resi tidak ditemukan pada data pelacakan.';
}

final Map<String, String> basisStatusKiriman = {
  'SLG-001': 'Kiriman sedang dalam perjalanan menuju Bandung.',
  'SLG-002': 'Kiriman sedang dalam perjalanan menuju Surabaya.',
  'SLG-003': 'Kiriman telah tiba di gudang transit Makassar.',
  'SLG-004': 'Kiriman sedang diproses di gudang Surabaya.',
  'SLG-005': 'Kiriman sedang dalam perjalanan menuju Jayapura.',
};

Future<String> ambilStatusKiriman(String resi) async {
  await Future.delayed(const Duration(seconds: 2));

  final status = basisStatusKiriman[resi];

  if (status == null) {
    throw ResiTidakDitemukan(resi);
  }

  return status;
}

Future<double> ambilOngkir(String resi) async {
  await Future.delayed(const Duration(seconds: 1));

  return 105400;
}

Future<void> pantauBanyakResi(List<String> daftarResi) async {
  final resiGagal = <String>[];

  await Future.wait(
    daftarResi.map((resi) async {
      try {
        final status = await ambilStatusKiriman(resi);
        print('$resi -> $status');
      } on ResiTidakDitemukan catch (e) {
        resiGagal.add(resi);
        print('Peringatan: $e');
      } catch (e) {
        resiGagal.add(resi);
        print('Kesalahan saat memantau $resi: $e');
      }
    }),
  );

  if (resiGagal.isEmpty) {
    print('Semua ${daftarResi.length} resi berhasil dipantau.');
  } else {
    print('${resiGagal.length} resi gagal: ${resiGagal.join(', ')}');
  }
}

Future<void> bandingkanWaktu() async {
  final mulai = DateTime.now();

  final hasil = await Future.wait([
    ambilStatusKiriman('SLG-001'),
    ambilOngkir('SLG-001'),
  ]);

  final durasi = DateTime.now().difference(mulai);

  print('Status : ${hasil[0]}');
  print('Ongkir : ${hasil[1]}');
  print('Durasi total: ${durasi.inMilliseconds} ms');
}

Future<void> main() async {
  print('1. Permintaan data dikirim...');

  final mulaiBerurutan = DateTime.now();

  try {
    final status = await ambilStatusKiriman('SLG-002');
    print('2. $status');

    final ongkir = await ambilOngkir('SLG-002');

    final durasiBerurutan =
        DateTime.now().difference(mulaiBerurutan);

    print('3. Ongkos kirim: Rp${ongkir.toStringAsFixed(0)}');
    print(
      'Durasi berurutan: ${durasiBerurutan.inMilliseconds} ms',
    );
  } on FormatException catch (e) {
    print('Kesalahan format: ${e.message}');
  } catch (e) {
    print('Gagal mengambil data: $e');
  }

  print('4. Proses selesai.');
  await bandingkanWaktu();
  print('\n--- Skenario 1: Semua Resi Sah ---');

  await pantauBanyakResi([
    'SLG-001',
    'SLG-002',
    'SLG-003',
    'SLG-004',
    'SLG-005',
  ]);

  print('\n--- Skenario 2: Ada Resi Tidak Sah ---');

  await pantauBanyakResi(['SLG-001', 'SLG-999', 'SLG-003']);
}
