# Akademik Planlama - BIM Final Projesi v2.0

Flutter mobil uygulama projesi. Tema: **Akademik Planlama**

## Öğrenci Bilgileri
- **Ad Soyad:** OĞUZ KAAN TURANLİ
- **Öğrenci No:** 030123040
- **Bölüm:** Akademik Planlama

## Proje Yapısı

```
lib/
├── main.dart
├── firebase_config.dart
├── modeller/
│   ├── dersmodeli.dart
│   ├── ogrencimodeli.dart
│   ├── kategorimodeli.dart
│   └── planmodeli.dart
├── ekranlar/
│   ├── splashekrani.dart
│   ├── anaekran.dart
│   ├── detayekrani.dart
│   ├── dersduzenleekrani.dart
│   ├── kategoriekrani.dart
│   ├── dersgirisekrani.dart
│   ├── programekrani.dart
│   ├── istatistikekrani.dart
│   ├── profilekrani.dart
│   └── hakkindaekrani.dart
├── servisler/
│   ├── firebaseservice.dart
│   ├── supabaseservice.dart
│   ├── sqliteservice.dart
│   └── sharedpreferencesservice.dart
└── widgetlar/
    ├── global/ (AppBar, BottomNav, Drawer)
    └── components/ (Button, Card, SearchBar, StatCard, OzetHero)
```

## Özellikler (v2.0)

- **Splash ekranı** — animasyonlu açılış
- **Ana ekran** — arama, kategori filtresi, özet panel, pull-to-refresh
- **Çevrimdışı mod** — Firebase bağlanamazsa SQLite önbelleği
- **Haftalık program** — SQLite tabanlı ders programı (ekle/sil)
- **İstatistikler** — ders/kredi/kategori/dönem analizi
- **Favoriler** — SQLite'da favori ders takibi
- **Ders düzenleme** — detay ekranından düzenleme
- **Profil ekranı** — ad, e-posta, bölüm düzenleme
- **Hakkında ekranı** — proje bilgileri

## Veri Depolama

| Veri | Servis |
|------|--------|
| Ders bilgileri | Firebase Firestore |
| Görseller | Supabase Storage |
| Kullanıcı profili | SQLite |
| Haftalık program | SQLite |
| Favoriler | SQLite |
| Ders önbelleği (offline) | SQLite |
| Tema ayarı | SharedPreferences |

## Kurulum

```bash
flutter pub get
flutter run
```

Firebase ve Supabase yapılandırması için `firebase_bilgileri.txt` dosyasına bakın.
