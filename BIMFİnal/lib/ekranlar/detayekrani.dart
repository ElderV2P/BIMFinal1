import 'package:flutter/material.dart';

import '../modeller/dersmodeli.dart';
import '../servisler/firebaseservice.dart';
import '../servisler/sqliteservice.dart';
import '../widgetlar/global/customappbar.dart';

class DetayEkrani extends StatefulWidget {
  const DetayEkrani({super.key});

  @override
  State<DetayEkrani> createState() => _DetayEkraniState();
}

class _DetayEkraniState extends State<DetayEkrani> {
  DersModeli? _ders;
  bool _favori = false;
  bool _yukleniyor = true;
  bool _hazir = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hazir) return;
    _ders = ModalRoute.of(context)!.settings.arguments as DersModeli;
    _hazir = true;
    _favoriDurumunuYukle();
  }

  Future<void> _favoriDurumunuYukle() async {
    if (_ders!.id != null) {
      final favori = await SqliteService.favoriMi(_ders!.id!);
      if (mounted) setState(() {
        _favori = favori;
        _yukleniyor = false;
      });
    } else {
      setState(() => _yukleniyor = false);
    }
  }

  Future<void> _favoriToggle() async {
    await SqliteService.favoriToggle(_ders!);
    setState(() => _favori = !_favori);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_favori ? 'Favorilere eklendi' : 'Favorilerden çıkarıldı')),
      );
    }
  }

  Future<void> _sil() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dersi Sil'),
        content: Text('"${_ders!.ad}" dersini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (onay == true && _ders!.id != null) {
      await FirebaseService.dersSil(_ders!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hazir || _ders == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ders = _ders!;

    return Scaffold(
      appBar: CustomAppBar(
        baslik: 'Ders Detayı',
        geriButonuGoster: true,
        aksiyonlar: [
          if (!_yukleniyor)
            IconButton(
              icon: Icon(_favori ? Icons.favorite : Icons.favorite_border),
              color: _favori ? Colors.red : null,
              onPressed: _favoriToggle,
            ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final guncel = await Navigator.pushNamed(
                context,
                '/ders-duzenle',
                arguments: _ders,
              );
              if (guncel is DersModeli) {
                setState(() => _ders = guncel);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ders.gorselUrl != null && ders.gorselUrl!.isNotEmpty)
              Hero(
                tag: 'ders-${ders.id}',
                child: Image.network(
                  ders.gorselUrl!,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _baslikAlani(context),
                ),
              )
            else
              _baslikAlani(context),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ders.ad,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _etiket(ders.kategori, Icons.category),
                      _etiket('${ders.kredi} Kredi', Icons.star),
                      _etiket(ders.donem, Icons.calendar_today),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _bilgiKarti(Icons.person, 'Öğretim Üyesi', ders.ogretimUyesi),
                  const SizedBox(height: 24),
                  Text(
                    'Açıklama',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ders.aciklama.isNotEmpty ? ders.aciklama : 'Açıklama bulunmuyor.',
                    style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Geri'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _sil,
                          icon: const Icon(Icons.delete),
                          label: const Text('Sil'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _baslikAlani(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.menu_book,
          size: 80,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _etiket(String metin, IconData ikon) {
    return Chip(
      avatar: Icon(ikon, size: 16),
      label: Text(metin, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _bilgiKarti(IconData ikon, String baslik, String deger) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(ikon, color: Theme.of(context).colorScheme.primary),
        title: Text(baslik, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(deger, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
