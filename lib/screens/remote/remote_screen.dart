import 'package:flutter/material.dart';
import '../../models/ac_brand.dart';
import '../../models/ac_state.dart';
import '../../services/language_service.dart';
import '../../widgets/app_background.dart';
import 'remote_controller.dart';
import 'widgets/fan_speed_selector.dart';
import 'widgets/mode_selector.dart';
import 'widgets/quick_features_row.dart';
import 'widgets/remote_app_bar.dart';
import 'widgets/section_header.dart';
import 'widgets/swing_selector.dart';
import 'widgets/temperature_dial.dart';
import 'widgets/timer_selector.dart';

class RemoteScreen extends StatefulWidget {
  final String name;
  final AcBrand brand;

  const RemoteScreen({super.key, required this.name, required this.brand});

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  late final RemoteController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RemoteController(name: widget.name, brand: widget.brand)
      ..onToast = _showToast;
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueGrey[900]?.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Color _modeThemeColor(AcMode mode) {
    switch (mode) {
      case AcMode.cool:
        return const Color(0xFF00D2FF);
      case AcMode.heat:
        return const Color(0xFFFF5E3A);
      case AcMode.dry:
        return const Color(0xFF1AD6FD);
      case AcMode.fan:
        return const Color(0xFF55EFC4);
      case AcMode.auto:
        return const Color(0xFFA29BFE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService();
    /* Dial size scales with screen width, clamped to 180-240 */
    final double dialSize = (MediaQuery.of(context).size.width * 0.62).clamp(
      180,
      240,
    );

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final acState = _controller.acState;
        final themeColor = _modeThemeColor(acState.mode);

        return Scaffold(
          body: Stack(
            children: [
              const AppBackground(),

              /* Decorative top light glow */
              Positioned(
                top: -100,
                left: MediaQuery.of(context).size.width * 0.1,
                right: MediaQuery.of(context).size.width * 0.1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (acState.power ? themeColor : Colors.redAccent)
                            .withOpacity(0.15),
                        (acState.power ? themeColor : Colors.redAccent)
                            .withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),

              /* Main content */
              SafeArea(
                child: Column(
                  children: [
                    RemoteAppBar(
                      brandName: widget.brand.displayName,
                      themeColor: themeColor,
                      supportedModels: _controller.supportedModels,
                      selectedModel: _controller.selectedModel,
                      isDefault: _controller.isDefault,
                      onSelectModel: _controller.selectModel,
                      onToggleDefault: _controller.toggleDefaultDevice,
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 20),

                            /* Temperature dial + power button */
                            TemperatureDial(
                              acState: acState,
                              themeColor: themeColor,
                              dialSize: dialSize,
                              isSending: _controller.isSending,
                              lang: lang,
                              onTogglePower: _controller.togglePower,
                              onIncrement: _controller.incrementTemperature,
                              onDecrement: _controller.decrementTemperature,
                            ),

                            const SizedBox(height: 24),

                            /* Mode selector */
                            SectionHeader(title: lang.translate('mode')),
                            const SizedBox(height: 10),
                            ModeSelector(
                              acState: acState,
                              themeColor: themeColor,
                              lang: lang,
                              onSelect: (mode) => _controller.updateState(
                                acState.copyWith(mode: mode),
                              ),
                            ),

                            const SizedBox(height: 24),

                            /* Fan speed selector */
                            SectionHeader(title: lang.translate('fan_speed')),
                            const SizedBox(height: 10),
                            FanSpeedSelector(
                              acState: acState,
                              themeColor: themeColor,
                              lang: lang,
                              onSelect: (speed) => _controller.updateState(
                                acState.copyWith(fanSpeed: speed),
                              ),
                            ),

                            const SizedBox(height: 24),

                            /* Swing selector */
                            SectionHeader(title: lang.translate('swing')),
                            const SizedBox(height: 10),
                            SwingSelector(
                              acState: acState,
                              themeColor: themeColor,
                              lang: lang,
                              onSelect: (swing) => _controller.updateState(
                                acState.copyWith(swing: swing),
                              ),
                            ),

                            const SizedBox(height: 24),

                            /* Off-timer selector */
                            SectionHeader(title: lang.translate('timer_title')),
                            const SizedBox(height: 10),
                            TimerSelector(
                              acState: acState,
                              themeColor: themeColor,
                              lang: lang,
                              onSelect: _controller.setOffTimer,
                            ),

                            const SizedBox(height: 24),

                            /* Quick features: sleep/turbo/light */
                            SectionHeader(
                              title: lang.translate('quick_features'),
                            ),
                            const SizedBox(height: 10),
                            QuickFeaturesRow(
                              acState: acState,
                              themeColor: themeColor,
                              lang: lang,
                              onSleepChanged: (value) => _controller.updateState(
                                acState.copyWith(sleep: value),
                              ),
                              onTurboChanged: (value) => _controller.updateState(
                                acState.copyWith(turbo: value),
                              ),
                              onLightChanged: (value) => _controller.updateState(
                                acState.copyWith(light: value),
                              ),
                            ),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
