import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../modeller/dersmodeli.dart';
import '../modeller/ogrencimodeli.dart';
import '../modeller/planmodeli.dart';

class SqliteServicePlatform {
  static Database? _database;
  static const _dbName = 'akademik_planlama.db';
  static const _ogrenciTablo = 'ogrenci';
  static const _planTablo = 'planlar';
  static const _favoriTablo = 'favoriler';
  static const _onbellekTablo = 'ders_onbellek';

  static Future<void> initialize() async {
    if (_database != null) return;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _tablolariOlustur(db);
        await _varsayilanVerileriEkle(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $_planTablo (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              ders_adi TEXT NOT NULL,
              ders_id TEXT,
              gun TEXT NOT NULL,
              baslangic_saati TEXT NOT NULL,
              bitis_saati TEXT NOT NULL,
              salon TEXT,
              ogretim_uyesi TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $_favoriTablo (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              ders_id TEXT NOT NULL UNIQUE,
              ders_adi TEXT NOT NULL,
              kategori TEXT,
              kredi INTEGER DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $_onbellekTablo (
              id TEXT PRIMARY KEY,
              ad TEXT NOT NULL,
              kategori TEXT,
              ogretim_uyesi TEXT,
              kredi INTEGER,
              donem TEXT,
              aciklama TEXT,
              gorsel_url TEXT
            )
          ''');
          await _ornekPlanlariEkle(db);
        }
      },
    );
  }

  static Future<void> _tablolariOlustur(Database db) async {
    await db.execute('''
      CREATE TABLE $_ogrenciTablo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ogrenci_no TEXT NOT NULL,
        ad_soyad TEXT NOT NULL,
        email TEXT NOT NULL,
        bolum TEXT NOT NULL,
        foto_yolu TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE $_planTablo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ders_adi TEXT NOT NULL,
        ders_id TEXT,
        gun TEXT NOT NULL,
        baslangic_saati TEXT NOT NULL,
        bitis_saati TEXT NOT NULL,
        salon TEXT,
        ogretim_uyesi TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE $_favoriTablo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ders_id TEXT NOT NULL UNIQUE,
        ders_adi TEXT NOT NULL,
        kategori TEXT,
        kredi INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE $_onbellekTablo (
        id TEXT PRIMARY KEY,
        ad TEXT NOT NULL,
        kategori TEXT,
        ogretim_uyesi TEXT,
        kredi INTEGER,
        donem TEXT,
        aciklama TEXT,
        gorsel_url TEXT
      )
    ''');
  }

  static Future<void> _varsayilanVerileriEkle(Database db) async {
    await db.insert(_ogrenciTablo, {
      'ogrenci_no': '030123040',
      'ad_soyad': 'OĞUZ KAAN TURANLİ',
      'email': 'oguzkaan.turanli@ogrenci.edu.tr',
      'bolum': 'Akademik Planlama',
      'foto_yolu': null,
    });
    await _ornekPlanlariEkle(db);
  }

  static Future<void> _ornekPlanlariEkle(Database db) async {
    final mevcut = await db.query(_planTablo, limit: 1);
    if (mevcut.isNotEmpty) return;

    final planlar = [
      {
        'ders_adi': 'Mobil Uygulama Geliştirme',
        'gun': 'Pazartesi',
        'baslangic_saati': '09:00',
        'bitis_saati': '11:00',
        'salon': 'B-201',
        'ogretim_uyesi': 'Prof. Dr. Ayşe Kaya',
      },
      {
        'ders_adi': 'Veri Tabanı Yönetimi',
        'gun': 'Salı',
        'baslangic_saati': '13:00',
        'bitis_saati': '15:00',
        'salon': 'A-105',
        'ogretim_uyesi': 'Dr. Ahmet Yılmaz',
      },
      {
        'ders_adi': 'Akademik Planlama',
        'gun': 'Çarşamba',
        'baslangic_saati': '10:00',
        'bitis_saati': '12:00',
        'salon': 'C-301',
        'ogretim_uyesi': 'Doç. Dr. Mehmet Demir',
      },
      {
        'ders_adi': 'Mobil Uygulama Geliştirme',
        'gun': 'Perşembe',
        'baslangic_saati': '14:00',
        'bitis_saati': '16:00',
        'salon': 'Lab-1',
        'ogretim_uyesi': 'Prof. Dr. Ayşe Kaya',
      },
    ];
    for (final plan in planlar) {
      await db.insert(_planTablo, plan);
    }
  }

  // --- Öğrenci ---

  static Future<OgrenciModeli?> ogrenciGetir() async {
    final sonuc = await _database!.query(_ogrenciTablo, limit: 1);
    if (sonuc.isEmpty) return null;
    return OgrenciModeli.fromMap(sonuc.first);
  }

  static Future<void> ogrenciGuncelle(OgrenciModeli ogrenci) async {
    await _database!.update(
      _ogrenciTablo,
      ogrenci.toMap(),
      where: 'id = ?',
      whereArgs: [ogrenci.id ?? 1],
    );
  }

  // --- Planlar ---

  static Future<List<PlanModeli>> planlariGetir() async {
    final sonuc = await _database!.query(_planTablo, orderBy: 'gun ASC');
    return sonuc.map(PlanModeli.fromMap).toList();
  }

  static Future<List<PlanModeli>> guneGorePlanGetir(String gun) async {
    final sonuc = await _database!.query(
      _planTablo,
      where: 'gun = ?',
      whereArgs: [gun],
      orderBy: 'baslangic_saati ASC',
    );
    return sonuc.map(PlanModeli.fromMap).toList();
  }

  static Future<int> planEkle(PlanModeli plan) async {
    return _database!.insert(_planTablo, plan.toMap());
  }

  static Future<void> planSil(int id) async {
    await _database!.delete(_planTablo, where: 'id = ?', whereArgs: [id]);
  }

  // --- Favoriler ---

  static Future<List<String>> favoriIdleriGetir() async {
    final sonuc = await _database!.query(_favoriTablo);
    return sonuc.map((r) => r['ders_id'] as String).toList();
  }

  static Future<bool> favoriMi(String dersId) async {
    final sonuc = await _database!.query(
      _favoriTablo,
      where: 'ders_id = ?',
      whereArgs: [dersId],
      limit: 1,
    );
    return sonuc.isNotEmpty;
  }

  static Future<void> favoriToggle(DersModeli ders) async {
    if (ders.id == null) return;

    final mevcut = await favoriMi(ders.id!);
    if (mevcut) {
      await _database!.delete(_favoriTablo, where: 'ders_id = ?', whereArgs: [ders.id]);
    } else {
      await _database!.insert(_favoriTablo, {
        'ders_id': ders.id,
        'ders_adi': ders.ad,
        'kategori': ders.kategori,
        'kredi': ders.kredi,
      });
    }
  }

  static Future<List<Map<String, dynamic>>> favorileriGetir() async {
    return _database!.query(_favoriTablo);
  }

  // --- Ders Önbellek (offline) ---

  static Future<void> dersleriOnbellegeKaydet(List<DersModeli> dersler) async {
    final batch = _database!.batch();
    batch.delete(_onbellekTablo);
    for (final ders in dersler) {
      if (ders.id == null) continue;
      batch.insert(_onbellekTablo, {
        'id': ders.id,
        'ad': ders.ad,
        'kategori': ders.kategori,
        'ogretim_uyesi': ders.ogretimUyesi,
        'kredi': ders.kredi,
        'donem': ders.donem,
        'aciklama': ders.aciklama,
        'gorsel_url': ders.gorselUrl,
      });
    }
    await batch.commit(noResult: true);
  }

  static Future<List<DersModeli>> onbellektenDersleriGetir() async {
    final sonuc = await _database!.query(_onbellekTablo, orderBy: 'ad ASC');
    return sonuc
        .map((m) => DersModeli.fromMap(m['id'] as String, {
              'ad': m['ad'],
              'kategori': m['kategori'],
              'ogretim_uyesi': m['ogretim_uyesi'],
              'kredi': m['kredi'],
              'donem': m['donem'],
              'aciklama': m['aciklama'],
              'gorsel_url': m['gorsel_url'],
            }))
        .toList();
  }
}
