import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';
import '../theme.dart';

const _catIcons = {
  'brakes': Icons.album_outlined,
  'filters': Icons.filter_alt_outlined,
  'battery': Icons.battery_charging_full_outlined,
  'oil': Icons.water_drop_outlined,
  'lights': Icons.lightbulb_outline,
  'tyres': Icons.tire_repair_outlined,
  'engine': Icons.settings_outlined,
  'body': Icons.directions_car_outlined,
};

const _catTints = {
  'brakes': C.redSoft,
  'filters': C.amberSoft,
  'battery': C.greenSoft,
  'oil': C.blueSoft,
  'lights': Color(0xFFF3E6F7),
  'tyres': Color(0xFFE9ECEF),
  'engine': Color(0xFFE6F0EE),
  'body': Color(0xFFF7EBDD),
};

IconData categoryIcon(String id) => _catIcons[id] ?? Icons.build_outlined;
Color categoryTint(String id) => _catTints[id] ?? const Color(0xFFE9ECEF);

/// Vignette d'une pièce (icône de sa catégorie, en attendant les photos).
class PartThumb extends StatelessWidget {
  final String categoryId;
  final double size;
  const PartThumb({super.key, required this.categoryId, this.size = 56});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: categoryTint(categoryId),
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Icon(categoryIcon(categoryId), size: size * 0.5, color: C.navy),
      );
}

class StatusChip extends StatelessWidget {
  final OrderStatus status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      OrderStatus.placed => (C.amberSoft, C.amberDark),
      OrderStatus.ready => (C.blueSoft, C.navy),
      OrderStatus.pickedUp => (C.blueSoft, C.navy),
      OrderStatus.delivered => (C.greenSoft, C.green),
      OrderStatus.returned || OrderStatus.cancelled => (C.redSoft, C.red),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status.short,
          style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 56, color: C.line),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center,
                style: const TextStyle(color: C.muted, fontSize: 15)),
          ]),
        ),
      );
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: C.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8ECF1)),
        ),
        child: child,
      );
}

class CallButton extends StatelessWidget {
  final String phone;
  final String tooltip;
  const CallButton({super.key, required this.phone, this.tooltip = 'كلّم'});

  @override
  Widget build(BuildContext context) => IconButton.outlined(
        tooltip: tooltip,
        onPressed: phone.isEmpty
            ? null
            : () => launchUrl(Uri.parse('tel:${phone.replaceAll(' ', '')}')),
        icon: const Icon(Icons.call_outlined),
      );
}

/// Résumé d'une commande (utilisé par le magasin, le livreur et l'admin).
class OrderCard extends StatelessWidget {
  final Order order;
  final String Function(String shopId) shopName;
  final List<Widget> actions;
  final bool showShops;
  final VoidCallback? onTap;
  const OrderCard({
    super.key,
    required this.order,
    required this.shopName,
    this.actions = const [],
    this.showShops = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final o = order;
    return GestureDetector(
      onTap: onTap,
      child: Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('#${o.shortId} · ${o.clientName}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
            StatusChip(o.status),
          ]),
          const SizedBox(height: 6),
          for (final l in o.lines)
            Text('• ${l.name} ×${l.qty}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          if (showShops)
            Text('المحل: ${o.shopIds.map(shopName).join('، ')}',
                style: const TextStyle(fontSize: 13, color: C.muted)),
          Text('العنوان: ${o.address}', style: const TextStyle(fontSize: 13, color: C.muted)),
          if (o.driverName != null)
            Text('الليفرور: ${o.driverName}', style: const TextStyle(fontSize: 13, color: C.muted)),
          const SizedBox(height: 6),
          Text('المجموع: ${money(o.total)}',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(children: actions),
          ],
        ]),
      ),
    );
  }
}

/// Bouton « خروج » (changer de compte).
class LogoutButton extends StatelessWidget {
  final Future<void> Function() onLogout;
  const LogoutButton({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'خروج',
        icon: const Icon(Icons.logout),
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('تحب تخرج؟'),
              content: const Text('تنجم تدخل من بعد بكونت آخر.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لا')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('إيه، اخرج')),
              ],
            ),
          );
          if (ok == true) await onLogout();
        },
      );
}
