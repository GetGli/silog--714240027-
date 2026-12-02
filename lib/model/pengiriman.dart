import 'dart:typed_data';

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

  // Tugas Praktikum 2: Data koordinat saat status berubah menjadi Diterima
  double? latitudeDiterima;
  double? longitudeDiterima;
  double? ketelitianDiterima;
  DateTime? waktuDiterima;

  // Tugas Praktikum 3: Data foto bukti serah terima
  Uint8List? fotoBuktiBytes;
  String? namaFileFoto;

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
    this.latitudeDiterima,
    this.longitudeDiterima,
    this.ketelitianDiterima,
    this.waktuDiterima,
    this.fotoBuktiBytes,
    this.namaFileFoto,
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

  bool get punyaKoordinatDiterima =>
      latitudeDiterima != null && longitudeDiterima != null;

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

  void catatPenerimaan({
    required double latitude,
    required double longitude,
    double? ketelitian,
  }) {
    ubahStatus('Diterima');
    latitudeDiterima = latitude;
    longitudeDiterima = longitude;
    ketelitianDiterima = ketelitian;
    waktuDiterima = DateTime.now();
  }

  void simpanFotoBukti(Uint8List bytes, {String? namaFile}) {
    fotoBuktiBytes = bytes;
    namaFileFoto = namaFile;
  }

  @override
  String toString() {
    return 'Pengiriman $resi: ${barang.nama} x $jumlah, '
        'pelanggan: ${pelanggan.nama}, '
        '${asal.kota} -> $kotaTujuan, status: $_status';
  }
}