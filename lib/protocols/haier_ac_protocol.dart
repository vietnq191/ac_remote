import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Haier AC protocol implementation based on IRremoteESP8266.
/// Protocol: 9 bytes (72 bits), Pulse Distance Encoding, 38kHz carrier.
/// Used by: Haier, Aqua (sub-brand of Haier)
///
/// Byte structure (from ir_Haier.h):
///   Byte 0: Prefix (0xA5)
///   Byte 1: Command (low 4 bits) | Temp (high 4 bits, offset from 16°C)
///   Byte 2: CurrHours(5) | unknown=1(1) | SwingV(2)
///   Byte 3: CurrMins(6) | OffTimer(1) | OnTimer(1)
///   Byte 4: OffHours(5) | Health(1) | padding
///   Byte 5: OffMins(6) | Fan(2)
///   Byte 6: OnHours(5) | Mode(3)
///   Byte 7: OnMins(6) | Sleep(1) | padding
///   Byte 8: Checksum (sum of bytes 0-7, mod 256)
///
/// Timing constants from ir_Haier.cpp:
///   Header Mark:  3000 µs
///   Header Space: 3000 µs (lead-in)
///   Then Header Mark: 3000 µs, Header Gap: 4300 µs
///   Bit Mark:     520 µs
///   One Space:    1650 µs
///   Zero Space:   650 µs
class HaierAcProtocol extends AcProtocol {
  // Timing constants (microseconds)
  static const int _headerMark = 3000;
  static const int _headerSpace = 3000;
  static const int _headerMark2 = 3000;
  static const int _headerGap = 4300;
  static const int _bitMark = 520;
  static const int _oneSpace = 1650;
  static const int _zeroSpace = 650;

  // Protocol constants
  static const int _prefix = 0xA5;
  static const int _minTemp = 16;
  static const int _maxTemp = 30;

  // Command constants
  static const int _cmdOff = 0x00;
  static const int _cmdOn = 0x01;
  static const int _cmdMode = 0x02;
  static const int _cmdFan = 0x03;
  static const int _cmdTempUp = 0x06;
  static const int _cmdTempDown = 0x07;
  static const int _cmdSleep = 0x08;
  static const int _cmdHealth = 0x0C;
  static const int _cmdSwing = 0x0D;

  // Mode constants
  static const int _modeAuto = 0;
  static const int _modeCool = 1;
  static const int _modeDry = 2;
  static const int _modeHeat = 3;
  static const int _modeFan = 4;

  // Fan constants (NOTE: in the protocol, values are inverted)
  // FanAuto=0, FanHigh=1, FanMed=2, FanLow=3
  static const int _fanAuto = 0;
  static const int _fanHigh = 1;
  static const int _fanMed = 2;
  static const int _fanLow = 3;

  @override
  int get carrierFrequency => 38000;

  int _mapMode(AcMode mode) {
    switch (mode) {
      case AcMode.auto:
        return _modeAuto;
      case AcMode.cool:
        return _modeCool;
      case AcMode.dry:
        return _modeDry;
      case AcMode.heat:
        return _modeHeat;
      case AcMode.fan:
        return _modeFan;
    }
  }

  int _mapFan(FanSpeed fan) {
    switch (fan) {
      case FanSpeed.auto:
        return _fanAuto;
      case FanSpeed.low:
        return _fanLow;
      case FanSpeed.medium:
        return _fanMed;
      case FanSpeed.high:
        return _fanHigh;
    }
  }

  @override
  List<int> encode(AcState state) {
    // Clamp temperature
    int temp = state.temperature.clamp(_minTemp, _maxTemp);

    // Determine command byte
    int command = state.power ? _cmdOn : _cmdOff;

    // Build the 9-byte state array
    List<int> bytes = List.filled(9, 0);

    // Byte 0: Prefix
    bytes[0] = _prefix;

    // Byte 1: Command (low 4 bits) | Temp offset (high 4 bits)
    int tempOffset = temp - _minTemp;
    bytes[1] = (command & 0x0F) | ((tempOffset & 0x0F) << 4);

    // Byte 2: CurrHours(5) | unknown=1(1) | SwingV(2)
    // Set unknown bit to 1, SwingV based on state
    int swingV = 0; // off
    if (state.swing == SwingMode.vertical || state.swing == SwingMode.both) {
      swingV = 3; // auto change
    }
    bytes[2] = (0 & 0x1F) | (1 << 5) | ((swingV & 0x03) << 6);

    // Byte 3: CurrMins(6) | OffTimer(1) | OnTimer(1)
    bytes[3] = 0;

    // Byte 4: OffHours(5) | Health(1) | padding
    int offHours = 12; // default
    bytes[4] = (offHours & 0x1F);

    // Byte 5: OffMins(6) | Fan(2)
    int fanVal = _mapFan(state.fanSpeed);
    bytes[5] = (0 & 0x3F) | ((fanVal & 0x03) << 6);

    // Byte 6: OnHours(5) | Mode(3)
    int modeVal = _mapMode(state.mode);
    bytes[6] = (0 & 0x1F) | ((modeVal & 0x07) << 5);

    // Byte 7: OnMins(6) | Sleep(1) | padding
    bytes[7] = 0;
    if (state.sleep) {
      bytes[7] |= (1 << 6);
    }

    // Byte 8: Checksum (sum of bytes 0-7 mod 256)
    int checksum = 0;
    for (int i = 0; i < 8; i++) {
      checksum += bytes[i];
    }
    bytes[8] = checksum & 0xFF;

    // Now encode bytes into raw IR pulse pattern
    return _encodeToRawPattern(bytes);
  }

  /// Converts the byte array into a raw IR timing pattern.
  /// Format follows the Haier AC send protocol from IRremoteESP8266:
  /// 1. Lead-in:  Mark(3000) + Space(3000)
  /// 2. Header:   Mark(3000) + Space(4300)
  /// 3. Data:     For each bit (MSB first per byte):
  ///                Mark(520) + Space(1650 for 1, 650 for 0)
  /// 4. Footer:   Mark(520)
  List<int> _encodeToRawPattern(List<int> bytes) {
    List<int> pattern = [];

    // Lead-in pulse
    pattern.add(_headerMark);
    pattern.add(_headerSpace);

    // Encode data with second header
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
