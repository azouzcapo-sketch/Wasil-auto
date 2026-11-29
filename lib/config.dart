import 'package:firebase_core/firebase_core.dart';

class AppConfig {
  static const appName = 'Wasili Auto';

  /// Code d'accès à l'espace Admin. À CHANGER avant de publier.
  static const adminPin = '0000';

  /// Frais de livraison par commande (DT).
  static const deliveryFee = 7.0;

  /// Part du livreur par course livrée (DT). [À AJUSTER]
  static const driverPerDelivery = 5.0;
}

/// Firebase (Android) : valeurs du fichier google-services.json.
///   apiKey            ← client[0].api_key[0].current_key
///   appId             ← client[0].client_info.mobilesdk_app_id
///   messagingSenderId ← project_info.project_number
///   projectId         ← project_info.project_id
/// Tant qu'elles ne sont pas remplies : mode démo (données sur le téléphone).
class FirebaseConfig {
  static const apiKey = 'A_REMPLIR';
  static const appId = 'A_REMPLIR';
  static const messagingSenderId = 'A_REMPLIR';
  static const projectId = 'A_REMPLIR';

  static bool get isConfigured => !apiKey.startsWith('A_REMPLIR');

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: '$projectId.firebasestorage.app',
  );
}
