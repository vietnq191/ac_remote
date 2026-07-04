import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/ac_state.dart';
import '../../../services/language_service.dart';
import 'glass_container.dart';

/* Sleep / Turbo / Light quick-toggle row. */
class QuickFeaturesRow extends StatelessWidget {
  final AcState acState;
  final Color themeColor;
  final LanguageService lang;
  final ValueChanged<bool> onSleepChanged;
  final ValueChanged<bool> onTurboChanged;
  final ValueChanged<bool> onLightChanged;

  const QuickFeaturesRow({
    super.key,
    required this.acState,
    required this.themeColor,
    required this.lang,
    required this.onSleepChanged,
    required this.onTurboChanged,
    required this.onLightChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: _QuickToggle(
            icon: Icons.nights_stay_rounded,
            label: lang.translate('sleep'),
            isOn: acState.sleep,
            power: acState.power,
            themeColor: themeColor,
            onTap: () => onSleepChanged(!acState.sleep),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickToggle(
            icon: Icons.bolt_rounded,
            label: lang.translate('turbo'),
            isOn: acState.turbo,
            power: acState.power,
            themeColor: themeColor,
            onTap: () => onTurboChanged(!acState.turbo),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickToggle(
            icon: Icons.lightbulb_rounded,
            label: lang.translate('light'),
            isOn: acState.light,
            power: acState.power,
            themeColor: themeColor,
            onTap: () => onLightChanged(!acState.light),
          ),
        ),
      ],
    );
  }
}

class _QuickToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isOn;
  final bool power;
  final Color themeColor;
  final VoidCallback onTap;

  const _QuickToggle({
    required this.icon,
    required this.label,
    required this.isOn,
    required this.power,
    required this.themeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = power && isOn;
    return GestureDetector(
      onTap: () {
        if (!power) return;
        HapticFeedback.selectionClick();
        onTap();
      },
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 12),
        borderColor: active
            ? themeColor.withOpacity(0.8)
            : Colors.white.withOpacity(0.05),
        color: active
            ? themeColor.withOpacity(0.12)
            : Colors.white.withOpacity(0.02),
        child: Column(
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                end: active ? themeColor : (power ? Colors.grey[400] : Colors.white24),
              ),
              duration: const Duration(milliseconds: 200),
              builder: (context, color, child) =>
                  Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? Colors.white : (power ? Colors.grey[400] : Colors.white24),
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
