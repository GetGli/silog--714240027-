import 'package:silog_app/model/barang.dart';
import 'package:silog_app/model/gudang.dart';
import 'package:silog_app/model/pengiriman.dart';
import 'package:silog_app/model/pelanggan.dart';

void main() {
  // ============================================================
  // 1. PENGUJIAN KELAS BARANG
  // ============================================================
  print('=== PENGUJIAN BARANG ===');

  final barang = Barang(
    kode: 'BRG-001',
    nama: 'Beras Premium',
    satuan: 'kg',
    hargaSatuan: 15000,
    beratKg: 5,
  );

  final kaos = Barang.dariPemindaian('B-2048;Kaos Katun;85000');

  print('Hasil pemindaian: $kaos');
  print(barang);
  print('Harga satuan: Rp${barang.hargaSatuan}');
  print('Nilai 3 unit: Rp${barang.nilaiTotal(3)}');

  barang.hargaSatuan = 16000;

  print('Harga setelah diubah: Rp${barang.hargaSatuan}');
  print(
    'Nilai 3 unit setelah perubahan: '
    'Rp${barang.nilaiTotal(3)}',
  );

  // ============================================================
  // 2. PENGUJIAN KELAS GUDANG
  // ============================================================
  print('\n=== PENGUJIAN GUDANG ===');

  final gudangBandung = Gudang(
    kode: 'GD-BDG',
    nama: 'Gudang Utama Bandung',
    kota: 'Bandung',
    kapasitas: 500,
  );

  gudangBandung.terimaBarang(barang, 120);
  gudangBandung.terimaBarang(kaos, 300);

  print(gudangBandung);
  print('Rincian stok: ${gudangBandung.stok}');
  print('Total stok: ${gudangBandung.totalStok}');
  print('Apakah gudang penuh? ${gudangBandung.penuh}');

  gudangBandung.keluarkanBarang(barang, 10);

  print('Stok setelah pengeluaran: ${gudangBandung.stok}');
  print('Total stok terbaru: ${gudangBandung.totalStok}');

  // Uji penolakan jika jumlah barang melebihi stok.
  try {
    gudangBandung.keluarkanBarang(barang, 9999);
  } on StateError catch (e) {
    print('Ditolak: ${e.message}');
  }

  // ============================================================
  // 3. PENGUJIAN KELAS PELANGGAN
  // ============================================================
  print('\n=== PENGUJIAN PELANGGAN ===');

  final pelanggan = Pelanggan(
    kode: 'PLG-001',
    nama: 'Andi Saputra',
    nomorTelepon: '081234567890',
    alamat: 'Jl. Contoh No. 123, Kecamatan Andir, Kota Bandung, Jawa Barat',
  );

  print(pelanggan);
  print('Alamat ringkas: ${pelanggan.alamatRingkas()}');
  print(
    'Panjang alamat ringkas: '
    '${pelanggan.alamatRingkas().length} karakter',
  );

  // ============================================================
  // 4. PENGUJIAN KELAS PENGIRIMAN
  // ============================================================
  print('\n=== PENGUJIAN PENGIRIMAN ===');

  final pengiriman = Pengiriman.baru(
    resi: 'SLG-2026-0007',
    asal: gudangBandung,
    kotaTujuan: 'Surabaya',
    barang: barang,
    pelanggan: pelanggan,
    jumlah: 10,
  );

  print('Rincian pengiriman: $pengiriman');
  print('Nilai barang: Rp${pengiriman.nilaiBarang.toStringAsFixed(0)}');
  print('Tanggal kirim: ${pengiriman.tanggalKirim}');
  print('Status awal: ${pengiriman.status}');

  // Keluarkan stok dari gudang untuk pengiriman.
  gudangBandung.keluarkanBarang(pengiriman.barang, pengiriman.jumlah);

  print('Stok setelah pengiriman: ${gudangBandung.stok}');
  print('Total stok setelah pengiriman: ${gudangBandung.totalStok}');

  // Uji perubahan status ke tahap berikutnya.
  pengiriman.ubahStatus('Dalam Perjalanan');

  print('Status terbaru: ${pengiriman.status}');

  // Uji penolakan perubahan status mundur.
  try {
    pengiriman.ubahStatus('Draft');
  } on StateError catch (e) {
    print('Ditolak: ${e.message}');
  }

  print('\n=== SELURUH PENGUJIAN SELESAI ===');
}
