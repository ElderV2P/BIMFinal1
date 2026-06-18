import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../modeller/ogrencimodeli.dart';
import '../servisler/sqliteservice.dart';
import '../servisler/supabaseservice.dart';
import '../widgetlar/components/custombutton.dart';
import '../widgetlar/global/customappbar.dart';

class ProfilEkrani extends StatefulWidget {
  const ProfilEkrani({super.key});

  @override
  State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _adController = TextEditingController();
  final _emailController = TextEditingController();
  final _bolumController = TextEditingController();
  final _ogrenciNoController = TextEditingController();

  OgrenciModeli? _ogrenci;
  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    final ogrenci = await SqliteService.ogrenciGetir();
    if (ogrenci != null) {
      _adController.text = ogrenci.adSoyad;
      _emailController.text = ogrenci.email;
      _bolumController.text = ogrenci.bolum;
      _ogrenciNoController.text = ogrenci.ogrenciNo;
    }
    setState(() {
      _ogrenci = ogrenci;
      _yukleniyor = false;
    });
  }

  Future<void> _fotoSec() async {
    final picker = ImagePicker();
    final secilen = await picker.pickImage(source: ImageSource.gallery);
    if (secilen == null || _ogrenci == null) return;

    final bytes = await secilen.readAsBytes();
    final uzanti = secilen.path.split('.').last;

    // Önce yerel kaydet
    await SqliteService.fotoYoluGuncelle(secilen.path);

    // Supabase'e yükle
    final url = await SupabaseService.profilFotoYukle(
      bytes,
      _ogrenci!.ogrenciNo,
      uzanti,
    );
    if (url != null) await SqliteService.fotoYoluGuncelle(url);
    await _yukle();
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate() || _ogrenci == null) return;
    setState(() => _kaydediliyor = true);

    await SqliteService.ogrenciGuncelle(_ogrenci!.copyWith(
      adSoyad: _adController.text.trim(),
      email: _emailController.text.trim(),
      bolum: _bolumController.text.trim(),
    ));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil güncellendi')),
      );
      Navigator.pop(context);
    }
    setState(() => _kaydediliyor = false);
  }

  Widget _profilGorseli() {
    final yol = _ogrenci?.fotoYolu;
    if (yol == null || yol.isEmpty) {
      return CircleAvatar(
        radius: 56,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(Icons.person, size: 56, color: Theme.of(context).colorScheme.primary),
      );
    }
    if (yol.startsWith('http')) {
      return CircleAvatar(radius: 56, backgroundImage: NetworkImage(yol));
    }
    // Yerel dosya yolu (sadece mobilde çalışır, web'de URL olacak)
    return CircleAvatar(
      radius: 56,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(Icons.person, size: 56, color: Theme.of(context).colorScheme.primary),
    );
  }

  @override
  void dispose() {
    _adController.dispose();
    _emailController.dispose();
    _bolumController.dispose();
    _ogrenciNoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(baslik: 'Profil', geriButonuGoster: true),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _fotoSec,
                      child: Stack(
                        children: [
                          _profilGorseli(),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fotoğrafa dokunarak değiştir',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _ogrenciNoController,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: 'Öğrenci No',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.badge),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _adController,
                      decoration: const InputDecoration(
                        labelText: 'Ad Soyad',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Ad soyad gerekli' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'E-posta',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'E-posta gerekli';
                        if (!v.contains('@')) return 'Geçerli e-posta girin';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bolumController,
                      decoration: const InputDecoration(
                        labelText: 'Bölüm',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.school),
                      ),
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      metin: 'Kaydet',
                      ikon: Icons.save,
                      yukleniyor: _kaydediliyor,
                      onPressed: _kaydet,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
