import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/ac_brand.dart';
import '../../models/ac_state.dart';
import '../../protocols/ac_protocol.dart';
import '../../services/ir_database_service.dart';
import '../../services/ir_platform_channel.dart';
import '../../services/language_service.dart';

/* Holds all remote-screen state and logic: settings, persistence, the
   off-timer, and IR transmission. UI only reads it and calls its methods. */
class RemoteController extends ChangeNotifier {
  RemoteController({required this.name, required this.brand});

  static const int minTemperature = 16;
  static const int maxTemperature = 30;

  final String name;
  final AcBrand brand;

  AcState acState = AcState();
  AcProtocol? protocol;
  String selectedModel = '';
  List<String> supportedModels = [];
  bool isSending = false;
  bool isDefault = false;

  /* Callback to show a one-off message (e.g. "no IR hardware"). */
  void Function(String message)? onToast;

  Timer? _offTimerCountdown;
  DateTime? _offTimerEndTime;
  bool _disposed = false;

  String get _stateKey => 'ac_state_$name';
  String get _timerEndKey => 'ac_timer_end_$name';
  String get _modelKey => 'ac_model_$name';

  Future<void> init() async {
    await Future.wait([_loadState(), _loadProtocol(), _checkIfDefault()]);
  }

  @override
  void dispose() {
    _disposed = true;
    _offTimerCountdown?.cancel();
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_stateKey);
    AcState loaded = acState;
    if (raw != null) {
      try {
        loaded = AcState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        /* Corrupt/legacy data: keep defaults. */
      }
    }

    final endMillis = prefs.getInt(_timerEndKey);
    if (endMillis != null) {
      final endTime = DateTime.fromMillisecondsSinceEpoch(endMillis);
      if (!DateTime.now().isBefore(endTime)) {
        /* Timer already elapsed while the screen/app was closed. */
        loaded = loaded.copyWith(power: false, offTimerHours: 0);
        await prefs.remove(_timerEndKey);
      } else {
        _offTimerEndTime = endTime;
      }
    }

    if (_disposed) return;
    acState = loaded;
    _notify();
    if (_offTimerEndTime != null) {
      _scheduleOffTimerCountdown(_offTimerEndTime!);
    }
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_stateKey, jsonEncode(acState.toJson()));
  }

  void _scheduleOffTimerCountdown(DateTime endTime) {
    _offTimerCountdown?.cancel();
    final remaining = endTime.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      _handleOffTimerExpired();
      return;
    }
    _offTimerCountdown = Timer(remaining, _handleOffTimerExpired);
  }

  void _handleOffTimerExpired() {
    _offTimerCountdown = null;
    _offTimerEndTime = null;
    SharedPreferences.getInstance().then((prefs) => prefs.remove(_timerEndKey));
    if (_disposed) return;
    updateState(acState.copyWith(power: false, offTimerHours: 0));
  }

  Future<void> _cancelOffTimer() async {
    _offTimerCountdown?.cancel();
    _offTimerCountdown = null;
    _offTimerEndTime = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_timerEndKey);
  }

  Future<void> setOffTimer(double hours) async {
    await _cancelOffTimer();
    if (hours <= 0) {
      updateState(acState.copyWith(offTimerHours: 0));
      return;
    }
    final endTime = DateTime.now().add(Duration(minutes: (hours * 60).round()));
    _offTimerEndTime = endTime;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_timerEndKey, endTime.millisecondsSinceEpoch);
    updateState(acState.copyWith(offTimerHours: hours));
    _scheduleOffTimerCountdown(endTime);
  }

  void togglePower() {
    HapticFeedback.mediumImpact();
    if (acState.power) {
      _cancelOffTimer();
      updateState(acState.copyWith(power: false, offTimerHours: 0));
    } else {
      updateState(acState.copyWith(power: true));
    }
  }

  void incrementTemperature() {
    if (acState.temperature >= maxTemperature) return;
    HapticFeedback.lightImpact();
    updateState(acState.copyWith(temperature: acState.temperature + 1));
  }

  void decrementTemperature() {
    if (acState.temperature <= minTemperature) return;
    HapticFeedback.lightImpact();
    updateState(acState.copyWith(temperature: acState.temperature - 1));
  }

  Future<void> _loadProtocol() async {
    final prefs = await SharedPreferences.getInstance();
    final models = await IrDatabaseService.getModelsForBrand(brand);
    final defaultModel = models.first;
    String selected = prefs.getString(_modelKey) ?? defaultModel;
    if (!models.contains(selected)) {
      selected = defaultModel;
    }
    final resolvedProtocol = await IrDatabaseService.getProtocol(
      brand,
      selected,
    );
    if (_disposed) return;
    supportedModels = models;
    selectedModel = selected;
    protocol = resolvedProtocol;
    _notify();
  }

  Future<void> selectModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modelKey, model);
    await _loadProtocol();
  }

  Future<void> _checkIfDefault() async {
    final prefs = await SharedPreferences.getInstance();
    final defaultBrand = prefs.getString('default_device_brand');
    if (_disposed) return;
    isDefault = defaultBrand == brand.displayName;
    _notify();
  }

  Future<void> toggleDefaultDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = LanguageService();
    if (isDefault) {
      await prefs.remove('default_device_name');
      await prefs.remove('default_device_brand');
      isDefault = false;
      onToast?.call(lang.translate('toast_default_cleared'));
    } else {
      await prefs.setString('default_device_name', brand.displayName);
      await prefs.setString('default_device_brand', brand.displayName);
      isDefault = true;
      onToast?.call(lang.translate('toast_default_set'));
    }
    _notify();
    HapticFeedback.mediumImpact();
  }

  Future<void> _transmitState() async {
    if (protocol == null || isSending) return;
    isSending = true;
    _notify();

    final pattern = protocol!.encode(acState);
    final freq = protocol!.carrierFrequency;

    final hasIr = await IrBlasterService.hasIrEmitter();
    if (!hasIr) {
      onToast?.call(LanguageService().translate('no_ir_hardware'));
      isSending = false;
      _notify();
      return;
    }

    final success = await IrBlasterService.transmit(freq, pattern);
    isSending = false;
    _notify();
    if (success) {
      HapticFeedback.lightImpact();
    }
  }

  void updateState(AcState newState) {
    acState = newState;
    _notify();
    _saveState();
    _transmitState();
  }
}
