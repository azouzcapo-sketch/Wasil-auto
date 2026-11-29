import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/category_icon.dart';

/// Choisir son magasin. En production : lié au compte du magasin.
class ShopPickScreen extends StatelessWidget {
  const ShopPickScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Mon magasin')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('E5tar el magasin mte3ek :',
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 12),
          for (final s in state.shops)
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text(s.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => ShopScreen(shop: s))),
              ),
            ),
        ],
      ),
    );
  }
}

class ShopScreen extends StatelessWidget {
  final Shop shop;
  const ShopScreen({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(shop.name),
          bottom: const TabBar(tabs: [
            Tab(text: 'Commandes'),
            Tab(text: 'Mes pièces'),
          ]),
        ),
        body: TabBarView(children: [
          _ShopOrders(shop: shop),
          _ShopParts(shop: shop),
        ]),
      ),
    );
  }
}

// ---------------- Commandes ----------------

class _ShopOrders extends StatelessWidget {
  final Shop shop;
  const _ShopOrders({required this.shop});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final orders = state.jobs.where((j) => j.pickup.contains(shop.name)).toList();
    if (orders.isEmpty) {
      return const Center(child: Text('Ma fama 7atta commande lel magasin tawa.'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final o in orders)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(o.client,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                  Text(o.status.label,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
                const SizedBox(height: 6),
                Text('Livrer : ${o.address}', style: const TextStyle(fontSize: 13)),
                Text('Total : ${formatDt(o.cashToCollect)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Row(children: [
                  if (o.status == OrderStatus.confirmed)
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            state.setJobStatus(o, OrderStatus.preparing),
                        child: const Text('Commande prête'),
                      ),
                    )
                  else
                    const Expanded(
                      child: Text('✓ Prête pour le livreur',
                          style: TextStyle(
                              color: AppColors.greenText,
                              fontWeight: FontWeight.w600)),
                    ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: 'Appeler le client',
                    onPressed: () => launchUrl(
                        Uri.parse('tel:${o.phone.replaceAll(' ', '')}')),
                    icon: const Icon(Icons.call_outlined),
                  ),
                ]),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------- Pièces ----------------

class _ShopParts extends StatefulWidget {
  final Shop shop;
  const _ShopParts({required this.shop});
  @override
  State<_ShopParts> createState() => _ShopPartsState();
}

class _ShopPartsState extends State<_ShopParts> {
  late Future<List<Part>> _parts;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _parts = context.read<Repository>().shopParts(widget.shop.id);
  }

  Future<void> _edit(Part? part) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => PartFormScreen(shopId: widget.shop.id, part: part)));
    if (saved == true && mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(null),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter une pièce'),
      ),
      body: FutureBuilder<List<Part>>(
        future: _parts,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final parts = snap.data!;
          if (parts.isEmpty) {
            return const Center(child: Text('Mazelt ma zedt 7atta pièce.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: parts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final p = parts[i];
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  leading: PartThumb(categoryId: p.categoryId, size: 48),
                  title: Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${formatDt(p.price)} · ${p.inStock ? 'En stock' : 'Rupture'}'),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _edit(p),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PartFormScreen extends StatefulWidget {
  final String shopId;
  final Part? part;
  const PartFormScreen({super.key, required this.shopId, this.part});

  @override
  State<PartFormScreen> createState() => _PartFormScreenState();
}

class _PartFormScreenState extends State<PartFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.part?.name);
  late final _brand = TextEditingController(text: widget.part?.brand);
  late final _ref = TextEditingController(text: widget.part?.reference);
  late final _price = TextEditingController(
      text: widget.part == null ? '' : widget.part!.price.toStringAsFixed(3));
  late String? _category = widget.part?.categoryId;
  late bool _inStock = widget.part?.inStock ?? true;
  late final Set<String> _fits = {...?widget.part?.fits};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _ref.dispose();
    _price.dispose();
    super.dispose();
  }

  double? _parsePrice(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final part = Part(
      id: widget.part?.id ?? '',
      categoryId: _category!,
      name: _name.text.trim(),
      brand: _brand.text.trim(),
      reference: _ref.text.trim(),
      price: _parsePrice(_price.text)!,
      shopId: widget.shopId,
      inStock: _inStock,
      fits: _fits.toList(),
    );
    try {
      await context.read<Repository>().savePart(part);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Ma tsajjeltch. Thabbet fil connexion w 3awed.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final models = {for (final v in state.vehicles) v.makeModel}.toList();
    const border = OutlineInputBorder();
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.part == null ? 'Nouvelle pièce' : 'Modifier la pièce')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nom de la pièce', border: border),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Catégorie', border: border),
              items: [
                for (final c in state.categories)
                  DropdownMenuItem(value: c.id, child: Text(c.label)),
              ],
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _brand,
                  decoration: const InputDecoration(labelText: 'Marque', border: border),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _ref,
                  decoration: const InputDecoration(labelText: 'Référence', border: border),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Prix', suffixText: 'DT', border: border),
              validator: (v) {
                final p = _parsePrice(v ?? '');
                return (p == null || p <= 0) ? 'Prix invalide' : null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('En stock'),
              value: _inStock,
              onChanged: (v) => setState(() => _inStock = v),
            ),
            const SizedBox(height: 8),
            const Text('Compatible avec (rien = toutes les voitures)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final m in models)
                FilterChip(
                  label: Text(m),
                  selected: _fits.contains(m),
                  onSelected: (on) =>
                      setState(() => on ? _fits.add(m) : _fits.remove(m)),
                ),
            ]),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Enregistrement…' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
