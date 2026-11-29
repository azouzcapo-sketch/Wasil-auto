import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'cart_view.dart';

/// Liste des pièces d'une catégorie, ou résultats d'une recherche.
class PartsScreen extends StatefulWidget {
  final PartCategory? category;
  final String? query;
  const PartsScreen({super.key, this.category, this.query});

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  late Future<List<Part>> _future;

  @override
  void initState() {
    super.initState();
    final repo = context.read<Repository>();
    _future = repo.parts(categoryId: widget.category?.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final title = widget.query != null ? '« ${widget.query} »' : widget.category!.label;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title),
          Text('تمشي مع: ${store.vehicle?.label ?? 'الكراهب الكل'}',
              style: const TextStyle(fontSize: 12, color: C.onNavyMuted)),
        ]),
      ),
      body: FutureBuilder<List<Part>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return const EmptyState(
                icon: Icons.wifi_off, text: 'مشكل في الكونيكسيون. عاود بعد شوية.');
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final shopsOk = {for (final s in store.shops) if (s.active) s.id};
          final parts = snap.data!
              .where((p) => p.fitsVehicle(store.vehicle))
              .where((p) => shopsOk.isEmpty || shopsOk.contains(p.shopId))
              .where((p) => widget.query == null || matchesQuery(p, widget.query!))
              .toList()
            ..sort((a, b) => (b.inStock ? 1 : 0) - (a.inStock ? 1 : 0));
          if (parts.isEmpty) {
            return const EmptyState(
                icon: Icons.search_off,
                text: 'ما لقينا حتى قطعة تمشي مع كرهبتك. جرّب كلمة أخرى.');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: parts.length,
            itemBuilder: (_, i) => PartTile(part: parts[i]),
          );
        },
      ),
      bottomNavigationBar: store.cartCount == 0
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: C.amber,
                      foregroundColor: C.navy,
                      minimumSize: const Size.fromHeight(54)),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const CartView(standalone: true))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('الپانيي (${store.cartCount})'),
                    Text(money(store.cartSubtotal)),
                  ]),
                ),
              ),
            ),
    );
  }
}

class PartTile extends StatelessWidget {
  final Part part;
  const PartTile({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final qty = store.qtyOf(part);
    return Panel(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PartThumb(categoryId: part.categoryId),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(part.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Text('${part.brand} · ${part.reference}',
                style: const TextStyle(fontSize: 12, color: C.muted)),
            Text(store.shopName(part.shopId),
                style: const TextStyle(fontSize: 12, color: C.muted)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(money(part.price),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(part.inStock ? 'موجودة (${part.stock})' : 'موش موجودة توا',
                      style: TextStyle(
                          fontSize: 12,
                          color: part.inStock ? C.green : C.red,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
              if (!part.inStock)
                const SizedBox.shrink()
              else if (qty == 0)
                FilledButton.icon(
                  onPressed: () => store.setQty(part, 1),
                  icon: const Icon(Icons.add_shopping_cart, size: 18),
                  label: const Text('زيد'),
                )
              else
                Row(children: [
                  IconButton.outlined(
                    tooltip: 'نقّص',
                    onPressed: () => store.setQty(part, qty - 1),
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  IconButton.filled(
                    tooltip: 'زيد',
                    onPressed: qty >= part.stock ? null : () => store.setQty(part, qty + 1),
                    icon: const Icon(Icons.add),
                  ),
                ]),
            ]),
          ]),
        ),
      ]),
    );
  }
}
