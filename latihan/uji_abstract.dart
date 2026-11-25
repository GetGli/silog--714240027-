
import 'package:silog_app/layanan/layanan_pengiriman.dart';

void main() {
  final layanan = LayananPengiriman(
    kodeLayanan: 'TEST',
    jarakKm: 100,
    beratKg: 50,
  );

  print(layanan);
}
