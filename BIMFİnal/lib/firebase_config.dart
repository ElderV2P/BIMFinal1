import 'package:firebase_core/firebase_core.dart';

/// Firebase yapılandırması.
/// Firebase Studio'da çalıştırmak için aşağıdaki placeholder'ları
/// kendi Firebase proje bilgilerinizle değiştirin.
///
/// Firebase Console > Proje Ayarları > Genel > Web uygulaması
/// bölümünden bu bilgileri alabilirsiniz.
class FirebaseConfig {
  static FirebaseOptions get options => const FirebaseOptions(
        apiKey: 'FIREBASE_API_KEY_BURAYA',
        appId: 'FIREBASE_APP_ID_BURAYA',
        messagingSenderId: 'FIREBASE_SENDER_ID_BURAYA',
        projectId: 'akademik-planlama-bim',
        storageBucket: 'akademik-planlama-bim.appspot.com',
      );
}
