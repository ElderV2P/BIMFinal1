import 'package:flutter/material.dart';

import '../modeller/dersmodeli.dart';
import '../modeller/ogrencimodeli.dart';
import '../servisler/firebaseservice.dart';
import '../servisler/sqliteservice.dart';
import '../widgetlar/components/customcard.dart';
import '../widgetlar/components/customsearchbar.dart';
import '../widgetlar/components/ozethero.dart';
import '../widgetlar/global/customappbar.dart';
import '../widgetlar/global/customappdrawer.dart';
import '../widgetlar/global/custombottomnavbar.dart';

class AnaEkran extends StatefulWidget {
  final bool karanlikTema;
  final ValueChanged<bool> temaDegistir;

  const AnaEkran({
    super.key,
    required this.karanlikTema,
    required this.temaDegistir,
  });

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int _drawerKey = 0;
  final _aramaController = TextEditingController();
  String _aramaMetni = '';
  String? _seciliKategori;
  OgrenciModeli? _ogrenci;
  bool _offlineMod = false;

  static const _kategoriler = ['Tümü', 'Bilgisayar', 'Yazılım', 'Eğitim', 'Matematik'];

  @override
  void initState() {
    super.initState();
    _ogrenciyiYukle();
  }

  Future<void> _ogrenciyiYukle() async {
    final ogrenci = await SqliteService.ogrenciGetir();
    if (mounted) setState(() => _ogrenci = ogrenci);
  }

  void _profilGuncellendi() {
    setState(() => _drawerKey++);
    _ogrenciyiYukle();
  }

  List<DersModeli> _filtrele(List<DersModeli> dersler) {
    return dersler.where((d) {
      final aramaUygun = _aramaMetni.isEmpty ||
          d.ad.toLowerCase().contains(_aramaMetni.toLowerCase()) ||
          d.ogretimUyesi.toLowerCase().contains(_aramaMetni.toLowerCase());
      final kategoriUygun = _seciliKategori == null ||
          _seciliKategori == 'Tümü' ||
          d.kategori == _seciliKategori;
      return aramaUygun && kategoriUygun;
    }).toList();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(baslik: 'Akademik Planlama'),
      drawer: CustomAppDrawer(
        key: ValueKey(_drawerKey),
        karanlikTema: widget.karanlikTema,
        temaDegistir: widget.temaDegistir,
        profilGuncellendi: _profilGuncellendi,
      ),
      body: StreamBuilder<List<DersModeli>>(
        stream: FirebaseService.dersleriDinle(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return FutureBuilder<List<DersModeli>>(
              future: SqliteService.onbellektenDersleriGetir(),
              builder: (context, cacheSnapshot) {
                if (!cacheSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                _offlineMod = true;
                return _icerik(cacheSnapshot.data!);
              },
            );
          }

          _offlineMod = false;
          final dersler = snapshot.data ?? [];
          if (dersler.isNotEmpty) {
            SqliteService.dersleriOnbellegeKaydet(dersler);
          }
          return _icerik(dersler);
        },
      ),
      bottomNavigationBar: CustomBottomNavBar(
        seciliIndex: 0,
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/program');
          if (index == 2) Navigator.pushNamed(context, '/istatistikler');
          if (index == 3) Navigator.pushNamed(context, '/ders-ekle');
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/ders-ekle'),
        icon: const Icon(Icons.add),
        label: const Text('Ders Ekle'),
      ),
    );
  }

  Widget _icerik(List<DersModeli> dersler) {
    final filtrelenmis = _filtrele(dersler);
    final toplamKredi = dersler.fold(0, (t, d) => t + d.kredi);

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {});
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: CustomScrollView(
        slivers: [
          if (_offlineMod)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.cloud_off, color: Colors.orange.shade800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Çevrimdışı mod — önbellekteki dersler gösteriliyor',
                        style: TextStyle(color: Colors.orange.shade900, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: OzetHero(
              ogrenci: _ogrenci,
              toplamDers: dersler.length,
              toplamKredi: toplamKredi,
            ),
          ),
          SliverToBoxAdapter(
            child: CustomSearchBar(
              controller: _aramaController,
              onChanged: (v) => setState(() => _aramaMetni = v),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _kategoriler.length,
                itemBuilder: (_, i) {
                  final kat = _kategoriler[i];
                  final secili = (_seciliKategori ?? 'Tümü') == kat;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(kat),
                      selected: secili,
                      onSelected: (_) => setState(() {
                        _seciliKategori = kat == 'Tümü' ? null : kat;
                      }),
                    ),
                  );
                },
              ),
            ),
          ),
          if (filtrelenmis.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      dersler.isEmpty ? 'Henüz ders eklenmemiş' : 'Sonuç bulunamadı',
                    ),
                    if (dersler.isEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/ders-ekle'),
                        child: const Text('İlk dersi ekle'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final ders = filtrelenmis[index];
                  return CustomCard(
                    ders: ders,
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/detay',
                      arguments: ders,
                    ),
                  );
                },
                childCount: filtrelenmis.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}
