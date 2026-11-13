import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/stok.dart';

class FormStokPage extends StatefulWidget {
  final List<Stok> daftarSaatIni;
  final String kodeGudang;

  const FormStokPage({
    super.key,
    required this.daftarSaatIni,
    required this.kodeGudang,
  });

  @override
  State<FormStokPage> createState() => _FormStokPageState();
}

class _FormStokPageState extends State<FormStokPage> {
  final _formKey = GlobalKey<FormState>();

  final _kodeBarangC = TextEditingController();
  final _namaBarangC = TextEditingController();
  final _kodeGudangC = TextEditingController();
  final _jumlahC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _kodeGudangC.text = widget.kodeGudang;
  }

  @override
  void dispose() {
    _kodeBarangC.dispose();
    _namaBarangC.dispose();
    _kodeGudangC.dispose();
    _jumlahC.dispose();
    super.dispose();
  }

  String? _wajib(String? v, String label) {
    if (v == null || v.trim().isEmpty) {
      return '$label wajib diisi';
    }

    return null;
  }

  String? _validasiKodeBarang(String? v) {
    final dasar = _wajib(v, 'Kode barang');

    if (dasar != null) return dasar;

    final kode = v!.trim().toUpperCase();

    final sudahAda = widget.daftarSaatIni.any(
      (stok) => stok.kodeBarang.toUpperCase() == kode,
    );

    if (sudahAda) {
      return 'Kode barang sudah digunakan';
    }

    return null;
  }

  String? _validasiJumlah(String? v) {
    final dasar = _wajib(v, 'Jumlah');

    if (dasar != null) return dasar;

    final jumlah = int.tryParse(v!.trim());

    if (jumlah == null) {
      return 'Jumlah harus berupa bilangan bulat';
    }

    if (jumlah <= 0) {
      return 'Jumlah harus lebih dari 0';
    }

    return null;
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final stok = Stok(
      kodeBarang: _kodeBarangC.text.trim().toUpperCase(),
      namaBarang: _namaBarangC.text.trim(),
      kodeGudang: _kodeGudangC.text.trim().toUpperCase(),
      jumlah: int.parse(_jumlahC.text.trim()),
      diperbaruiPada: DateTime.now(),
    );

    Navigator.pop(context, stok);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Stok Barang')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _kodeBarangC,
              decoration: const InputDecoration(
                labelText: 'Kode Barang',
                hintText: 'Contoh: BRG-001',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: _validasiKodeBarang,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _namaBarangC,
              decoration: const InputDecoration(
                labelText: 'Nama Barang',
                hintText: 'Contoh: Laptop Lenovo',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajib(v, 'Nama barang'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _kodeGudangC,
              decoration: const InputDecoration(
                labelText: 'Kode Gudang',
                hintText: 'Contoh: GD-BDG',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (v) => _wajib(v, 'Kode gudang'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _jumlahC,
              decoration: const InputDecoration(
                labelText: 'Jumlah Stok',
                hintText: 'Contoh: 25',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _validasiJumlah,
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save),
              label: const Text('Simpan Stok'),
            ),
          ],
        ),
      ),
    );
  }
}
