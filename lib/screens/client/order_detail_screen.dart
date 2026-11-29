import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Suivi d'une commande côté client (mis à jour en temps réel).
class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final o = store.orderById(orderId);
    return Scaffold(
      appBar: AppBar(title: Text(o == null ? 'الكوموند' : 'كوموند #${o.shortId}')),
      body: o == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.status.label,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  if (o.status == OrderStatus.returned || o.status == OrderStatus.cancelled)
                    StatusChip(o.status)
                  else
                    for (final s in trackingSteps)
                      _Step(
                        status: s,
                        current: o.status,
                        isLast: s == trackingSteps.last,
                      ),
                ]),
              ),
              if (o.driverName != null)
                Panel(
                  child: Row(children: [
                    const CircleAvatar(
                        backgroundColor: C.amberSoft,
                        child: Icon(Icons.delivery_dining, color: C.navy)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('الليفرور: ${o.driverName}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ]),
                ),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('القطع', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  for (final l in o.lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(children: [
                        Expanded(child: Text('${l.name} ×${l.qty}')),
                        Text(money(l.total)),
                      ]),
                    ),
                  const Divider(),
                  Row(children: [
                    const Expanded(child: Text('التوصيل')),
                    Text(money(o.deliveryFee)),
                  ]),
                  Row(children: [
                    const Expanded(
                        child: Text('تخلّص كاش', style: TextStyle(fontWeight: FontWeight.w800))),
                    Text(money(o.total), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 8),
                  Text('العنوان: ${o.address}', style: const TextStyle(color: C.muted)),
                  if (o.vehicle.isNotEmpty)
                    Text('الكرهبة: ${o.vehicle}', style: const TextStyle(color: C.muted)),
                ]),
              ),
              if (o.status == OrderStatus.placed)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: C.red),
                  onPressed: () => store.setStatus(o, OrderStatus.cancelled),
                  child: const Text('ألغي الكوموند'),
                ),
            ]),
    );
  }
}

class _Step extends StatelessWidget {
  final OrderStatus status;
  final OrderStatus current;
  final bool isLast;
  const _Step({required this.status, required this.current, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final cur = trackingSteps.indexOf(current);
    final me = trackingSteps.indexOf(status);
    final done = me <= cur;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? C.amber : Colors.white,
              border: Border.all(color: done ? C.amber : C.line, width: 2),
            ),
            child: done ? const Icon(Icons.check, size: 12, color: C.navy) : null,
          ),
          if (!isLast)
            Expanded(child: Container(width: 2, color: me < cur ? C.amber : C.line)),
        ]),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Text(status.label,
              style: TextStyle(
                fontWeight: status == current ? FontWeight.w800 : FontWeight.w500,
                color: done ? C.text : C.muted,
              )),
        ),
      ]),
    );
  }
}
