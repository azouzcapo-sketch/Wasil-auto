import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config.dart';
import '../../data/models.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class DriverHome extends StatelessWidget {
  const DriverHome({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<Session>();
    final me = session.profile!;
    final store = context.watch<Store>();
    final available = store.orders.where((o) => o.status == OrderStatus.ready).toList();
    final mine = store.orders.where((o) => o.driverId == me.id).toList();
    final onRoad = mine.where((o) => o.status == OrderStatus.pickedUp).toList();
    final delivered = mine.where((o) => o.status == OrderStatus.delivered).toList();
    final cash = delivered.fold(0.0, (s, o) => s + o.total);
    final earn = delivered.length * AppConfig.driverPerDelivery;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('ليفرور · ${me.name}'),
          actions: [LogoutButton(onLogout: session.logout)],
          bottom: TabBar(
            labelColor: C.amber,
            unselectedLabelColor: C.onNavyMuted,
            indicatorColor: C.amber,
            tabs: [
              Tab(text: 'متوفرين (${available.length})'),
              Tab(text: 'متاعي (${onRoad.length})'),
            ],
          ),
        ),
        body: Column(children: [
          Container(
            color: C.navy,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(children: [
              _Stat('توصيلات', '${delivered.length}'),
              const SizedBox(width: 8),
              _Stat('كاش لمّيتو', money(cash)),
              const SizedBox(width: 8),
              _Stat('ربحك', money(earn)),
            ]),
          ),
          Expanded(
            child: TabBarView(children: [
              // Commandes prêtes, à prendre.
              available.isEmpty
                  ? const EmptyState(
                      icon: Icons.delivery_dining_outlined,
                      text: 'ما فما حتى كوموند حاضرة توا. تجيك وحدها كي يحضّرها المحل.')
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      for (final o in available)
                        OrderCard(order: o, shopName: store.shopName, actions: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => store.takeOrder(o, me),
                              icon: const Icon(Icons.check),
                              label: const Text('خذيتها من المحل'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CallButton(phone: o.clientPhone, tooltip: 'كلّم الحريف'),
                        ]),
                    ]),
              // Mes courses en cours.
              onRoad.isEmpty
                  ? const EmptyState(icon: Icons.route_outlined, text: 'ما عندكش كوموند في الطريق.')
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      for (final o in onRoad)
                        OrderCard(order: o, shopName: store.shopName, actions: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: C.green),
                              onPressed: () => store.setStatus(o, OrderStatus.delivered),
                              child: Text('توصلت · ${money(o.total)}'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(foregroundColor: C.red),
                            onPressed: () => store.setStatus(o, OrderStatus.returned),
                            child: const Text('رجعت'),
                          ),
                          const SizedBox(width: 8),
                          CallButton(phone: o.clientPhone, tooltip: 'كلّم الحريف'),
                        ]),
                    ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.navy2, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: C.onNavyMuted, fontSize: 12)),
            FittedBox(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ]),
        ),
      );
}
