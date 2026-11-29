import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config.dart';
import '../../data/models.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'parts_screen.dart';

class CatalogTab extends StatelessWidget {
  const CatalogTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final session = context.read<Session>();
    final name = session.profile?.name ?? '';
    final t = Theme.of(context).textTheme;

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Container(
          color: C.navy,
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 12, 20, 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('عسلامة $name',
                    style: const TextStyle(color: C.onNavyMuted, fontSize: 14)),
              ),
              Text(AppConfig.appName,
                  style: const TextStyle(color: C.amber, fontWeight: FontWeight.w800)),
              LogoutButton(onLogout: session.logout),
            ]),
            Text('شنوة القطعة اللي تلوّج عليها؟',
                style: t.headlineSmall?.copyWith(color: Colors.white, height: 1.3)),
            const SizedBox(height: 14),
            _VehicleCard(store: store),
            const SizedBox(height: 12),
            TextField(
              textInputAction: TextInputAction.search,
              onSubmitted: (q) {
                if (q.trim().isEmpty) return;
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PartsScreen(query: q.trim())));
              },
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'إسم القطعة، الماركة ولا الريفيرونس',
              ),
            ),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        sliver: SliverToBoxAdapter(child: Text('الأصناف', style: t.titleMedium)),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid.count(
          crossAxisCount: 4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.8,
          children: [
            for (final c in store.categories)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PartsScreen(category: c))),
                child: Column(children: [
                  PartThumb(categoryId: c.id, size: 60),
                  const SizedBox(height: 6),
                  Text(c.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                ]),
              ),
          ],
        ),
      ),
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Panel(
            child: Row(children: [
              Icon(Icons.verified_outlined, color: C.green, size: 34),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'نوريولك كان القطع اللي تمشي مع كرهبتك. القطعة ما صلحتش؟ ترجّعها.',
                  style: TextStyle(fontSize: 13.5),
                ),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }
}

class _VehicleCard extends StatelessWidget {
  final Store store;
  const _VehicleCard({required this.store});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.navy2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _pick(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            const Icon(Icons.directions_car, color: C.amber, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('كرهبتي', style: TextStyle(color: C.onNavyMuted, fontSize: 12)),
                Text(store.vehicle?.full ?? 'اختار كرهبتك',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ]),
            ),
            const Text('بدّل', style: TextStyle(color: C.amber, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  void _pick(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('اختار كرهبتك',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          for (final Vehicle v in store.vehicles)
            ListTile(
              leading: const Icon(Icons.directions_car_outlined),
              title: Text(v.full),
              trailing: v.id == store.vehicle?.id ? const Icon(Icons.check, color: C.green) : null,
              onTap: () {
                store.selectVehicle(v);
                Navigator.pop(ctx);
              },
            ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('كرهبتك موش موجودة؟ الـAdmin ينجم يزيدها.',
                style: TextStyle(color: C.muted, fontSize: 12)),
          ),
        ]),
      ),
    );
  }
}
