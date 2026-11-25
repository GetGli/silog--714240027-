import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/order.dart';

class OrderCache {
  static final OrderCache _instance = OrderCache._internal();
  factory OrderCache() => _instance;
  OrderCache._internal();

  Database? _db;
  final _store = intMapStoreFactory.store('orders_web_cache');

  Future<Database> get _database async {
    if (_db != null) return _db!;
    if (kIsWeb) {
      // Penyimpanan lokal berbasis IndexedDB saat dijalankan di Chrome
      _db = await databaseFactoryWeb.openDatabase('silog_order_cache.db');
    } else {
      // Penyimpanan lokal berbasis berkas saat dijalankan di Android/Windows
      final dir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dir.path, 'silog_order_cache.db');
      _db = await databaseFactoryIo.openDatabase(dbPath);
    }
    return _db!;
  }

  /// Menyimpan daftar order terbaru dari server ke penyimpanan lokal
  Future<void> simpanSemua(List<Order> daftar) async {
    final db = await _database;
    await db.transaction((txn) async {
      await _store.delete(txn);
      for (final item in daftar) {
        await _store.add(txn, item.toJson());
      }
    });
  }

  /// Mengambil daftar order terakhir yang tersimpan secara lokal
  Future<List<Order>> ambilSemua() async {
    final db = await _database;
    final records = await _store.find(db);
    return records.map((snap) => Order.fromJson(snap.value)).toList();
  }

  /// Menghapus seluruh cache lokal (berguna saat menguji kondisi cache kosong)
  Future<void> kosongkan() async {
    final db = await _database;
    await _store.delete(db);
  }
}