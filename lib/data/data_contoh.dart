import '../model/barang.dart';
import '../model/gudang.dart';
import '../model/pelanggan.dart';
import '../model/pengiriman.dart';

// Data gudang asal
final gudangBandung = Gudang(
  kode: 'GD-BDG',
  nama: 'Gudang Utama Bandung',
  kota: 'Bandung',
);

// Data pelanggan
final pelangganSurabaya = Pelanggan(
  kode: 'PLG-0001',
  nama: 'Andi Pratama',
  nomorTelepon: '081234567801',
  alamat: 'Jl. Diponegoro No. 10, Surabaya',
);

final pelangganMakassar = Pelanggan(
  kode: 'PLG-0002',
  nama: 'Budi Santoso',
  nomorTelepon: '081234567802',
  alamat: 'Jl. Ahmad Yani No. 25, Makassar',
);

final pelangganMedan = Pelanggan(
  kode: 'PLG-0003',
  nama: 'Citra Lestari',
  nomorTelepon: '081234567803',
  alamat: 'Jl. Gatot Subroto No. 15, Medan',
);

// Data contoh pengiriman
final List<Pengiriman> dataPengiriman = [
  Pengiriman(
    resi: 'SLG-2026-0001',
    asal: gudangBandung,
    kotaTujuan: 'Surabaya',
    barang: Barang(
      kode: 'B-1024',
      nama: 'Sepatu Lari Pria',
      hargaSatuan: 450000,
    ),
    pelanggan: pelangganSurabaya,
    jumlah: 10,
    tanggalKirim: DateTime(2026, 9, 8),
    status: 'Dalam Perjalanan',
  ),
  Pengiriman(
    resi: 'SLG-2026-0002',
    asal: gudangBandung,
    kotaTujuan: 'Makassar',
    barang: Barang(kode: 'B-2048', nama: 'Kaos Katun', hargaSatuan: 85000),
    pelanggan: pelangganMakassar,
    jumlah: 120,
    tanggalKirim: DateTime(2026, 9, 9),
    status: 'Menunggu Pickup',
  ),
  Pengiriman(
    resi: 'SLG-2026-0003',
    asal: gudangBandung,
    kotaTujuan: 'Medan',
    barang: Barang(kode: 'B-3072', nama: 'Tas Ransel', hargaSatuan: 275000),
    pelanggan: pelangganMedan,
    jumlah: 35,
    tanggalKirim: DateTime(2026, 9, 10),
    status: 'Diterima',
  ),
];
