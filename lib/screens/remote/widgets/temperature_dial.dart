import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../models/ac_state.dart';
import '../../../services/language_service.dart';

/* Big dial: shows temperature, doubles as the power button, hosts +/-. */
class TemperatureDial extends StatelessWidget {
  final AcState acState;
  final Color themeColor;
  final double dialSize;
  final bool isSending;
  final LanguageService lang;
  final VoidCallback onTogglePower;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const TemperatureDial({
    super.key,
    required this.acState,
    required this.themeColor,
    required this.dialSize,
    required this.isSending,
    required this.lang,
    required this.onTogglePower,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final double normalizedTemp = (acState.temperature - 16) / 14.0;

    return Container(
      width: dialSize,
      height: dialSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1E293B).withOpacity(0.3),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          /* Progress ring showing temperature range */
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 200),
            tween: Tween<double>(
              begin: 0.0,
              end: acState.power ? normalizedTemp : 0.0,
            ),
            builder: (context, value, child) {
              return SizedBox(
                width: dialSize * 0.9,
                height: dialSize * 0.9,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 6,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  color: acState.power
                      ? themeColor
                      : Colors.redAccent.withOpacity(0.3),
                ),
              );
            },
          ),

          /* Core dial glass — tap toggles power */
          GestureDetector(
            onTap: onTogglePower,
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: dialSize * 0.8,
                  height: dialSize * 0.8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.03),
                    border: Border.all(
                      color: acState.power
                          ? Colors.white.withOpacity(0.08)
                          : Colors.redAccent.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: acState.power
                              ? Column(
                                  key: const ValueKey('dial_on'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      lang.translate('temp').toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AnimatedDefaultTextStyle(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 60,
                                            fontWeight: FontWeight.w200,
                                            color: Colors.white,
                                            height: 1.0,
                                          ),
                                          child: Text(
                                            '${acState.temperature}',
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 6.0,
                                          ),
                                          child: Text(
                                            '°C',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w400,
                                              color: themeColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Icon(
                                      Icons.power_settings_new_rounded,
                                      size: 18,
                                      color: themeColor,
                                    ),
                                  ],
                                )
                              : Column(
                                  key: const ValueKey('dial_off'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.power_settings_new_rounded,
                                      size: 54,
                                      color: Colors.redAccent,
                                      shadows: [
                                        BoxShadow(
                                          color: Colors.redAccent.withOpacity(
                                            0.5,
                                          ),
                                          blurRadius: 15,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      /* Indicator shown while transmitting */
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: isSending ? 1.0 : 0.0,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: acState.power
                                      ? themeColor
                                      : Colors.redAccent,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                lang.translate('sending_ir'),
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  color: acState.power
                                      ? themeColor
                                      : Colors.redAccent,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          /* +/- controls, overlaid on the dial */
          if (acState.power) ...[
            Positioned(
              left: 0,
              child: _TempChangeButton(
                icon: Icons.remove_rounded,
                onPressed: onDecrement,
              ),
            ),
            Positioned(
              right: 0,
              child: _TempChangeButton(
                icon: Icons.add_rounded,
                onPressed: onIncrement,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TempChangeButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _TempChangeButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF334155).withOpacity(0.5),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
