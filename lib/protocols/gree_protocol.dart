import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Gree AC protocol implementation (YB1F2 model compatibility).
/// Protocol: 8 bytes (64 bits) split into two 4-byte frames separated by 20ms.
/// Timing: Header 9000µs/4500µs, Bit Mark 620µs, One Space 1600µs, Zero Space 620µs.
class GreeProtocol extends AcProtocol {
  static const int _hdrMark = 9000;
  static const int _hdrSpace = 4500;
  static const int _bitMark = 620;
  static const int _oneSpace = 1600;
  static const int _zeroSpace = 620;
  static const int _gap =
      20000; // 20ms gap between Frame 1 (first 4 bytes) and Frame 2 (last 4 bytes)

  static const int _minTemp = 16;
  static const int _maxTemp = 30;

  // Modes
  static const int _modeAuto = 0;
  static const int _modeCool = 1;
  static const int _modeDry = 2;
  static const int _modeFan = 3;
  static const int _modeHeat = 4;

  // Fan speeds
  static const int _fanAuto = 0;
  static const int _fanLow = 1;
  static const int _fanMed = 2;
  static const int _fanHigh = 3;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(8, 0);

    // Byte 0: Mode, Power, Fan speed
    int modeVal = _modeCool;
    switch (state.mode) {
      case AcMode.cool:
        modeVal = _modeCool;
        break;
      case AcMode.dry:
        modeVal = _modeDry;
        break;
      case AcMode.fan:
        modeVal = _modeFan;
        break;
      case AcMode.heat:
        modeVal = _modeHeat;
        break;
      case AcMode.auto:
        modeVal = _modeAuto;
        break;
    }
    int powerVal = state.power ? 0x08 : 0x00;
    int fanVal = _fanAuto;
    switch (state.fanSpeed) {
      case FanSpeed.low:
        fanVal = _fanLow;
        break;
      case FanSpeed.medium:
        fanVal = _fanMed;
        break;
      case FanSpeed.high:
        fanVal = _fanHigh;
        break;
      case FanSpeed.auto:
        fanVal = _fanAuto;
        break;
    }
    bytes[0] = (modeVal & 0x07) | powerVal | ((fanVal & 0x03) << 4);

    // Byte 1: Temperature (temp - 16)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[1] = (temp - 16) & 0x0F;

    // Byte 2: Turbo, Swing V
    int turboVal = state.turbo ? 0x10 : 0x00;
    int swingVVal =
        (state.swing == SwingMode.vertical || state.swing == SwingMode.both)
        ? 0x40
        : 0x00;
    bytes[2] = turboVal | swingVVal;

    // Byte 3: Preamble
    bytes[3] = 0x50;

    // Byte 4: Timer & Swing H
    int swingHVal =
        (state.swing == SwingMode.horizontal || state.swing == SwingMode.both)
        ? 0x01
        : 0x00;
    bytes[4] = swingHVal;

    // Byte 5-6: Defaults
    bytes[5] = 0x00;
    bytes[6] = 0x20;

    // Byte 7: Checksum (Gree checksum)
    // Formula: Checksum = (sum of lower nibbles of bytes 0..6 + 0x0A) & 0x0F
    // The upper nibble is typically 0x30 or 0x00 (here 0x00 is standard for YB1F2).
    int checksum = 0;
    for (int i = 0; i < 7; i++) {
      checksum += bytes[i] & 0x0F;
    }
    checksum = (checksum + 0x0A) & 0x0F;
    bytes[7] = checksum; // Upper nibble 0x00

    return _encodeToRawPattern(bytes);
  }

  List<int> _encodeToRawPattern(List<int> bytes) {
    List<int> pattern = [];

    // Frame 1: first 4 bytes
    _encodeFrame(pattern, bytes, 0, 4);

    // Gap with bit mark (8 pulses of 620us spacing, total ~20ms)
    pattern.add(_gap);

    // Frame 2: last 4 bytes
    _encodeFrame(pattern, bytes, 4, 4);

    return pattern;
  }

  void _encodeFrame(
    List<int> pattern,
    List<int> bytes,
    int offset,
    int length,
  ) {
    pattern.addAll(
      encodePulseDistance(
        bytes: bytes.sublist(offset, offset + length),
        hdrMark: _hdrMark,
        hdrSpace: _hdrSpace,
        bitMark: _bitMark,
        oneSpace: _oneSpace,
        zeroSpace: _zeroSpace,
        footerMark: _bitMark,
      ),
    );
  }
}
