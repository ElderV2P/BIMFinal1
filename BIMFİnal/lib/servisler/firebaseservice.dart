import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_config.dart';
import '../modeller/dersmodeli.dart';

class FirebaseService {
  static const _koleksiyon = 'dersler';
  static bool _baslatildi = false;

  static Future<void> baslat() async {
    if (_baslatildi) return;
    await Firebase.initializeApp(
      options: FirebaseConfig.options,
    );
    _baslatildi = true;
  }

  static CollectionReference<Map<String, dynamic>> get _dersler =>
      FirebaseFirestore.instance.collection(_koleksiyon);

  static Stream<List<DersModeli>> dersleriDinle() {
    return _dersler.orderBy('ad').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => DersModeli.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  static Future<List<DersModeli>> dersleriGetir() async {
    final snapshot = await _dersler.orderBy('ad').get();
    return snapshot.docs
        .map((doc) => DersModeli.fromMap(doc.id, doc.data()))
        .toList();
  }

  static Future<DersModeli?> dersGetir(String id) async {
    final doc = await _dersler.doc(id).get();
    if (!doc.exists) return null;
    return DersModeli.fromMap(doc.id, doc.data()!);
  }

  static Future<String> dersEkle(DersModeli ders) async {
    final doc = await _dersler.add(ders.toMap());
    return doc.id;
  }

  static Future<void> dersGuncelle(DersModeli ders) async {
    if (ders.id == null) return;
    await _dersler.doc(ders.id).update(ders.toMap());
  }

  static Future<void> dersSil(String id) async {
    await _dersler.doc(id).delete();
  }

  static Future<List<DersModeli>> kategoriyeGoreGetir(String kategori) async {
    final snapshot =
        await _dersler.where('kategori', isEqualTo: kategori).get();
    return snapshot.docs
        .map((doc) => DersModeli.fromMap(doc.id, doc.data()))
        .toList();
  }

  static Future<void> ornekVerileriEkle() async {
    final mevcut = await _dersler.limit(1).get();
    if (mevcut.docs.isNotEmpty) return;

    final ornekDersler = [
      DersModeli(
        ad: 'Veri Tabanı Yönetimi',
        kategori: 'Bilgisayar',
        ogretimUyesi: 'Dr. Ahmet Yılmaz',
        kredi: 4,
        donem: '2025-2026 Güz',
        aciklama: 'İlişkisel veritabanları, SQL ve NoSQL sistemleri.',
      ),
      DersModeli(
        ad: 'Mobil Uygulama Geliştirme',
        kategori: 'Yazılım',
        ogretimUyesi: 'Prof. Dr. Ayşe Kaya',
        kredi: 3,
        donem: '2025-2026 Güz',
        aciklama: 'Flutter ile çapraz platform mobil uygulama geliştirme.',
      ),
      DersModeli(
        ad: 'Akademik Planlama',
        kategori: 'Eğitim',
        ogretimUyesi: 'Doç. Dr. Mehmet Demir',
        kredi: 2,
        donem: '2025-2026 Bahar',
        aciklama: 'Üniversite müfredat planlama ve ders programı yönetimi.',
      ),
    ];

    for (final ders in ornekDersler) {
      await dersEkle(ders);
    }
  }
}
