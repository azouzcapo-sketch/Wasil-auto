import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'order_detail_screen.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final me = context.read<Session>().profile!;
    final orders = store.ordersOfClient(me.id);
    return Scaffold(
      appBar: AppBar(title: const Text('كوموندياتي'), automaticallyImplyLeading: false),
      body: orders.isEmpty
          ? const EmptyState(icon: Icons.receipt_long_outlined, text: 'مازلت ما كومونديت حتى شي.')
          : ListView(padding: const EdgeInsets.all(16), children: [
              for (final o in orders)
                GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(orderId: o.id))),
                  child: Panel(
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('كوموند #${o.shortId}',
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text('${o.lines.length} قطعة · ${money(o.total)}',
                              style: const TextStyle(color: C.muted, fontSize: 13)),
                        ]),
                      ),
                      StatusChip(o.status),
                      const Icon(Icons.chevron_left, color: C.muted),
                    ]),
                  ),
                ),
            ]),
    );
  }
}
