import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/firestore_repository.dart';
import 'data/repository.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'screens/role_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await _openRepository();
  runApp(
    MultiProvider(
      providers: [
        Provider<Repository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => AppState(repo)..init()),
      ],
      child: const WaslaApp(),
    ),
  );
}

/// Firebase si configuré et joignable, sinon données fictives.
Future<Repository> _openRepository() async {
  if (!FirebaseConfig.isConfigured) return MockRepository();
  try {
    await Firebase.initializeApp(options: FirebaseConfig.android);
    final repo = FirestoreRepository();
    await repo.init().timeout(const Duration(seconds: 15));
    return repo;
  } catch (e) {
    debugPrint('Firebase indisponible, données fictives : $e');
    return MockRepository();
  }
}

class WaslaApp extends StatelessWidget {
  const WaslaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wasla Auto',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const RoleScreen(),
    );
  }
}
