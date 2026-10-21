import '../lib/model/gudang.dart';

void main() {
  final gudang = Gudang(
    kode: 'GD-TEST',
    nama: 'Gudang Uji',
    kota: 'Bandung',
  );

  print(gudang._stok);
}