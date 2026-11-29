import 'package:firebase_core/firebase_core.dart';
import 'data/models.dart';

class AppConfig {
  static const appName = 'Wasili Auto';

  /// Réglages de départ. L'Admin les change ensuite depuis l'app
  /// (code Admin, frais de livraison, part du livreur).
  static const defaults = Settings(
    adminPin: '0000',
    deliveryFee: 7.0,
    driverPerDelivery: 5.0,
  );
}

/// Firebase (Android) : valeurs du fichier google-services.json.
///   apiKey            ← client[0].api_key[0].current_key
///   appId             ← client[0].client_info.mobilesdk_app_id
///   messagingSenderId ← project_info.project_number
///   projectId         ← project_info.project_id
/// Tant qu'elles ne sont pas remplies : mode démo (données sur le téléphone).
class FirebaseConfig {
  static const apiKey = 'AIzaSyA1PTnlCZTeVIgfL_nRuq2Z800GZB02Rr0';
  static const appId = '1:237437558043:android:6062ed77ce5935a91f87be';
  static const messagingSenderId = '237437558043';
  static const projectId = 'wasili-auto';

  static bool get isConfigured => !apiKey.startsWith('A_REMPLIR');

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: '$projectId.firebasestorage.app',
  );
}
