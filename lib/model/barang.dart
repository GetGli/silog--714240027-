class Barang {
  final String kode;
  final String nama;
  final String satuan;
  double _hargaSatuan;
  double beratKg;

  Barang({
    required this.kode,
    required this.nama,
    required double hargaSatuan,
    this.satuan = 'pcs',
    this.beratKg = 0,
  }) : _hargaSatuan = hargaSatuan {
    if (hargaSatuan < 0) {
      throw ArgumentError('Harga satuan tidak boleh negatif.');
    }

    if (beratKg < 0) {
      throw ArgumentError('Berat barang tidak boleh negatif.');
    }
  }

  factory Barang.dariPemindaian(String baris) {
    final bagian = baris.split(';');

    if (bagian.length != 3) {
      throw FormatException('Format data barang tidak valid.');
    }

    final harga = double.tryParse(bagian[2]);

    if (harga == null) {
      throw FormatException('Harga barang harus berupa angka.');
    }

    return Barang(kode: bagian[0], nama: bagian[1], hargaSatuan: harga);
  }

  double get hargaSatuan => _hargaSatuan;

  set hargaSatuan(double nilai) {
    if (nilai < 0) {
      throw ArgumentError('Harga satuan tidak boleh negatif.');
    }

    _hargaSatuan = nilai;
  }

  double nilaiTotal(int jumlah) {
    if (jumlah < 0) {
      throw ArgumentError('Jumlah barang tidak boleh negatif.');
    }

    return _hargaSatuan * jumlah;
  }

  @override
  String toString() {
    return 'Barang(kode: $kode, nama: $nama, '
        'satuan: $satuan, hargaSatuan: '
        '${_hargaSatuan.toStringAsFixed(0)}, '
        'beratKg: $beratKg)';
  }
}
