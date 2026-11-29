import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: Column(children: [
                Row(children: [
                  IconButton(
                    tooltip: 'Retour',
                    color: Colors.white,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Wasla Auto · Livreur',
                            style: TextStyle(color: AppColors.mutedOnDark, fontSize: 12)),
                        Text('Ahla bik',
                            style: t.titleLarge?.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          state.online ? AppColors.green : const Color(0xFF3A3A40),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: state.toggleOnline,
                    child: Text(state.online ? '● En ligne' : '○ Hors ligne'),
                  ),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  _Stat(label: 'Courses', value: '${state.deliveredCount}'),
                  const SizedBox(width: 10),
                  _Stat(label: 'Cash collecté', value: formatDt(state.cashCollected)),
                  const SizedBox(width: 10),
                  _Stat(label: 'Gains', value: formatDt(state.earnings)),
                ]),
              ]),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.ground,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text('Courses du jour', style: t.titleMedium),
                    const SizedBox(height: 12),
                    for (final j in state.jobs) _JobCard(job: j, state: state),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: AppColors.ink2, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: AppColors.mutedOnDark, fontSize: 12)),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(value,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      );
}

class _JobCard extends StatelessWidget {
  final DeliveryJob job;
  final AppState state;
  const _JobCard({required this.job, required this.state});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (job.status) {
      OrderStatus.confirmed ||
      OrderStatus.preparing =>
        ('À récupérer', AppColors.amberSoft, AppColors.amberText),
      OrderStatus.onTheWay => ('En route', AppColors.amberSoft, AppColors.amberText),
      OrderStatus.delivered => ('Livré', AppColors.greenSoft, AppColors.greenText),
      OrderStatus.returned => ('Retour', AppColors.redSoft, AppColors.redText),
    };
    final onTheWay = job.status == OrderStatus.onTheWay;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(job.client,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration:
                  BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
            ),
          ]),
          const SizedBox(height: 8),
          Text('Récupérer : ${job.pickup}', style: const TextStyle(fontSize: 13)),
          Text('Livrer : ${job.address}', style: const TextStyle(fontSize: 13)),
          Text('À encaisser : ${formatDt(job.cashToCollect)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          if (job.isOpen) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => state.setJobStatus(job,
                      onTheWay ? OrderStatus.delivered : OrderStatus.onTheWay),
                  child: Text(onTheWay ? 'Livré' : 'Pièces récupérées'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => state.setJobStatus(job, OrderStatus.returned),
                  child: const Text('Retour'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Appeler le client',
                onPressed: () => launchUrl(Uri.parse('tel:${job.phone.replaceAll(' ', '')}')),
                icon: const Icon(Icons.call_outlined),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}
