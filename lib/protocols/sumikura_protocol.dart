import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Sumikura AC protocol encoder (using ZH/LT-01 protocol).
/// Standard ZH/LT-01 remote sends a 12-byte message.
class SumikuraProtocol extends AcProtocol {
  @override
  int get carrierFrequency => 38000;

  // Constants based on ZH/LT-01 specification
  static const int _headerMark = 6100;
  static const int _headerSpace = 7400;
  static const int _bitMark = 500;
  static const int _zeroSpace = 600;
  static const int _oneSpace = 1800;

  // Mode constants
  static const int _modeAuto = 0x00;
  static const int _modeCool = 0x20;
  static const int _modeDry = 0x40;
  static const int _modeFan = 0x60;
  static const int _modeHeat = 0x80;

  // Fan speed constants
  static const int _fanAuto = 0x00;
  static const int _fanSilent = 0x01;
  static const int _fan1 = 0x60; // Low
  static const int _fan2 = 0x40; // Med
  static const int _fan3 = 0x20; // High
  static const int _fanTurbo = 0x08;

  // Power constants
  static const int _powerOn = 0x02;
  static const int _powerOff = 0x00;

  // Swing constants
  static const int _vdirSwing = 0x04;
  static const int _vdirFixed = 0x08;
  static const int _hdirSwing = 0x00;
  static const int _hdirFixed = 0x10;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(12, 0);

    // Byte 11: Remote ID (Fixed 0xD5)
    bytes[11] = 0xD5;

    // Byte 9: Operating Mode & Temperature
    int modeVal = _modeAuto;
    int temp = state.temperature;

    switch (state.mode) {
      case AcMode.cool:
        modeVal = _modeCool;
        break;
      case AcMode.dry:
        modeVal = _modeDry;
        temp = 25; // Forced temp for Dry mode
        break;
      case AcMode.heat:
        modeVal = _modeHeat;
        break;
      case AcMode.fan:
        modeVal = _modeFan;
        break;
      case AcMode.auto:
        modeVal = _modeAuto;
        temp = 25; // Forced temp for Auto mode
        break;
    }

    // Clamp temperature between 16 and 32
    if (temp < 16) temp = 16;
    if (temp > 32) temp = 32;

    bytes[9] = modeVal | ((temp - 16) & 0x1F);

    // Byte 7: Power, Swing & Fan Speed
    int powerVal = state.power ? _powerOn : _powerOff;

    int swingVal = _hdirFixed | _vdirFixed; // Default Swing Off
    switch (state.swing) {
      case SwingMode.off:
        swingVal = _hdirFixed | _vdirFixed;
        break;
      case SwingMode.horizontal:
        swingVal = _hdirSwing | _vdirFixed;
        break;
      case SwingMode.vertical:
        swingVal = _hdirFixed | _vdirSwing;
        break;
      case SwingMode.both:
        swingVal = _hdirSwing | _vdirSwing;
        break;
    }

    int fanVal = _fanAuto;
    if (state.sleep) {
      fanVal = _fanSilent;
    } else {
      switch (state.fanSpeed) {
        case FanSpeed.low:
          fanVal = _fan1;
          break;
        case FanSpeed.medium:
          fanVal = _fan2;
          break;
        case FanSpeed.high:
          fanVal = _fan3;
          break;
        case FanSpeed.auto:
          fanVal = _fanAuto;
          break;
      }
    }

    bytes[7] = powerVal | swingVal | fanVal;

    // Byte 5: Last button pressed (usually 0x00 for default)
    bytes[5] = 0x00;

    // Byte 3: Turbo mode
    bytes[3] = state.turbo ? _fanTurbo : 0x00;

    // Byte 1: Timer setting (0x00 for off, or 1-24 hours)
    int timerHrs = state.offTimerHours.round();
    if (timerHrs < 0) timerHrs = 0;
    if (timerHrs > 24) timerHrs = 24;
    bytes[1] = timerHrs;

    // Calculate checksums for Even bytes (0, 2, 4, 6, 8, 10)
    // Even byte = ~Odd byte
    for (int i = 0; i < 12; i += 2) {
      bytes[i] = (~bytes[i + 1]) & 0xFF;
    }

    return encodePulseDistance(
      bytes: bytes,
      hdrMark: _headerMark,
      hdrSpace: _headerSpace,
      bitMark: _bitMark,
      oneSpace: _oneSpace,
      zeroSpace: _zeroSpace,
      footerMark: _bitMark,
    );
  }
}
