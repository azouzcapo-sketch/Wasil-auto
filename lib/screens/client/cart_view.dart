import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'order_detail_screen.dart';

class CartView extends StatefulWidget {
  /// Vrai quand ouvert par-dessus une liste (pas comme onglet).
  final bool standalone;
  const CartView({super.key, this.standalone = false});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  final _form = GlobalKey<FormState>();
  late final _address =
      TextEditingController(text: context.read<Session>().profile?.address ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    if (!_form.currentState!.validate()) return;
    final session = context.read<Session>();
    final store = context.read<Store>();
    final profile = session.profile!;
    setState(() => _busy = true);
    try {
      final address = _address.text.trim();
      await session.updateAddress(address);
      final id = await store.checkout(profile, address);
      if (!mounted) return;
      setState(() => _busy = false);
      final nav = Navigator.of(context);
      if (widget.standalone) nav.popUntil((r) => r.isFirst);
      nav.push(MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: id)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('الكوموند ما تعدّاتش. ثبّت في الكونيكسيون وعاود.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final items = store.cartItems;
    return Scaffold(
      appBar: AppBar(
        title: const Text('الپانيي'),
        automaticallyImplyLeading: widget.standalone,
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.shopping_bag_outlined,
              text: 'الپانيي فارغ. لوّج على القطعة اللي تحتاجها وزيدها.')
          : Form(
              key: _form,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                for (final (p, q) in items)
                  Panel(
                    child: Row(children: [
                      PartThumb(categoryId: p.categoryId, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${money(p.price)} × $q',
                              style: const TextStyle(color: C.muted, fontSize: 13)),
                        ]),
                      ),
                      IconButton(
                        tooltip: 'نقّص',
                        onPressed: () => store.setQty(p, q - 1),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$q', style: const TextStyle(fontWeight: FontWeight.w800)),
                      IconButton(
                        tooltip: 'زيد',
                        onPressed: q >= p.stock ? null : () => store.setQty(p, q + 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ]),
                  ),
                const SizedBox(height: 8),
                const Text('وين نوصّلوها؟', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                SegmentedButton<DeliveryTarget>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                        value: DeliveryTarget.garage,
                        icon: Icon(Icons.car_repair),
                        label: Text('للميكانيسيان')),
                    ButtonSegment(
                        value: DeliveryTarget.home,
                        icon: Icon(Icons.home_outlined),
                        label: Text('للدار')),
                  ],
                  selected: {store.target},
                  onSelectionChanged: (s) => store.setTarget(s.first),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: store.target == DeliveryTarget.garage
                        ? 'إسم الميكانيسيان والعنوان'
                        : 'العنوان',
                  ),
                  validator: (v) => (v == null || v.trim().length < 5) ? 'اكتب العنوان' : null,
                ),
                const SizedBox(height: 16),
                Panel(
                  child: Column(children: [
                    _row('القطع', money(store.cartSubtotal)),
                    _row('التوصيل', money(store.deliveryFee)),
                    const Divider(),
                    _row('المجموع', money(store.cartTotal), bold: true),
                    const SizedBox(height: 4),
                    const Text('الخلاص كاش وقت التوصيل',
                        style: TextStyle(color: C.muted, fontSize: 12)),
                  ]),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: C.amber,
                      foregroundColor: C.navy,
                      minimumSize: const Size.fromHeight(56)),
                  onPressed: _busy ? null : _checkout,
                  child: Text(_busy ? 'لحظة…' : 'أكّد الكوموند · ${money(store.cartTotal)}'),
                ),
                const SizedBox(height: 24),
              ]),
            ),
    );
  }

  Widget _row(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : null))),
          Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );
}
