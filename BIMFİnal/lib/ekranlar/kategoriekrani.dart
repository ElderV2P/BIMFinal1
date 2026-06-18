import 'package:flutter/material.dart';

import '../modeller/kategorimodeli.dart';
import '../servisler/firebaseservice.dart';
import '../widgetlar/global/customappbar.dart';
import '../widgetlar/global/custombottomnavbar.dart';

class KategoriEkrani extends StatefulWidget {
  const KategoriEkrani({super.key});

  @override
  State<KategoriEkrani> createState() => _KategoriEkraniState();
}

class _KategoriEkraniState extends State<KategoriEkrani> {
  static const _kategoriler = [
    KategoriModeli(ad: 'Bilgisayar', aciklama: 'Bilgisayar bilimleri dersleri', ikonAdi: 'computer'),
    KategoriModeli(ad: 'Yazılım', aciklama: 'Yazılım geliştirme dersleri', ikonAdi: 'code'),
    KategoriModeli(ad: 'Eğitim', aciklama: 'Eğitim bilimleri dersleri', ikonAdi: 'school'),
    KategoriModeli(ad: 'Matematik', aciklama: 'Matematik ve istatistik dersleri', ikonAdi: 'calculate'),
  ];

  IconData _ikonGetir(String ad) {
    switch (ad) {
      case 'computer':
        return Icons.computer;
      case 'code':
        return Icons.code;
      case 'school':
        return Icons.school;
      case 'calculate':
        return Icons.calculate;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        baslik: 'Akademik Planlama',
        geriButonuGoster: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _kategoriler.length,
        itemBuilder: (context, index) {
          final kategori = _kategoriler[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  _ikonGetir(kategori.ikonAdi),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: Text(
                kategori.ad,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(kategori.aciklama),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _kategoriDersleriniGoster(kategori.ad),
            ),
          );
        },
      ),
      bottomNavigationBar: CustomBottomNavBar(
        seciliIndex: 0,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/ana');
          if (index == 1) Navigator.pushNamed(context, '/program');
          if (index == 2) Navigator.pushNamed(context, '/istatistikler');
          if (index == 3) Navigator.pushNamed(context, '/ders-ekle');
        },
      ),
    );
  }

  Future<void> _kategoriDersleriniGoster(String kategoriAdi) async {
    final dersler = await FirebaseService.kategoriyeGoreGetir(kategoriAdi);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '$kategoriAdi Dersleri',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: dersler.isEmpty
                      ? const Center(child: Text('Bu kategoride ders bulunmuyor'))
                      : ListView.builder(
                          controller: controller,
                          itemCount: dersler.length,
                          itemBuilder: (_, i) {
                            final ders = dersler[i];
                            return ListTile(
                              title: Text(ders.ad),
                              subtitle: Text(ders.ogretimUyesi),
                              trailing: Text('${ders.kredi} kr'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushNamed(context, '/detay', arguments: ders);
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
