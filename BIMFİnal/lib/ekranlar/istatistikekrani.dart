import 'package:flutter/material.dart';

import '../modeller/dersmodeli.dart';
import '../servisler/firebaseservice.dart';
import '../servisler/sqliteservice.dart';
import '../widgetlar/components/statcard.dart';
import '../widgetlar/global/customappbar.dart';
import '../widgetlar/global/custombottomnavbar.dart';

class IstatistikEkrani extends StatefulWidget {
  const IstatistikEkrani({super.key});

  @override
  State<IstatistikEkrani> createState() => _IstatistikEkraniState();
}

class _IstatistikEkraniState extends State<IstatistikEkrani> {
  List<DersModeli> _dersler = [];
  List<Map<String, dynamic>> _favoriler = [];
  int _planSayisi = 0;
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);
    try {
      _dersler = await FirebaseService.dersleriGetir();
    } catch (_) {
      _dersler = await SqliteService.onbellektenDersleriGetir();
    }
    _favoriler = await SqliteService.favorileriGetir();
    final planlar = await SqliteService.planlariGetir();
    setState(() {
      _planSayisi = planlar.length;
      _yukleniyor = false;
    });
  }

  Map<String, int> _kategoriDagilimi() {
    final map = <String, int>{};
    for (final d in _dersler) {
      map[d.kategori] = (map[d.kategori] ?? 0) + 1;
    }
    return map;
  }

  int get _toplamKredi => _dersler.fold(0, (t, d) => t + d.kredi);

  @override
  Widget build(BuildContext context) {
    final kategoriler = _kategoriDagilimi();

    return Scaffold(
      appBar: const CustomAppBar(baslik: 'Akademik Planlama'),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _verileriYukle,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Genel Bakış',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 100,
                    child: Row(
                      children: [
                        StatCard(
                          baslik: 'Toplam Ders',
                          deger: '${_dersler.length}',
                          ikon: Icons.menu_book,
                          renk: const Color(0xFF1565C0),
                        ),
                        const SizedBox(width: 10),
                        StatCard(
                          baslik: 'Toplam Kredi',
                          deger: '$_toplamKredi',
                          ikon: Icons.star,
                          renk: const Color(0xFF2E7D32),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 100,
                    child: Row(
                      children: [
                        StatCard(
                          baslik: 'Haftalık Ders',
                          deger: '$_planSayisi',
                          ikon: Icons.calendar_today,
                          renk: const Color(0xFF6A1B9A),
                        ),
                        const SizedBox(width: 10),
                        StatCard(
                          baslik: 'Favoriler',
                          deger: '${_favoriler.length}',
                          ikon: Icons.favorite,
                          renk: const Color(0xFFC62828),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Kategori Dağılımı',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (kategoriler.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Henüz kategori verisi yok'),
                      ),
                    )
                  else
                    ...kategoriler.entries.map((e) {
                      final oran = _dersler.isEmpty
                          ? 0.0
                          : e.value / _dersler.length;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text('${e.value} ders'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: oran,
                                  minHeight: 8,
                                  backgroundColor: Colors.grey.shade200,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 28),
                  const Text(
                    'Dönem Özeti',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._donemOzeti().entries.map((e) => ListTile(
                        leading: CircleAvatar(
                          child: Text('${e.value}'),
                        ),
                        title: Text(e.key),
                        subtitle: Text('${e.value} ders kayıtlı'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                      )),
                ],
              ),
            ),
      bottomNavigationBar: CustomBottomNavBar(
        seciliIndex: 2,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/ana');
          if (index == 1) Navigator.pushNamed(context, '/program');
          if (index == 3) Navigator.pushNamed(context, '/ders-ekle');
        },
      ),
    );
  }

  Map<String, int> _donemOzeti() {
    final map = <String, int>{};
    for (final d in _dersler) {
      map[d.donem] = (map[d.donem] ?? 0) + 1;
    }
    return map;
  }
}
