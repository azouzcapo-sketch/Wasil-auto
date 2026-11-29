import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'driver_screen.dart';
import 'shop_screen.dart';

/// Écran de départ : choisir l'espace Client ou Livreur.
/// En production : remplacé par la connexion (numéro de téléphone + code SMS),
/// et le rôle vient du compte.
class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Icon(Icons.local_shipping_outlined,
                  size: 56, color: AppColors.accent),
              const SizedBox(height: 16),
              Text('Wasla Auto',
                  style: t.headlineMedium?.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Pièce auto, twsilek fi 2 swaye3.',
                  style: TextStyle(color: AppColors.mutedOnDark, fontSize: 16)),
              const Spacer(),
              Text(
                context.watch<AppState>().isLive
                    ? '● Connecté au serveur'
                    : '○ Mode démo (données fictives)',
                style: const TextStyle(color: AppColors.mutedOnDark, fontSize: 13),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HomeScreen())),
                child: const Text('Je suis client'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF4A4A52)),
                ),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DriverScreen())),
                child: const Text('Je suis livreur'),
              ),
              const SizedBox(height: 12),
              TextButton(
                style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: Colors.white),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ShopPickScreen())),
                child: const Text('Je suis un magasin'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
