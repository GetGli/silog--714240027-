import 'dart:async';

import 'package:flutter/material.dart';

import 'data/preferensi.dart';
import 'tampilan/daftar_pengiriman_page.dart';

void main() => runApp(const SiLogApp());

class SiLogApp extends StatefulWidget {
  const SiLogApp({super.key});

  @override
  State<SiLogApp> createState() => _SiLogAppState();
}

class _SiLogAppState extends State<SiLogApp> {
  final _preferensi = Preferensi();

  bool _modeGelap = false;
  bool _memuatPreferensi = true;

  @override
  void initState() {
    super.initState();
    unawaited(_muatPreferensi());
  }

  Future<void> _muatPreferensi() async {
    final modeGelap = await _preferensi.modeGelap();

    if (!mounted) return;

    setState(() {
      _modeGelap = modeGelap;
      _memuatPreferensi = false;
    });
  }

  Future<void> _ubahModeGelap(bool aktif) async {
    await _preferensi.setModeGelap(aktif);

    if (!mounted) return;

    setState(() {
      _modeGelap = aktif;
    });
  }

  ThemeData _buatTema(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1B5E20),
        brightness: brightness,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiLog',
      debugShowCheckedModeBanner: false,
      theme: _buatTema(Brightness.light),
      darkTheme: _buatTema(Brightness.dark),
      themeMode: _modeGelap ? ThemeMode.dark : ThemeMode.light,
      home: _memuatPreferensi
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : DaftarPengirimanPage(
              modeGelap: _modeGelap,
              onModeGelapChanged: _ubahModeGelap,
            ),
    );
  }
}
