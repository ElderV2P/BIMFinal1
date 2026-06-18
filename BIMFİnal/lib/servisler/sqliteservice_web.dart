import '../modeller/dersmodeli.dart';
import '../modeller/ogrencimodeli.dart';
import '../modeller/planmodeli.dart';

/// Web platformu için in-memory depolama implementasyonu.
/// sqflite web'de çalışmadığı için List/Map tabanlı basit depolama kullanır.
class SqliteServicePlatform {
  // In-memory tablolar
  static OgrenciModeli? _ogrenci;
  static final List<Map<String, dynamic>> _planlar = [];
  static final List<Map<String, dynamic>> _favoriler = [];
  static final List<Map<String, dynamic>> _onbellek = [];
  static int _planIdCounter = 1;
  static int _favoriIdCounter = 1;

  static Future<void> initialize() async {
    // Varsayılan öğrenci verisi
    _ogrenci ??= OgrenciModeli(
      id: 1,
      ogrenciNo: '030123040',
      adSoyad: 'OĞUZ KAAN TURANLİ',
      email: 'oguzkaan.turanli@ogrenci.edu.tr',
      bolum: 'Akademik Planlama',
    );

    // Örnek planlar
    if (_planlar.isEmpty) {
      final ornekPlanlar = [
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
      for (final plan in ornekPlanlar) {
        plan['id'] = _planIdCounter++;
        _planlar.add(Map<String, dynamic>.from(plan));
      }
    }
  }

  // --- Öğrenci ---

  static Future<OgrenciModeli?> ogrenciGetir() async {
    return _ogrenci;
  }

  static Future<void> ogrenciGuncelle(OgrenciModeli ogrenci) async {
    _ogrenci = ogrenci;
  }

  // --- Planlar ---

  static Future<List<PlanModeli>> planlariGetir() async {
    final sorted = List<Map<String, dynamic>>.from(_planlar)
      ..sort((a, b) => (a['gun'] as String).compareTo(b['gun'] as String));
    return sorted.map(PlanModeli.fromMap).toList();
  }

  static Future<List<PlanModeli>> guneGorePlanGetir(String gun) async {
    final filtered = _planlar.where((p) => p['gun'] == gun).toList()
      ..sort((a, b) => (a['baslangic_saati'] as String).compareTo(b['baslangic_saati'] as String));
    return filtered.map(PlanModeli.fromMap).toList();
  }

  static Future<int> planEkle(PlanModeli plan) async {
    final id = _planIdCounter++;
    final map = plan.toMap();
    map['id'] = id;
    _planlar.add(map);
    return id;
  }

  static Future<void> planSil(int id) async {
    _planlar.removeWhere((p) => p['id'] == id);
  }

  // --- Favoriler ---

  static Future<List<String>> favoriIdleriGetir() async {
    return _favoriler.map((r) => r['ders_id'] as String).toList();
  }

  static Future<bool> favoriMi(String dersId) async {
    return _favoriler.any((r) => r['ders_id'] == dersId);
  }

  static Future<void> favoriToggle(DersModeli ders) async {
    if (ders.id == null) return;

    final mevcut = await favoriMi(ders.id!);
    if (mevcut) {
      _favoriler.removeWhere((r) => r['ders_id'] == ders.id);
    } else {
      _favoriler.add({
        'id': _favoriIdCounter++,
        'ders_id': ders.id,
        'ders_adi': ders.ad,
        'kategori': ders.kategori,
        'kredi': ders.kredi,
      });
    }
  }

  static Future<List<Map<String, dynamic>>> favorileriGetir() async {
    return List<Map<String, dynamic>>.from(_favoriler);
  }

  // --- Ders Önbellek (offline) ---

  static Future<void> dersleriOnbellegeKaydet(List<DersModeli> dersler) async {
    _onbellek.clear();
    for (final ders in dersler) {
      if (ders.id == null) continue;
      _onbellek.add({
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
  }

  static Future<List<DersModeli>> onbellektenDersleriGetir() async {
    final sorted = List<Map<String, dynamic>>.from(_onbellek)
      ..sort((a, b) => (a['ad'] as String).compareTo(b['ad'] as String));
    return sorted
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
