import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/ac_state.dart';
import '../../../services/language_service.dart';
import 'glass_container.dart';

const List<double> kOffTimerOptions = [0.0, 0.5, 1.0, 2.0, 4.0, 8.0];

class TimerSelector extends StatelessWidget {
  final AcState acState;
  final Color themeColor;
  final LanguageService lang;
  final ValueChanged<double> onSelect;

  const TimerSelector({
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
        children: kOffTimerOptions.map((hours) {
          final isSelected = acState.power && acState.offTimerHours == hours;
          final String label = hours == 0
              ? lang.translate('swing_off')
              : (hours == 0.5 ? '30m' : '${hours.toInt()}h');
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!acState.power) return;
                HapticFeedback.selectionClick();
                onSelect(hours);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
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
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? Colors.white
                        : (acState.power ? Colors.grey[400] : Colors.white24),
                  ),
                  child: Text(label),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
