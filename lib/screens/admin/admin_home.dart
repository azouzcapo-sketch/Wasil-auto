import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.read<Session>();
    const titles = ['لوحة التحكم', 'الكوموندات الكل', 'المحلات', 'الكراهب', 'الإعدادات'];
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin · ${titles[_tab]}'),
        actions: [LogoutButton(onLogout: session.logout)],
      ),
      body: IndexedStack(index: _tab, children: const [
        _Dashboard(),
        _AllOrders(),
        _Shops(),
        _Vehicles(),
        _SettingsTab(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'الإحصائيات'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'الكوموندات'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'المحلات'),
          NavigationDestination(icon: Icon(Icons.directions_car_outlined), label: 'الكراهب'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'الإعدادات'),
        ],
      ),
    );
  }
}

// ---------------- Statistiques ----------------

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final orders = store.orders;
    final now = DateTime.now();
    final today = orders.where((o) =>
        o.createdAt.year == now.year &&
        o.createdAt.month == now.month &&
        o.createdAt.day == now.day);
    final delivered = orders.where((o) => o.status == OrderStatus.delivered);
    final revenue = delivered.fold(0.0, (s, o) => s + o.total);
    final fees = delivered.fold(0.0, (s, o) => s + o.deliveryFee);
    final open = orders.where((o) => o.status.isOpen).length;
    final returned = orders.where((o) => o.status == OrderStatus.returned).length;

    // Ventes livrées par magasin.
    final byShop = <String, double>{};
    for (final o in delivered) {
      for (final l in o.lines) {
        byShop[l.shopId] = (byShop[l.shopId] ?? 0) + l.total;
      }
    }
    final ranking = byShop.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return ListView(padding: const EdgeInsets.all(16), children: [
      if (!store.isLive)
        const Panel(
          child: Text(
              'Mode démo: الأرقام هاذي متاع التليفون هذا برك. كي نربطو Firebase تولّي متاع الناس الكل.',
              style: TextStyle(color: C.amberDark)),
        ),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.7,
        children: [
          _Kpi('كوموندات اليوم', '${today.length}', Icons.today_outlined),
          _Kpi('مفتوحين توا', '$open', Icons.pending_actions_outlined),
          _Kpi('مبيعات (توصلت)', money(revenue), Icons.payments_outlined),
          _Kpi('مداخيل التوصيل', money(fees), Icons.local_shipping_outlined),
          _Kpi('توصلت', '${delivered.length}', Icons.check_circle_outline),
          _Kpi('ترجعت', '$returned', Icons.undo),
        ],
      ),
      const SizedBox(height: 16),
      const Text('المحلات حسب المبيعات', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      if (ranking.isEmpty)
        const Text('مازال ما فما حتى بيعة توصلت.', style: TextStyle(color: C.muted))
      else
        for (final e in ranking)
          Panel(
            child: Row(children: [
              const Icon(Icons.storefront_outlined, color: C.navy),
              const SizedBox(width: 10),
              Expanded(child: Text(store.shopName(e.key))),
              Text(money(e.value), style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
    ]);
  }
}

class _Kpi extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Kpi(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) => Panel(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: C.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: C.muted)),
              ),
            ]),
            FittedBox(
              child: Text(value,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
}

// ---------------- Toutes les commandes ----------------

class _AllOrders extends StatefulWidget {
  const _AllOrders();
  @override
  State<_AllOrders> createState() => _AllOrdersState();
}

class _AllOrdersState extends State<_AllOrders> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final list = store.orders.where((o) => _filter == null || o.status == _filter).toList();
    return Column(children: [
      SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text('الكل (${store.orders.length})'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
            ),
            for (final s in OrderStatus.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(s.short),
                  selected: _filter == s,
                  onSelected: (_) => setState(() => _filter = s),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: list.isEmpty
            ? const EmptyState(icon: Icons.inbox_outlined, text: 'ما فما حتى كوموند.')
            : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
                for (final o in list)
                  OrderCard(
                    order: o,
                    shopName: store.shopName,
                    actions: [
                      Expanded(
                        child: Text(
                            '${o.createdAt.day}/${o.createdAt.month} · ${o.clientPhone}',
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: C.muted, fontSize: 12)),
                      ),
                      PopupMenuButton<OrderStatus>(
                        tooltip: 'بدّل الحالة',
                        onSelected: (s) => store.setStatus(o, s),
                        itemBuilder: (_) => [
                          for (final s in OrderStatus.values)
                            PopupMenuItem(value: s, child: Text(s.label)),
                        ],
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 4),
                            Text('الحالة', style: TextStyle(fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                      CallButton(phone: o.clientPhone, tooltip: 'كلّم الحريف'),
                    ],
                  ),
              ]),
      ),
    ]);
  }
}

// ---------------- Magasins ----------------

