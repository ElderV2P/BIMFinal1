import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../modeller/dersmodeli.dart';
import '../servisler/firebaseservice.dart';
import '../servisler/supabaseservice.dart';
import '../widgetlar/components/custombutton.dart';
import '../widgetlar/global/customappbar.dart';
import '../widgetlar/global/custombottomnavbar.dart';

class DersGirisEkrani extends StatefulWidget {
  const DersGirisEkrani({super.key});

  @override
  State<DersGirisEkrani> createState() => _DersGirisEkraniState();
}

class _DersGirisEkraniState extends State<DersGirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _adController = TextEditingController();
  final _ogretimUyesiController = TextEditingController();
  final _krediController = TextEditingController();
  final _donemController = TextEditingController(text: '2025-2026 Güz');
  final _aciklamaController = TextEditingController();

  String _seciliKategori = 'Bilgisayar';
  Uint8List? _gorselBytes;
  String? _gorselUzanti;
  bool _kaydediliyor = false;

  static const _kategoriler = ['Bilgisayar', 'Yazılım', 'Eğitim', 'Matematik'];

  @override
  void dispose() {
    _adController.dispose();
    _ogretimUyesiController.dispose();
    _krediController.dispose();
    _donemController.dispose();
    _aciklamaController.dispose();
    super.dispose();
  }

  Future<void> _gorselSec() async {
    final picker = ImagePicker();
    final secilen = await picker.pickImage(source: ImageSource.gallery);
    if (secilen != null) {
      final bytes = await secilen.readAsBytes();
      setState(() {
        _gorselBytes = bytes;
        _gorselUzanti = secilen.path.split('.').last;
      });
    }
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _kaydediliyor = true);

    try {
      String? gorselUrl;
      if (_gorselBytes != null) {
        gorselUrl = await SupabaseService.dersGorselYukle(
          _gorselBytes!,
          _adController.text.trim(),
          _gorselUzanti ?? 'jpg',
        );
      }

      final ders = DersModeli(
        ad: _adController.text.trim(),
        kategori: _seciliKategori,
        ogretimUyesi: _ogretimUyesiController.text.trim(),
        kredi: int.parse(_krediController.text.trim()),
        donem: _donemController.text.trim(),
        aciklama: _aciklamaController.text.trim(),
        gorselUrl: gorselUrl,
      );

      await FirebaseService.dersEkle(ders);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ders başarıyla eklendi')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        baslik: 'Akademik Planlama',
        geriButonuGoster: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _gorselSec,
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _gorselBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(_gorselBytes!, fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey.shade500),
                            const SizedBox(height: 8),
                            Text('Ders görseli ekle (Supabase)', style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _adController,
                decoration: const InputDecoration(
                  labelText: 'Ders Adı',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.menu_book),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Ders adı gerekli' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _seciliKategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _kategoriler
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _seciliKategori = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ogretimUyesiController,
                decoration: const InputDecoration(
                  labelText: 'Öğretim Üyesi',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Öğretim üyesi gerekli' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _krediController,
                decoration: const InputDecoration(
                  labelText: 'Kredi',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.star),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Kredi gerekli';
                  if (int.tryParse(v) == null) return 'Geçerli bir sayı girin';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _donemController,
                decoration: const InputDecoration(
                  labelText: 'Dönem',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _aciklamaController,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              CustomButton(
                metin: 'Dersi Kaydet',
                ikon: Icons.save,
                yukleniyor: _kaydediliyor,
                onPressed: _kaydet,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        seciliIndex: 3,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/ana');
          if (index == 1) Navigator.pushNamed(context, '/program');
          if (index == 2) Navigator.pushNamed(context, '/istatistikler');
        },
      ),
    );
  }
}
