import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Haier YR-W02 AC protocol implementation.
/// Protocol: 14 bytes (112 bits), Pulse Distance Encoding, 38kHz carrier.
/// Used by: Haier, Aqua (sub-brand of Haier) with YR-W02 remotes.
class HaierAcYrw02Protocol extends AcProtocol {
  // Timing constants (microseconds)
  static const int _headerMark = 3000;
  static const int _headerSpace = 3000; // Actually lead-in gap
  static const int _headerMark2 = 3000;
  static const int _headerGap = 4300;
  static const int _bitMark = 520;
  static const int _oneSpace = 1650;
  static const int _zeroSpace = 650;

  @override
  int get carrierFrequency => 38000;

  // Constants
  static const int _modelA = 0xA6;
  static const int _minTemp = 16;
  static const int _maxTemp = 30;
  static const int _defTemp = 25;

  static const int _modeAuto = 0x0;
  static const int _modeCool = 0x1;
  static const int _modeDry = 0x2;
  static const int _modeHeat = 0x4;
  static const int _modeFan = 0x6;

  static const int _fanHigh = 0x1;
  static const int _fanMed = 0x2;
  static const int _fanLow = 0x3;
  static const int _fanAuto = 0x5;

  static const int _buttonPower = 0x05;
  static const int _buttonTempUp = 0x00;
  static const int _buttonTempDown = 0x01;
  static const int _buttonMode = 0x06;
  static const int _buttonFan = 0x04;
  static const int _buttonSwing = 0x03; // SwingH
  static const int _buttonTurbo = 0x08;
  static const int _buttonSleep = 0x0B;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List.filled(14, 0);

    // Default initialization (stateReset from IRremoteESP8266)
    bytes[0] = _modelA; // Model
    bytes[1] = 0; // SwingV(4) | Temp(4)
    bytes[2] = 0; // Padding(5) | SwingH(3)
    bytes[3] = 0; // Padding(1)|Health(1)|Padding(3)|TimerMode(3)
    bytes[4] = 0; // Padding(6)|Power(1)|Padding(1)
    bytes[5] = 0; // OffTimerHrs(5)|Fan(3)
    bytes[6] = 0; // OffTimerMins(6)|Turbo(1)|Quiet(1)
    bytes[7] = 0; // OnTimerHrs(5)|Mode(3)
    bytes[8] = 0; // OnTimerMins(6)|Pad(1)|Sleep(1)
    bytes[9] = 0;
    bytes[10] = 0; // F/C
    bytes[11] = 0;
    bytes[12] = 0; // Button(5)|Lock(1)|Pad(2)
    bytes[13] = 0; // Sum

    // 1. Temp (0-14 mapped to 16-30C)
    int temp = state.temperature.clamp(_minTemp, _maxTemp) - _minTemp;
    bytes[1] |= (temp & 0x0F) << 4;

    // 2. Power
    if (state.power) {
      bytes[4] |=
          (1 <<
          1); // Power is bit 1 of byte 4 (bit 0 is LSB or MSB? Wait, struct is bits: padding:6, power:1, pad:1)
      // C++ struct bitfields are packed from LSB to MSB usually.
      // let's pack manually.
    }

    return _packState(state, temp);
  }

  List<int> _packState(AcState state, int tempOffset) {
    List<int> bytes = List.filled(14, 0);

    // In C++, bitfields on little-endian (ESP8266/ESP32) pack from LSB to MSB.
    // Example: uint8_t SwingV:4, Temp:4
    // byte 1 = (Temp << 4) | (SwingV)

    // Byte 0: Model
    bytes[0] = _modelA;

    // Byte 1: SwingV(4) LSB, Temp(4) MSB
    int swingV = 0x0C; // Auto/Airflow (or 0x0 for off)
    if (state.swing == SwingMode.off || state.swing == SwingMode.horizontal) {
      swingV = 0x0;
    }
    bytes[1] = (swingV & 0x0F) | ((tempOffset & 0x0F) << 4);

    // Byte 2: Pad(5) LSB, SwingH(3) MSB
    int swingH = 0x00; // Middle
    if (state.swing == SwingMode.both || state.swing == SwingMode.horizontal) {
      swingH = 0x07; // Auto
    }
    bytes[2] = ((swingH & 0x07) << 5);

    // Byte 3: Pad(1), Health(1), Pad(3), TimerMode(3) MSB
    int health = 0;
    int timerMode = state.offTimerHours > 0
        ? 1
        : 0; // 1 = OffTimer, 0 = NoTimers
    bytes[3] = (health << 1) | ((timerMode & 0x07) << 5);

    // Byte 4: Pad(6), Power(1), Pad(1)
    int power = state.power ? 1 : 0;
    bytes[4] = (power << 6);

    // Byte 5: OffTimerHrs(5), Fan(3) MSB
    int fan = _fanAuto;
    switch (state.fanSpeed) {
      case FanSpeed.low:
        fan = _fanLow;
        break;
      case FanSpeed.medium:
        fan = _fanMed;
        break;
      case FanSpeed.high:
        fan = _fanHigh;
        break;
      case FanSpeed.auto:
        fan = _fanAuto;
        break;
    }
    int offHrs = state.offTimerHours.floor();
    bytes[5] = (offHrs & 0x1F) | ((fan & 0x07) << 5);

    // Byte 6: OffMins(6), Turbo(1), Quiet(1) MSB
    int turbo = state.turbo ? 1 : 0;
    int quiet = 0;
    int offMins = ((state.offTimerHours - offHrs) * 60).round();
    bytes[6] = (offMins & 0x3F) | (turbo << 6) | (quiet << 7);

    // Byte 7: OnHrs(5), Mode(3) MSB
    int mode = _modeAuto;
    switch (state.mode) {
      case AcMode.cool:
        mode = _modeCool;
        break;
      case AcMode.dry:
        mode = _modeDry;
        break;
      case AcMode.heat:
        mode = _modeHeat;
        break;
      case AcMode.fan:
        mode = _modeFan;
        break;
      case AcMode.auto:
        mode = _modeAuto;
        break;
    }
    bytes[7] = ((mode & 0x07) << 5);

    // Byte 8: OnMins(6), Pad(1), Sleep(1) MSB
    int sleep = state.sleep ? 1 : 0;
    bytes[8] = (sleep << 7);

    // Byte 9: Pad(8)
    bytes[9] = 0;

    // Byte 10: ExtraDegF(1), Pad(4), UseF(1), Pad(2)
    bytes[10] = 0;

    // Byte 11: Pad(8)
    bytes[11] = 0;

    // Byte 12: Button(5), Lock(1), Pad(2)
    int button = state.power
        ? _buttonPower
        : _buttonPower; // Simply emit power button code
    bytes[12] = (button & 0x1F);

    // Byte 13: Checksum
    int checksum = 0;
    for (int i = 0; i < 13; i++) {
      checksum += bytes[i];
    }
    bytes[13] = checksum & 0xFF;

    return _encodeToRawPattern(bytes);
  }

  List<int> _encodeToRawPattern(List<int> bytes) {
    List<int> pattern = [];

    // Lead-in + Header gap (IRremoteESP8266 Haier send logic)
    pattern.add(_headerMark);
    pattern.add(_headerSpace);

    pattern.addAll(
      encodePulseDistance(
        bytes: bytes,
        hdrMark: _headerMark2,
        hdrSpace: _headerGap,
        bitMark: _bitMark,
        oneSpace: _oneSpace,
        zeroSpace: _zeroSpace,
        footerMark: _bitMark,
        msbFirst: true,
      ),
    );

    return pattern;
  }
}
