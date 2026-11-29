import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'parts_screen.dart';
import 'tracking_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _catIcons = {
    'brakes': Icons.album_outlined,
    'filters': Icons.filter_alt_outlined,
    'battery': Icons.battery_charging_full_outlined,
    'oil': Icons.water_drop_outlined,
    'lights': Icons.lightbulb_outline,
    'tyres': Icons.tire_repair_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(state: state)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            sliver: SliverToBoxAdapter(
                child: Text('Catégories', style: t.titleMedium)),
          ),
          Builder(
            builder: (context) {
              final cats = state.categories;
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1,
                  children: [
                    for (final c in cats)
                      _CategoryTile(
                        category: c,
                        icon: _catIcons[c.id] ?? Icons.build_outlined,
                      ),
                  ],
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: _GuaranteeCard()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            sliver: SliverToBoxAdapter(
                child: Text('Magasins près de toi', style: t.titleMedium)),
          ),
          SliverList.list(children: [
              for (final s in state.shops) _ShopTile(shop: s),
              const SizedBox(height: 24),
          ]),
        ],
      ),
      floatingActionButton: state.activeOrder == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(state.activeOrder!.status.label),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const TrackingScreen())),
            ),
    );
  }
}

class _Header extends StatelessWidget {
  final AppState state;
  const _Header({required this.state});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      color: AppColors.ink,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Livrer à',
              style: TextStyle(color: AppColors.mutedOnDark, fontSize: 12)),
          const Text('[TON ADRESSE]',
              style: TextStyle(
                  color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          Text('Pièce auto, twsilek fi 2 swaye3',
              style: t.headlineMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
                color: AppColors.ink2, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const Icon(Icons.directions_car_outlined, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ma voiture',
                        style: TextStyle(color: AppColors.mutedOnDark, fontSize: 12)),
                    Text(state.vehicle?.label ?? 'Choisir un véhicule',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _pickVehicle(context, state),
                child: const Text('Changer',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.search),
              hintText: 'Pièce, référence ou n° de châssis (VIN)',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  void _pickVehicle(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Choisir ma voiture',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final v in state.vehicles)
              ListTile(
                leading: const Icon(Icons.directions_car_outlined),
                title: Text(v.label),
                trailing: v == state.vehicle
                    ? const Icon(Icons.check, color: AppColors.accent)
                    : null,
                onTap: () {
                  state.selectVehicle(v);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final PartCategory category;
  final IconData icon;
  const _CategoryTile({required this.category, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => PartsScreen(category: category))),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.redSoft,
              child: Icon(icon, color: AppColors.ink),
            ),
            const SizedBox(height: 8),
            Text(category.label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _GuaranteeCard extends StatelessWidget {
  const _GuaranteeCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECE8E3)),
      ),
      child: const Row(children: [
        Icon(Icons.verified_user_outlined, color: AppColors.accent, size: 36),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Compatibilité garantie',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              SizedBox(height: 3),
              Text('Pièce ma tasla7ch l karhabtek? Retour gratuit.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _ShopTile extends StatelessWidget {
  final Shop shop;
  const _ShopTile({required this.shop});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.greenSoft,
          child: Text(shop.name[0],
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        ),
        title: Text(shop.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            '★ ${shop.rating}   ${shop.eta}   Livraison ${formatDt(shop.deliveryFee)}'),
      ),
    );
  }
}
