import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repository.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'screens/role_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final Repository repo = MockRepository();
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
