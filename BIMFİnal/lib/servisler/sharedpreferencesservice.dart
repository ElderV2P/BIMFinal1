import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static const _karanlikTemaKey = 'karanlik_tema';

  static Future<bool> karanlikTemaMi() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_karanlikTemaKey) ?? false;
  }

  static Future<void> karanlikTemaKaydet(bool deger) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_karanlikTemaKey, deger);
  }
}
