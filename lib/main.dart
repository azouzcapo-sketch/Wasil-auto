import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'config.dart';
import 'data/firestore_repository.dart';
import 'data/models.dart';
import 'data/repository.dart';
import 'screens/admin/admin_home.dart';
import 'screens/client/client_home.dart';
import 'screens/driver/driver_home.dart';
import 'screens/login_screen.dart';
import 'screens/shop/shop_home.dart';
import 'state/session.dart';
import 'state/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await _openRepository();
  final session = Session(repo);
  final store = Store(repo);
  session.addListener(() => store.setViewer(session.profile));
  store.init();
  session.load();
  runApp(MultiProvider(
    providers: [
      Provider<Repository>.value(value: repo),
      ChangeNotifierProvider.value(value: session),
      ChangeNotifierProvider.value(value: store),
    ],
    child: const WasiliApp(),
  ));
}

/// Raison du passage en mode démo (affichée sur l'écran de connexion).
String? firebaseError;

/// Firebase si configuré et joignable, sinon mode démo.
Future<Repository> _openRepository() async {
  if (!FirebaseConfig.isConfigured) return DemoRepository();
  try {
    await Firebase.initializeApp(options: FirebaseConfig.android);
    final repo = FirestoreRepository();
    await repo.signIn().timeout(const Duration(seconds: 15));
    return repo;
  } catch (e) {
    debugPrint('Firebase indisponible, mode démo : $e');
    firebaseError = e.toString();
    return DemoRepository();
  }
}

class WasiliApp extends StatelessWidget {
  const WasiliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('ar', 'TN'),
      supportedLocales: const [Locale('ar', 'TN'), Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    if (session.loading) {
      return const Scaffold(
        backgroundColor: C.navy,
        body: Center(child: CircularProgressIndicator(color: C.amber)),
      );
    }
    final p = session.profile;
    if (p == null) return const LoginScreen();
    return switch (p.role) {
      Role.client => const ClientHome(),
      Role.shop => const ShopHome(),
      Role.driver => const DriverHome(),
      Role.admin => const AdminHome(),
    };
  }
}
