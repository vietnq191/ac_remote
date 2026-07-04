import 'package:flutter/services.dart';

class IrBlasterService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.ac_remote/ir_blaster',
  );
  static bool? _cachedHasIrEmitter;

  /// Checks if the device has an IR emitter.
  static Future<bool> hasIrEmitter() async {
    if (_cachedHasIrEmitter != null) return _cachedHasIrEmitter!;
    try {
      final bool hasEmitter = await _channel.invokeMethod('hasIrEmitter');
      _cachedHasIrEmitter = hasEmitter;
      return hasEmitter;
    } on PlatformException catch (e) {
      print("Failed to check IR emitter: '${e.message}'.");
      return false;
    }
  }

  /// Gets the supported carrier frequencies.
  /// Returns a list of maps, each containing 'min' and 'max' frequency.
  static Future<List<Map<String, int>>> getCarrierFrequencies() async {
    try {
      final List<dynamic> freqs = await _channel.invokeMethod(
        'getCarrierFrequencies',
      );
      return freqs.map((e) => Map<String, int>.from(e)).toList();
    } on PlatformException catch (e) {
      print("Failed to get frequencies: '${e.message}'.");
      return [];
    }
  }

  /// Transmits an IR pattern at the given frequency.
  /// Frequency is in Hz, and pattern is a list of durations in microseconds.
  static Future<bool> transmit(int frequency, List<int> pattern) async {
    try {
      final bool success = await _channel.invokeMethod('transmit', {
        'frequency': frequency,
        'pattern': pattern,
      });
      return success;
    } on PlatformException catch (e) {
      print("Failed to transmit IR: '${e.message}'.");
      return false;
    }
  }
}
