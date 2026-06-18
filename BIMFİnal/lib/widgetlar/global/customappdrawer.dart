import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../modeller/ogrencimodeli.dart';
import '../../servisler/sqliteservice.dart';
import '../../servisler/supabaseservice.dart';

class CustomAppDrawer extends StatelessWidget {
  final bool karanlikTema;
  final ValueChanged<bool> temaDegistir;
  final VoidCallback? profilGuncellendi;

  const CustomAppDrawer({
    super.key,
    required this.karanlikTema,
    required this.temaDegistir,
    this.profilGuncellendi,
  });

  Future<void> _fotoSec(BuildContext context) async {
    final picker = ImagePicker();
    final secilen = await picker.pickImage(source: ImageSource.gallery);
    if (secilen == null) return;

    final bytes = await secilen.readAsBytes();
    final uzanti = secilen.path.split('.').last;
    final ogrenci = await SqliteService.ogrenciGetir();
    if (ogrenci == null) return;

    await SqliteService.fotoYoluGuncelle(secilen.path);

    final url = await SupabaseService.profilFotoYukle(bytes, ogrenci.ogrenciNo, uzanti);
    if (url != null) {
      await SqliteService.fotoYoluGuncelle(url);
    }

    profilGuncellendi?.call();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil fotoğrafı güncellendi')),
      );
    }
  }

  Widget _profilGorseli(OgrenciModeli ogrenci) {
    final yol = ogrenci.fotoYolu;
    if (yol == null || yol.isEmpty) {
      return CircleAvatar(
        radius: 40,
        backgroundColor: Colors.white,
        child: Icon(Icons.person, size: 48, color: Colors.blue.shade700),
      );
    }

    if (yol.startsWith('http')) {
      return CircleAvatar(
        radius: 40,
        backgroundImage: NetworkImage(yol),
        onBackgroundImageError: (_, __) {},
      );
    }

    // Yerel dosya yolu - web'de çalışmaz, placeholder göster
    return CircleAvatar(
      radius: 40,
      backgroundColor: Colors.white,
      child: Icon(Icons.person, size: 48, color: Colors.blue.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: FutureBuilder<OgrenciModeli?>(
        future: SqliteService.ogrenciGetir(),
        builder: (context, snapshot) {
          final ogrenci = snapshot.data;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => _fotoSec(context),
                      child: Stack(
                        children: [
                          ogrenci != null
                              ? _profilGorseli(ogrenci)
                              : const CircleAvatar(
                                  radius: 40,
                                  child: Icon(Icons.person, size: 48),
                                ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ogrenci?.adSoyad ?? 'Yükleniyor...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ogrenci?.email ?? '',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    if (ogrenci != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${ogrenci.bolum} • ${ogrenci.ogrenciNo}',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              _menuItem(context, Icons.home, 'Ana Sayfa', '/ana'),
              _menuItem(context, Icons.calendar_month, 'Haftalık Program', '/program'),
              _menuItem(context, Icons.bar_chart, 'İstatistikler', '/istatistikler'),
              _menuItem(context, Icons.category, 'Kategoriler', '/kategoriler'),
              _menuItem(context, Icons.add, 'Ders Ekle', '/ders-ekle'),
              const Divider(),
              _menuItem(context, Icons.person, 'Profil Düzenle', '/profil'),
              const Divider(),
              SwitchListTile(
                secondary: Icon(
                  karanlikTema ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text('Karanlık Tema'),
                value: karanlikTema,
                onChanged: temaDegistir,
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Hakkında'),
                subtitle: const Text('Akademik Planlama v2.0'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/hakkinda');
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData ikon, String baslik, String route) {
    return ListTile(
      leading: Icon(ikon),
      title: Text(baslik),
      onTap: () {
        Navigator.pop(context);
        if (route == '/ana') {
          Navigator.pushReplacementNamed(context, route);
        } else {
          Navigator.pushNamed(context, route);
        }
      },
    );
  }
}
