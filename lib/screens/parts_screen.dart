import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'tracking_screen.dart';
import '../widgets/category_icon.dart';

class PartsScreen extends StatefulWidget {
  final PartCategory? category;
  final String? query;
  const PartsScreen({super.key, this.category, this.query})
      : assert(category != null || query != null);

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  late Future<List<Part>> _parts;
  bool _ordering = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final repo = context.read<Repository>();
    _parts = widget.query != null
        ? repo.searchParts(widget.query!, vehicle: state.vehicle)
        : repo.parts(categoryId: widget.category!.id, vehicle: state.vehicle);
  }

  Future<void> _order(AppState state) async {
    final customer = await showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CheckoutSheet(),
    );
    if (customer == null || !mounted) return;
    setState(() => _ordering = true);
    try {
      await state.placeOrder(customer);
    } catch (_) {
      if (mounted) {
        setState(() => _ordering = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Commande ma t3addetch. Thabbet fil connexion w 3awed.')));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _ordering = false);
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TrackingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                widget.query != null
                    ? '« ${widget.query} »'
                    : widget.category!.label,
                style: Theme.of(context).textTheme.titleLarge),
            Text('Compatibles : ${state.vehicle?.short ?? '—'}',
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ],
        ),
      ),
      body: FutureBuilder<List<Part>>(
        future: _parts,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final parts = snap.data!;
          if (parts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Ma l9ina 7atta pièce compatible m3a karhbtek. Jarreb kelma o5ra.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: parts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _PartCard(part: parts[i], state: state),
          );
        },
      ),
      bottomNavigationBar: state.cartCount == 0
          ? null
          : _CartBar(
              state: state,
              ordering: _ordering,
              onOrder: () => _order(state),
            ),
    );
  }
}

class _PartCard extends StatelessWidget {
  final Part part;
  final AppState state;
  const _PartCard({required this.part, required this.state});

  @override
  Widget build(BuildContext context) {
    final qty = state.qtyOf(part);
    final shopName = state.shopName(part.shopId);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PartThumb(categoryId: part.categoryId),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(part.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('${part.brand} · Réf. ${part.reference}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.greenSoft,
                    borderRadius: BorderRadius.circular(8)),
                child: const Text('✓ Compatible',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.greenText)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatDt(part.price),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(
                        part.inStock
                            ? 'En stock · $shopName'
                            : 'Dispo demain · $shopName',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              if (qty == 0)
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      shape: const StadiumBorder()),
                  onPressed: () => state.setQty(part, 1),
                  child: const Text('Ajouter'),
                )
              else
                Row(children: [
                  IconButton.outlined(
                    tooltip: 'Retirer',
                    onPressed: () => state.setQty(part, qty - 1),
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('$qty',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  IconButton.filled(
                    tooltip: 'Ajouter',
                    onPressed: () => state.setQty(part, qty + 1),
                    icon: const Icon(Icons.add),
                  ),
                ]),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  final AppState state;
  final bool ordering;
  final VoidCallback onOrder;
  const _CartBar(
      {required this.state, required this.ordering, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFECE8E3))),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<DeliveryTarget>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                  value: DeliveryTarget.home, label: Text('Livrer à domicile')),
              ButtonSegment(
                  value: DeliveryTarget.garage, label: Text('Livrer au garage')),
            ],
            selected: {state.target},
            onSelectionChanged: (s) => state.setTarget(s.first),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  '${state.cartCount} pièce(s) · livraison ${formatDt(AppState.deliveryFee)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const Text('Cash à la livraison',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: ordering ? null : onOrder,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ordering ? 'Envoi…' : 'Commander'),
                Text(formatDt(state.cartTotal)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet();
  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Win nwasslou?', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                  labelText: 'Nom (ou nom du garage)', border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Téléphone', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.replaceAll(RegExp(r'\D'), '').length < 8)
                  ? 'Numéro invalide'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Adresse de livraison', border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: () {
                if (_form.currentState!.validate()) {
                  Navigator.pop(
                      context,
                      Customer(_name.text.trim(), _phone.text.trim(),
                          _address.text.trim()));
                }
              },
              child: const Text('Confirmer la commande'),
            ),
          ],
        ),
      ),
    );
  }
}
