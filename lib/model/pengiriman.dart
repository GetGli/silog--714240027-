import 'barang.dart';
import 'gudang.dart';
import 'pelanggan.dart';

class Pengiriman {
  final String resi;
  final Gudang asal;
  final String kotaTujuan;
  final Barang barang;
  final Pelanggan pelanggan;
  final int jumlah;
  final DateTime tanggalKirim;

  String _status;

  static const List<String> _daftarStatus = [
    'Draft',
    'Menunggu Pickup',
    'Dalam Perjalanan',
    'Tiba di Kota Tujuan',
    'Diterima',
  ];

  Pengiriman({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.pelanggan,
    required this.jumlah,
    required this.tanggalKirim,
    String status = 'Draft',
  }) : _status = status {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah pengiriman harus lebih besar dari nol.');
    }

    if (!_daftarStatus.contains(status)) {
      throw ArgumentError('Status pengiriman tidak dikenal.');
    }
  }

  Pengiriman.baru({
    required String resi,
    required Gudang asal,
    required String kotaTujuan,
    required Barang barang,
    required Pelanggan pelanggan,
    required int jumlah,
  }) : this(
         resi: resi,
         asal: asal,
         kotaTujuan: kotaTujuan,
         barang: barang,
         pelanggan: pelanggan,
         jumlah: jumlah,
         tanggalKirim: DateTime.now(),
         status: 'Menunggu Pickup',
       );

  String get status => _status;

  double get nilaiBarang => barang.nilaiTotal(jumlah);

  void ubahStatus(String statusBaru) {
    if (!_daftarStatus.contains(statusBaru)) {
      throw ArgumentError('Status pengiriman tidak dikenal.');
    }

    final indeksSaatIni = _daftarStatus.indexOf(_status);
    final indeksBaru = _daftarStatus.indexOf(statusBaru);

    if (indeksBaru < indeksSaatIni) {
      throw StateError(
        'Status tidak boleh mundur dari $_status ke $statusBaru.',
      );
    }

    _status = statusBaru;
  }

  @override
  String toString() {
    return 'Pengiriman $resi: ${barang.nama} x $jumlah, '
        'pelanggan: ${pelanggan.nama}, '
        '${asal.kota} -> $kotaTujuan, status: $_status';
  }
}