class _Shops extends StatelessWidget {
  const _Shops();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: C.amber,
        foregroundColor: C.navy,
        onPressed: () => _edit(context, null),
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('زيد محل'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        for (final s in store.shops)
          Panel(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.storefront,
                  color: s.active ? C.navy : C.line),
              title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                  '${s.city} · ${store.ordersOfShop(s.id).length} كوموند${s.active ? '' : ' · موقوف'}'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _edit(context, s),
            ),
          ),
      ]),
    );
  }

  Future<void> _edit(BuildContext context, Shop? shop) async {
    final store = context.read<Store>();
    final name = TextEditingController(text: shop?.name);
    final city = TextEditingController(text: shop?.city);
    final phone = TextEditingController(text: shop?.phone);
    var active = shop?.active ?? true;
    final result = await showDialog<Shop>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(shop == null ? 'محل جديد' : 'بدّل المحل'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'الإسم')),
              const SizedBox(height: 10),
              TextField(controller: city, decoration: const InputDecoration(labelText: 'المدينة')),
              const SizedBox(height: 10),
              TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'التليفون')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('يخدم'),
                value: active,
                onChanged: (v) => setD(() => active = v),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('بطّل')),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                Navigator.pop(
                    ctx,
                    Shop(
                      id: shop?.id ?? '',
                      name: name.text.trim(),
                      city: city.text.trim(),
                      phone: phone.text.trim(),
                      active: active,
                    ));
              },
              child: const Text('سجّل'),
            ),
          ],
        ),
      ),
    );
    if (result != null) await store.repo.saveShop(result);
  }
}

// ---------------- Voitures ----------------

class _Vehicles extends StatelessWidget {
  const _Vehicles();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: C.amber,
        foregroundColor: C.navy,
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('زيد كرهبة'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        const Text('الكراهب اللي يختار منهم الحريف، والمحل يختار مع أما موديل تمشي القطعة.',
            style: TextStyle(color: C.muted, fontSize: 13)),
        const SizedBox(height: 10),
        for (final v in store.vehicles)
          Panel(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.directions_car, color: C.navy),
              title: Text(v.label, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(v.engine),
              trailing: IconButton(
                tooltip: 'فسّخ',
                icon: const Icon(Icons.delete_outline, color: C.red),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('تفسخ الكرهبة هاذي؟'),
                      content: Text(v.full),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('لا')),
                        FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: C.red),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('فسّخ')),
                      ],
                    ),
                  );
                  if (ok == true) await store.deleteVehicle(v);
                },
              ),
            ),
          ),
      ]),
    );
  }

  Future<void> _add(BuildContext context) async {
    final store = context.read<Store>();
    final make = TextEditingController();
    final model = TextEditingController();
    final year = TextEditingController();
    final engine = TextEditingController();
    final v = await showDialog<Vehicle>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('كرهبة جديدة'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: make,
                decoration: const InputDecoration(labelText: 'الماركة (مثلا Peugeot)')),
            const SizedBox(height: 10),
            TextField(
                controller: model,
                decoration: const InputDecoration(labelText: 'الموديل (مثلا 208)')),
            const SizedBox(height: 10),
            TextField(
                controller: year,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'العام')),
            const SizedBox(height: 10),
            TextField(
                controller: engine,
                decoration: const InputDecoration(labelText: 'الموتور (مثلا 1.2 essence)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('بطّل')),
          FilledButton(
            onPressed: () {
              final y = int.tryParse(year.text.trim());
              if (make.text.trim().isEmpty || model.text.trim().isEmpty || y == null) {
                return;
              }
              Navigator.pop(ctx,
                  Vehicle(make.text.trim(), model.text.trim(), y, engine.text.trim()));
            },
            child: const Text('سجّل'),
          ),
        ],
      ),
    );
    if (v != null) await store.saveVehicle(v);
  }
}

// ---------------- Réglages ----------------

class _SettingsTab extends StatefulWidget {
  const _SettingsTab();
  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  final _form = GlobalKey<FormState>();
  late final Settings _s = context.read<Store>().settings;
  late final _pin = TextEditingController(text: _s.adminPin);
  late final _fee = TextEditingController(text: _s.deliveryFee.toStringAsFixed(3));
  late final _driver =
      TextEditingController(text: _s.driverPerDelivery.toStringAsFixed(3));
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    _fee.dispose();
    _driver.dispose();
    super.dispose();
  }

  double? _num(String v) => double.tryParse(v.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<Store>().saveSettings(Settings(
            adminPin: _pin.text.trim(),
            deliveryFee: _num(_fee.text)!,
            driverPerDelivery: _num(_driver.text)!,
          ));
      messenger.showSnackBar(const SnackBar(content: Text('تسجّل ✓')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('ما تسجّلش. عاود.')));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    String? money3(String? v) {
      final n = _num(v ?? '');
      return (n == null || n < 0) ? 'رقم موش صحيح' : null;
    }

    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        TextFormField(
          controller: _pin,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              labelText: 'كود الـAdmin', helperText: '4 أرقام على الأقل. ما تعطيه لحد.'),
          validator: (v) => (v == null || v.trim().length < 4) ? 'على الأقل 4 أرقام' : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _fee,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'سوم التوصيل', suffixText: 'د.ت'),
          validator: money3,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _driver,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'ربح الليفرور على كل توصيلة', suffixText: 'د.ت'),
          validator: money3,
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'لحظة…' : 'سجّل الإعدادات'),
        ),
      ]),
    );
  }
}
