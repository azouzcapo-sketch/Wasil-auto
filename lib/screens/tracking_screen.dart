import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  static const _headlines = {
    OrderStatus.confirmed: 'Commande confirmée',
    OrderStatus.preparing: 'Préparation des pièces…',
    OrderStatus.onTheWay: 'Le livreur est en route',
    OrderStatus.delivered: 'Pièces livrées, bonne route !',
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final order = state.activeOrder;
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mes commandes')),
        body: const Center(child: Text('Ma fama 7atta commande en cours.')),
      );
    }
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Column(
        children: [
          // Zone carte : à remplacer par google_maps_flutter + position GPS du livreur.
          Stack(children: [
            Container(
              height: 300,
              width: double.infinity,
              color: const Color(0xFFE9EEF0),
              alignment: Alignment.center,
              child: const Icon(Icons.map_outlined, size: 64, color: Color(0xFF9AA5AA)),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 12,
              child: IconButton.filled(
                style: IconButton.styleFrom(
                    backgroundColor: Colors.white, foregroundColor: AppColors.ink),
                tooltip: 'Retour',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
          ]),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                    'Commande #${order.id} · ${order.target == DeliveryTarget.garage ? 'Livraison au garage' : 'Livraison à domicile'}',
                    style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 4),
                Text(_headlines[order.status]!, style: t.titleLarge),
                const SizedBox(height: 18),
                for (final s in OrderStatus.values)
                  _StepRow(
                    status: s,
                    current: order.status,
                    isLast: s == OrderStatus.values.last,
                    subtitle: s == OrderStatus.delivered
                        ? 'À payer : ${formatDt(order.total)}'
                        : null,
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.amberSoft,
                        child: Icon(Icons.person_outline, color: AppColors.ink)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('[NOM DU LIVREUR]',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('Utilitaire',
                              style: TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    IconButton.filled(
                      tooltip: 'Appeler le livreur',
                      onPressed: () => launchUrl(Uri.parse('tel:+21600000000')),
                      icon: const Icon(Icons.call),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                if (order.status != OrderStatus.delivered)
                  OutlinedButton(
                    onPressed: state.advanceOrder,
                    child: const Text('Démo : étape suivante'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final OrderStatus status;
  final OrderStatus current;
  final bool isLast;
  final String? subtitle;
  const _StepRow(
      {required this.status,
      required this.current,
      required this.isLast,
      this.subtitle});

  @override
  Widget build(BuildContext context) {
    final done = status.index <= current.index;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.accent : Colors.white,
                border: done ? null : Border.all(color: AppColors.line, width: 2),
              ),
            ),
            if (!isLast)
              Expanded(
                child: Container(
                  width: 2,
                  color: status.index < current.index
                      ? AppColors.accent
                      : AppColors.line,
                ),
              ),
          ]),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          status == current ? FontWeight.w700 : FontWeight.w500,
                      color: done ? AppColors.ink : const Color(0xFF6E6E76),
                    )),
                if (subtitle != null)
                  Text(subtitle!,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
