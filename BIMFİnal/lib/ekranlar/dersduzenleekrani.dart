import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../modeller/dersmodeli.dart';
import '../servisler/firebaseservice.dart';
import '../servisler/supabaseservice.dart';
import '../widgetlar/components/custombutton.dart';
import '../widgetlar/global/customappbar.dart';

class DersDuzenleEkrani extends StatefulWidget {
  const DersDuzenleEkrani({super.key});

  @override
  State<DersDuzenleEkrani> createState() => _DersDuzenleEkraniState();
}

class _DersDuzenleEkraniState extends State<DersDuzenleEkrani> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _adController;
  TextEditingController? _ogretimUyesiController;
  TextEditingController? _krediController;
  TextEditingController? _donemController;
  TextEditingController? _aciklamaController;

  DersModeli? _ders;
  String _seciliKategori = 'Bilgisayar';
  Uint8List? _yeniGorselBytes;
  String? _gorselUzanti;
  bool _kaydediliyor = false;
  bool _hazir = false;

  static const _kategoriler = ['Bilgisayar', 'Yazılım', 'Eğitim', 'Matematik'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hazir) return;
    _ders = ModalRoute.of(context)!.settings.arguments as DersModeli;
    _adController = TextEditingController(text: _ders!.ad);
    _ogretimUyesiController = TextEditingController(text: _ders!.ogretimUyesi);
    _krediController = TextEditingController(text: '${_ders!.kredi}');
    _donemController = TextEditingController(text: _ders!.donem);
    _aciklamaController = TextEditingController(text: _ders!.aciklama);
    _seciliKategori = _ders!.kategori;
    _hazir = true;
  }

  @override
  void dispose() {
    _adController?.dispose();
    _ogretimUyesiController?.dispose();
    _krediController?.dispose();
    _donemController?.dispose();
    _aciklamaController?.dispose();
    super.dispose();
  }

  Future<void> _gorselSec() async {
    final secilen = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (secilen != null) {
      final bytes = await secilen.readAsBytes();
      setState(() {
        _yeniGorselBytes = bytes;
        _gorselUzanti = secilen.path.split('.').last;
      });
    }
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _kaydediliyor = true);

    try {
      String? gorselUrl = _ders!.gorselUrl;
      if (_yeniGorselBytes != null) {
        gorselUrl = await SupabaseService.dersGorselYukle(
          _yeniGorselBytes!,
          _adController!.text.trim(),
          _gorselUzanti ?? 'jpg',
        );
      }

      final guncel = _ders!.copyWith(
        ad: _adController!.text.trim(),
        kategori: _seciliKategori,
        ogretimUyesi: _ogretimUyesiController!.text.trim(),
        kredi: int.parse(_krediController!.text.trim()),
        donem: _donemController!.text.trim(),
        aciklama: _aciklamaController!.text.trim(),
        gorselUrl: gorselUrl,
      );

      await FirebaseService.dersGuncelle(guncel);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ders güncellendi')),
        );
        Navigator.pop(context, guncel);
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
    if (!_hazir) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: const CustomAppBar(baslik: 'Dersi Düzenle', geriButonuGoster: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _gorselSec,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _yeniGorselBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(_yeniGorselBytes!, fit: BoxFit.cover, width: double.infinity),
                        )
                      : _ders!.gorselUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(_ders!.gorselUrl!, fit: BoxFit.cover, width: double.infinity),
                            )
                          : const Center(child: Icon(Icons.add_photo_alternate, size: 40)),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _adController,
                decoration: const InputDecoration(labelText: 'Ders Adı', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Gerekli' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _seciliKategori,
                decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
                items: _kategoriler.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                onChanged: (v) => setState(() => _seciliKategori = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ogretimUyesiController,
                decoration: const InputDecoration(labelText: 'Öğretim Üyesi', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _krediController,
                decoration: const InputDecoration(labelText: 'Kredi', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _donemController,
                decoration: const InputDecoration(labelText: 'Dönem', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _aciklamaController,
                decoration: const InputDecoration(labelText: 'Açıklama', border: OutlineInputBorder()),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              CustomButton(
                metin: 'Güncelle',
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
