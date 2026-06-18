import 'package:flutter/material.dart';

import '../servisler/sqliteservice.dart';
import '../widgetlar/global/customappbar.dart';

class HakkindaEkrani extends StatelessWidget {
  const HakkindaEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(baslik: 'Hakkında', geriButonuGoster: true),
      body: FutureBuilder(
        future: SqliteService.ogrenciGetir(),
        builder: (context, snapshot) {
          final ogrenci = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.school,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Akademik Planlama',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text(
                'v2.0.0',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              _bilgiKarti(
                context,
                'Geliştirici',
                ogrenci?.adSoyad ?? 'OĞUZ KAAN TURANLİ',
                Icons.person,
              ),
              _bilgiKarti(context, 'Öğrenci No', ogrenci?.ogrenciNo ?? '030123040', Icons.badge),
              _bilgiKarti(context, 'Bölüm', ogrenci?.bolum ?? 'Akademik Planlama', Icons.school),
              const SizedBox(height: 24),
              const Text(
                'Teknolojiler',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _teknolojiChip('Flutter'),
                  _teknolojiChip('Firebase'),
                  _teknolojiChip('Supabase'),
                  _teknolojiChip('SQLite'),
                  _teknolojiChip('SharedPreferences'),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Bu uygulama BIM Final Projesi kapsamında geliştirilmiştir. '
                'Ders bilgileri Firebase Firestore\'da, görseller Supabase\'de, '
                'kullanıcı profili SQLite\'da ve tema ayarları SharedPreferences\'ta saklanır.',
                style: TextStyle(height: 1.6, color: Colors.grey),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bilgiKarti(BuildContext context, String baslik, String deger, IconData ikon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(ikon, color: Theme.of(context).colorScheme.primary),
        title: Text(baslik, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(deger, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      ),
    );
  }

  Widget _teknolojiChip(String metin) {
    return Chip(
      label: Text(metin),
      backgroundColor: Colors.blue.shade50,
    );
  }
}
