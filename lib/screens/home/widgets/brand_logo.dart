import 'package:flutter/material.dart';
import '../../../models/ac_brand.dart';

/* Circular brand logo with a letter-avatar fallback if the asset fails. */
class BrandLogo extends StatelessWidget {
  final AcBrand brand;
  final bool isDefault;

  const BrandLogo({super.key, required this.brand, required this.isDefault});

  @override
  Widget build(BuildContext context) {
    /* Padding tuned to match the sumikura logo, used as the size reference */
    const double paddingValue = 6.0;
    const BoxFit logoFit = BoxFit.contain;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: isDefault
              ? Colors.blue.withOpacity(0.5)
              : Colors.white.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(paddingValue),
            child: Image.asset(
              brand.logoAsset,
              fit: logoFit,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) {
                return _FallbackBrandBadge(
                  label: brand.displayName,
                  isDefault: isDefault,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FallbackBrandBadge extends StatelessWidget {
  final String label;
  final bool isDefault;

  const _FallbackBrandBadge({required this.label, required this.isDefault});

  @override
  Widget build(BuildContext context) {
    final initial = label.isNotEmpty ? label.substring(0, 1).toUpperCase() : 'A';

    final List<Color> gradientColors;
    if (isDefault) {
      gradientColors = [const Color(0xFF2563EB), const Color(0xFF1D4ED8)];
    } else {
      final hash = label.hashCode;
      if (hash % 3 == 0) {
        gradientColors = [const Color(0xFFEC4899), const Color(0xFFBE185D)];
      } else if (hash % 3 == 1) {
        gradientColors = [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)];
      } else {
        gradientColors = [const Color(0xFF06B6D4), const Color(0xFF0891B2)];
      }
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
