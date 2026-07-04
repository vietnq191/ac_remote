import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/ac_state.dart';
import '../../../services/language_service.dart';
import 'glass_container.dart';

class FanSpeedSelector extends StatelessWidget {
  final AcState acState;
  final Color themeColor;
  final LanguageService lang;
  final ValueChanged<FanSpeed> onSelect;

  const FanSpeedSelector({
    super.key,
    required this.acState,
    required this.themeColor,
    required this.lang,
    required this.onSelect,
  });

  String _name(FanSpeed speed) {
    switch (speed) {
      case FanSpeed.auto:
        return lang.translate('fan_auto');
      case FanSpeed.low:
        return lang.translate('fan_low');
      case FanSpeed.medium:
        return lang.translate('fan_med');
      case FanSpeed.high:
        return lang.translate('fan_high');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: FanSpeed.values.map((speed) {
          final isSelected = acState.power && acState.fanSpeed == speed;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!acState.power) return;
                HapticFeedback.selectionClick();
                onSelect(speed);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 12),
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
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? Colors.white
                        : (acState.power ? Colors.grey[400] : Colors.white24),
                  ),
                  child: Text(_name(speed)),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
