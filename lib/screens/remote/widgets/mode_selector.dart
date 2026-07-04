import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/ac_state.dart';
import '../../../services/language_service.dart';
import 'glass_container.dart';

class ModeSelector extends StatelessWidget {
  final AcState acState;
  final Color themeColor;
  final LanguageService lang;
  final ValueChanged<AcMode> onSelect;

  const ModeSelector({
    super.key,
    required this.acState,
    required this.themeColor,
    required this.lang,
    required this.onSelect,
  });

  String _icon(AcMode mode) {
    switch (mode) {
      case AcMode.cool:
        return '❄️';
      case AcMode.heat:
        return '🔥';
      case AcMode.fan:
        return '💨';
      case AcMode.dry:
        return '💧';
      case AcMode.auto:
        return 'A'; /* plain letter, no emoji for Auto */
    }
  }

  String _name(AcMode mode) {
    switch (mode) {
      case AcMode.cool:
        return lang.translate('mode_cool');
      case AcMode.heat:
        return lang.translate('mode_heat');
      case AcMode.fan:
        return lang.translate('mode_fan');
      case AcMode.dry:
        return lang.translate('mode_dry');
      case AcMode.auto:
        return lang.translate('mode_auto');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: AcMode.values.map((mode) {
          final isSelected = acState.power && acState.mode == mode;
          return GestureDetector(
            onTap: () {
              if (!acState.power) return;
              HapticFeedback.selectionClick();
              onSelect(mode);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? themeColor.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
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
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 22,
                      color: isSelected
                          ? Colors.white
                          : (acState.power ? Colors.grey[400] : Colors.white24),
                    ),
                    child: Text(_icon(mode)),
                  ),
                  const SizedBox(height: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : (acState.power ? Colors.grey[400] : Colors.white24),
                    ),
                    child: Text(_name(mode)),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
