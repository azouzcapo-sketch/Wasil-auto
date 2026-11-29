import 'package:flutter/material.dart';
import '../theme.dart';

const _icons = {
  'brakes': Icons.album_outlined,
  'filters': Icons.filter_alt_outlined,
  'battery': Icons.battery_charging_full_outlined,
  'oil': Icons.water_drop_outlined,
  'lights': Icons.lightbulb_outline,
  'tyres': Icons.tire_repair_outlined,
};

const _tints = {
  'brakes': AppColors.redSoft,
  'filters': AppColors.amberSoft,
  'battery': AppColors.greenSoft,
  'oil': Color(0xFFE1E8FC),
  'lights': Color(0xFFF3E3F5),
  'tyres': Color(0xFFECE8E3),
};

IconData categoryIcon(String id) => _icons[id] ?? Icons.build_outlined;
Color categoryTint(String id) => _tints[id] ?? const Color(0xFFECE8E3);

/// Vignette carrée d'une pièce (icône de sa catégorie).
/// Plus tard : remplacer par la vraie photo de la pièce.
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
          borderRadius: BorderRadius.circular(size * 0.25),
        ),
        child: Icon(categoryIcon(categoryId),
            size: size * 0.5, color: AppColors.ink),
      );
}
