import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const _bucketAdi = 'gorseller';
  static bool _baslatildi = false;

  static Future<void> baslat() async {
    if (_baslatildi) return;

    await Supabase.initialize(
      url: 'SUPABASE_URL_BURAYA',
      anonKey: 'SUPABASE_ANON_KEY_BURAYA',
    );
    _baslatildi = true;
  }

  static SupabaseClient get client => Supabase.instance.client;

  /// Görsel yükleme - bytes tabanlı (web ve mobil uyumlu)
  static Future<String?> gorselYukleBytes(Uint8List bytes, String dosyaAdi) async {
    try {
      await client.storage.from(_bucketAdi).uploadBinary(
            dosyaAdi,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
      return client.storage.from(_bucketAdi).getPublicUrl(dosyaAdi);
    } catch (e) {
      return null;
    }
  }

  static Future<String?> profilFotoYukle(Uint8List bytes, String ogrenciNo, String uzanti) async {
    return gorselYukleBytes(bytes, 'profil/$ogrenciNo.$uzanti');
  }

  static Future<String?> dersGorselYukle(Uint8List bytes, String dersAdi, String uzanti) async {
    final guvenliAd = dersAdi.replaceAll(' ', '_').toLowerCase();
    return gorselYukleBytes(bytes, 'dersler/$guvenliAd.$uzanti');
  }

  static Future<void> gorselSil(String dosyaAdi) async {
    try {
      await client.storage.from(_bucketAdi).remove([dosyaAdi]);
    } catch (_) {}
  }
}
