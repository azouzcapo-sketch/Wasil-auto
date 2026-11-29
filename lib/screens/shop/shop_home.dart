import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'part_form_screen.dart';

class ShopHome extends StatelessWidget {
  const ShopHome({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<Session>();
    final store = context.watch<Store>();
    final shopId = session.profile!.shopId ?? '';
    final pending =
        store.ordersOfShop(shopId).where((o) => o.status == OrderStatus.placed).length;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(store.shopName(shopId)),
          actions: [LogoutButton(onLogout: session.logout)],
          bottom: TabBar(
            labelColor: C.amber,
            unselectedLabelColor: C.onNavyMuted,
            indicatorColor: C.amber,
            tabs: [
              Tab(text: pending > 0 ? 'الكوموندات ($pending)' : 'الكوموندات'),
              const Tab(text: 'القطع متاعي'),
            ],
          ),
        ),
        body: TabBarView(children: [
          _ShopOrders(shopId: shopId),
          _ShopParts(shopId: shopId),
        ]),
      ),
    );
  }
}

class _ShopOrders extends StatelessWidget {
  final String shopId;
  const _ShopOrders({required this.shopId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final orders = store.ordersOfShop(shopId);
    final open = orders.where((o) => o.status.isOpen).toList();
    final done = orders.where((o) => !o.status.isOpen).take(20).toList();
    if (orders.isEmpty) {
      return const EmptyState(icon: Icons.inbox_outlined, text: 'ما فما حتى كوموند توا.');
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final o in open)
        OrderCard(
          order: o,
          shopName: store.shopName,
          showShops: false,
          actions: [
            if (o.status == OrderStatus.placed) ...[
              Expanded(
                child: FilledButton(
                  onPressed: () => store.setStatus(o, OrderStatus.ready),
                  child: const Text('الكوموند حاضرة'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: C.red),
                onPressed: () => store.setStatus(o, OrderStatus.cancelled),
                child: const Text('ما عنديش'),
              ),
            ] else
              const Expanded(
                child: Text('✓ حاضرة، تستنّى ولا مع الليفرور',
                    style: TextStyle(color: C.green, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(width: 8),
            CallButton(phone: o.clientPhone, tooltip: 'كلّم الحريف'),
          ],
        ),
      if (done.isNotEmpty) ...[
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('الكوموندات القديمة', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        for (final o in done) OrderCard(order: o, shopName: store.shopName, showShops: false),
      ],
    ]);
  }
}

class _ShopParts extends StatefulWidget {
  final String shopId;
  const _ShopParts({required this.shopId});
  @override
  State<_ShopParts> createState() => _ShopPartsState();
}

class _ShopPartsState extends State<_ShopParts> {
  late Future<List<Part>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = context.read<Repository>().parts(shopId: widget.shopId);

  Future<void> _edit(Part? p) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => PartFormScreen(shopId: widget.shopId, part: p)));
    if (changed == true && mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: C.amber,
        foregroundColor: C.navy,
        onPressed: () => _edit(null),
        icon: const Icon(Icons.add),
        label: const Text('زيد قطعة'),
      ),
      body: FutureBuilder<List<Part>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final parts = snap.data!;
          if (parts.isEmpty) {
            return const EmptyState(
                icon: Icons.inventory_2_outlined, text: 'مازلت ما زدت حتى قطعة.');
          }
          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
            for (final p in parts)
              Panel(
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  leading: PartThumb(categoryId: p.categoryId, size: 46),
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '${store.categoryLabel(p.categoryId)} · ${money(p.price)} · ستوك: ${p.stock}'),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _edit(p),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
