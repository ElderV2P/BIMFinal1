import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'ekranlar/anaekran.dart';
import 'ekranlar/detayekrani.dart';
import 'ekranlar/kategoriekrani.dart';
import 'ekranlar/dersgirisekrani.dart';
import 'ekranlar/dersduzenleekrani.dart';
import 'ekranlar/programekrani.dart';
import 'ekranlar/istatistikekrani.dart';
import 'ekranlar/profilekrani.dart';
import 'ekranlar/hakkindaekrani.dart';
import 'ekranlar/splashekrani.dart';
import 'servisler/firebaseservice.dart';
import 'servisler/sharedpreferencesservice.dart';
import 'servisler/sqliteservice.dart';
import 'servisler/supabaseservice.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SQLite (veya web'de in-memory) başlat
  await SqliteService.database;

  // Firebase başlat
  try {
    await FirebaseService.baslat();
    await FirebaseService.ornekVerileriEkle();
  } catch (e) {
    debugPrint('Firebase başlatılamadı: $e');
  }

  // Supabase başlat
  try {
    await SupabaseService.baslat();
  } catch (e) {
    debugPrint('Supabase başlatılamadı: $e');
  }

  final karanlikTema = await SharedPreferencesService.karanlikTemaMi();
  runApp(AkademikPlanlamaApp(baslangicKaranlikTema: karanlikTema));
}

class AkademikPlanlamaApp extends StatefulWidget {
  final bool baslangicKaranlikTema;

  const AkademikPlanlamaApp({
    super.key,
    required this.baslangicKaranlikTema,
  });

  @override
  State<AkademikPlanlamaApp> createState() => _AkademikPlanlamaAppState();
}

class _AkademikPlanlamaAppState extends State<AkademikPlanlamaApp> {
  late bool _karanlikTema;

  @override
  void initState() {
    super.initState();
    _karanlikTema = widget.baslangicKaranlikTema;
  }

  Future<void> _temaDegistir(bool deger) async {
    setState(() => _karanlikTema = deger);
    await SharedPreferencesService.karanlikTemaKaydet(deger);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Akademik Planlama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 2),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 2),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      themeMode: _karanlikTema ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashEkrani(),
        '/ana': (_) => AnaEkran(
              karanlikTema: _karanlikTema,
              temaDegistir: _temaDegistir,
            ),
        '/detay': (_) => const DetayEkrani(),
        '/kategoriler': (_) => const KategoriEkrani(),
        '/ders-ekle': (_) => const DersGirisEkrani(),
        '/ders-duzenle': (_) => const DersDuzenleEkrani(),
        '/program': (_) => const ProgramEkrani(),
        '/istatistikler': (_) => const IstatistikEkrani(),
        '/profil': (_) => const ProfilEkrani(),
        '/hakkinda': (_) => const HakkindaEkrani(),
      },
    );
  }
}
