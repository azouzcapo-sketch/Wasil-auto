import 'package:firebase_core/firebase_core.dart';

/// Configuration Firebase (Android), à remplir avec les valeurs du fichier
/// google-services.json de ton projet Firebase :
///   apiKey            ← client[0].api_key[0].current_key
///   appId             ← client[0].client_info.mobilesdk_app_id
///   messagingSenderId ← project_info.project_number
///   projectId         ← project_info.project_id
///
/// Tant que ces valeurs ne sont pas remplies, l'application utilise les
/// données fictives.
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
