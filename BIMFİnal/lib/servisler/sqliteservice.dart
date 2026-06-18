import 'package:flutter/foundation.dart' show kIsWeb;

import '../modeller/dersmodeli.dart';
import '../modeller/ogrencimodeli.dart';
import '../modeller/planmodeli.dart';

// Conditional import for sqflite (only used on mobile)
import 'sqliteservice_mobile.dart' if (dart.library.html) 'sqliteservice_web.dart'
    as platform;

class SqliteService {
  static bool _initialized = false;

  static Future<void> get database async {
    if (_initialized) return;
    await platform.SqliteServicePlatform.initialize();
    _initialized = true;
  }

  // --- Öğrenci ---

  static Future<OgrenciModeli?> ogrenciGetir() async {
    await database;
    return platform.SqliteServicePlatform.ogrenciGetir();
  }

  static Future<void> ogrenciGuncelle(OgrenciModeli ogrenci) async {
    await database;
    return platform.SqliteServicePlatform.ogrenciGuncelle(ogrenci);
  }

  static Future<void> fotoYoluGuncelle(String yol) async {
    final ogrenci = await ogrenciGetir();
    if (ogrenci == null) return;
    await ogrenciGuncelle(ogrenci.copyWith(fotoYolu: yol));
  }

  // --- Planlar ---

  static Future<List<PlanModeli>> planlariGetir() async {
    await database;
    return platform.SqliteServicePlatform.planlariGetir();
  }

  static Future<List<PlanModeli>> guneGorePlanGetir(String gun) async {
    await database;
    return platform.SqliteServicePlatform.guneGorePlanGetir(gun);
  }

  static Future<int> planEkle(PlanModeli plan) async {
    await database;
    return platform.SqliteServicePlatform.planEkle(plan);
  }

  static Future<void> planSil(int id) async {
    await database;
    return platform.SqliteServicePlatform.planSil(id);
  }

  // --- Favoriler ---

  static Future<List<String>> favoriIdleriGetir() async {
    await database;
    return platform.SqliteServicePlatform.favoriIdleriGetir();
  }

  static Future<bool> favoriMi(String dersId) async {
    await database;
    return platform.SqliteServicePlatform.favoriMi(dersId);
  }

  static Future<void> favoriToggle(DersModeli ders) async {
    await database;
    return platform.SqliteServicePlatform.favoriToggle(ders);
  }

  static Future<List<Map<String, dynamic>>> favorileriGetir() async {
    await database;
    return platform.SqliteServicePlatform.favorileriGetir();
  }

  // --- Ders Önbellek (offline) ---

  static Future<void> dersleriOnbellegeKaydet(List<DersModeli> dersler) async {
    await database;
    return platform.SqliteServicePlatform.dersleriOnbellegeKaydet(dersler);
  }

  static Future<List<DersModeli>> onbellektenDersleriGetir() async {
    await database;
    return platform.SqliteServicePlatform.onbellektenDersleriGetir();
  }
}
