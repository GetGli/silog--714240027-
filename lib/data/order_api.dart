import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../model/order.dart';

class GagalApi implements Exception {
  final String pesan;
  final int? kode;
  GagalApi(this.pesan, {this.kode});

  @override
  String toString() => pesan;
}

class OrderApi {
  // Alamat ini nanti akan diubah sementara saat pengujian jalur gagal (Langkah E.4)
  static const _basis = 'https://jsonplaceholder.typicode.com';
  static const _batasWaktu = Duration(seconds: 12);

  final http.Client _client;
  OrderApi({http.Client? client}) : _client = client ?? http.Client();

  /// Memetakan kode status HTTP 4xx dan 5xx menjadi pesan informatif
  GagalApi _petakanStatusError(int statusCode, String aksi) {
    if (statusCode == 400) {
      return GagalApi('Permintaan tidak sah, periksa data input', kode: 400);
    } else if (statusCode == 401) {
      return GagalApi('Sesi tidak sah, silakan masuk kembali', kode: 401);
    } else if (statusCode == 404) {
      return GagalApi('Data order tidak ditemukan', kode: 404);
    } else if (statusCode >= 500) {
      return GagalApi(
        'Server sedang bermasalah, coba beberapa saat lagi',
        kode: statusCode,
      );
    }
    return GagalApi('Gagal $aksi (Kode: $statusCode)', kode: statusCode);
  }

  /// GET: Mengambil daftar order dari layanan web
  Future<List<Order>> ambilDaftar({int limit = 10}) async {
    final url = Uri.parse('$_basis/posts?_limit=$limit');
    try {
      final res = await _client.get(url).timeout(_batasWaktu);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List<dynamic>;
        return data
            .map((e) => Order.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw _petakanStatusError(res.statusCode, 'mengambil daftar order');
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on http.ClientException {
      throw GagalApi('Tidak dapat terhubung ke server, periksa koneksi Anda');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis, periksa jaringan Anda');
    } on FormatException {
      throw GagalApi('Format data dari server tidak sesuai');
    }
  }

  /// POST: Mengirim data order baru ke layanan web
  Future<Order> kirimOrder(Order order) async {
    final url = Uri.parse('$_basis/posts');
    try {
      final res = await _client
          .post(
            url,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(order.toJson()),
          )
          .timeout(_batasWaktu);

      if (res.statusCode == 201 || res.statusCode == 200) {
        return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      }
      throw _petakanStatusError(res.statusCode, 'mengirim order');
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on http.ClientException {
      throw GagalApi('Tidak dapat terhubung ke server saat mengirim order');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis saat mengirim order');
    } on FormatException {
      throw GagalApi('Format respons server tidak valid');
    }
  }

  /// PUT (Tugas Praktikum No. 2): Memperbarui data order berdasarkan ID
  Future<Order> perbaruiOrder(Order order) async {
    if (order.id == null) {
      throw GagalApi('ID order tidak valid untuk diperbarui', kode: 400);
    }
    final url = Uri.parse('$_basis/posts/${order.id}');
    try {
      final res = await _client
          .put(
            url,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(order.toJson()),
          )
          .timeout(_batasWaktu);

      if (res.statusCode == 200) {
        return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      }
      throw _petakanStatusError(res.statusCode, 'memperbarui order');
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on http.ClientException {
      throw GagalApi('Tidak dapat terhubung ke server saat memperbarui order');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis saat memperbarui order');
    } on FormatException {
      throw GagalApi('Format respons pembaruan tidak valid');
    }
  }

  /// DELETE (Tugas Praktikum No. 2): Menghapus data order berdasarkan ID
  Future<void> hapusOrder(int id) async {
    final url = Uri.parse('$_basis/posts/$id');
    try {
      final res = await _client.delete(url).timeout(_batasWaktu);

      if (res.statusCode == 200 || res.statusCode == 204) {
        return;
      }
      throw _petakanStatusError(res.statusCode, 'menghapus order');
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on http.ClientException {
      throw GagalApi('Tidak dapat terhubung ke server saat menghapus order');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis saat menghapus order');
    }
  }

  void tutup() => _client.close();
}