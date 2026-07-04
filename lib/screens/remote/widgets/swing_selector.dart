import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/ac_state.dart';
import '../../../services/language_service.dart';
import 'glass_container.dart';

class SwingSelector extends StatelessWidget {
  final AcState acState;
  final Color themeColor;
  final LanguageService lang;
  final ValueChanged<SwingMode> onSelect;

  const SwingSelector({
    super.key,
    required this.acState,
    required this.themeColor,
    required this.lang,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: SwingMode.values.map((swing) {
          final isSelected = acState.power && acState.swing == swing;
          String label;
          IconData icon;
          switch (swing) {
            case SwingMode.off:
              label = lang.translate('swing_off');
              icon = Icons.grid_off_rounded;
              break;
            case SwingMode.vertical:
              label = lang.translate('swing_vert');
              icon = Icons.swap_vert_rounded;
              break;
            case SwingMode.horizontal:
              label = lang.translate('swing_horiz');
              icon = Icons.swap_horiz_rounded;
              break;
            case SwingMode.both:
              label = lang.translate('swing_both');
              icon = Icons.sync_rounded;
              break;
          }
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!acState.power) return;
                HapticFeedback.selectionClick();
                onSelect(swing);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? themeColor.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? themeColor.withOpacity(0.8)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<Color?>(
                      tween: ColorTween(
                        end: isSelected
                            ? Colors.white
                            : (acState.power
                                  ? Colors.grey[400]
                                  : Colors.white24),
                      ),
                      duration: const Duration(milliseconds: 200),
                      builder: (context, color, child) =>
                          Icon(icon, size: 18, color: color),
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isSelected
                            ? Colors.white
                            : (acState.power
                                  ? Colors.grey[400]
                                  : Colors.white24),
                      ),
                      child: Text(label),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
