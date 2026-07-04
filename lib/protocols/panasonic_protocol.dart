import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Panasonic AC protocol implementation.
/// Protocol: 27 bytes (216 bits) divided into 2 frames (8 bytes + 19 bytes),
/// separated by a 10ms gap. Pulse Distance Encoding, 38kHz carrier, LSB-first.
class PanasonicProtocol extends AcProtocol {
  static const int _hdrMark = 3400;
  static const int _hdrSpace = 3400;
  static const int _bitMark = 850;
  static const int _oneSpace = 2550;
  static const int _zeroSpace = 850;
  static const int _gap = 10000; // 10ms gap between frames

  static const int _minTemp = 16;
  static const int _maxTemp = 30;

  // Modes
  static const int _modeAuto = 0x00;
  static const int _modeCool = 0x30;
  static const int _modeDry = 0x20;
  static const int _modeHeat = 0x40;
  static const int _modeFan = 0x60;

  // Fan speeds
  static const int _fanAuto = 0xA0;
  static const int _fanLow = 0x30;
  static const int _fanMed = 0x50;
  static const int _fanHigh = 0x70;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(27, 0);

    // ── Frame 1: 8 bytes ──
    bytes[0] = 0x02;
    bytes[1] = 0x20;
    bytes[2] = 0xE0;
    bytes[3] = 0x04;
    bytes[4] = 0x00;
    bytes[5] = 0x00;
    bytes[6] = 0x00;
    bytes[7] = _checksum(bytes, 0, 7); // Checksum for Frame 1

    // ── Frame 2: 19 bytes (indices 8 to 26) ──
    bytes[8] = 0x02;
    bytes[9] = 0x20;
    bytes[10] = 0xE0;
    bytes[11] = 0x04;
    bytes[12] = 0x00;

    // Byte 13: Power & Mode
    // Bit 0: Power (1 = On, 0 = Off)
    // Bits 4-7: Mode
    int modeVal = _modeCool;
    switch (state.mode) {
      case AcMode.cool:
        modeVal = _modeCool;
        break;
      case AcMode.dry:
        modeVal = _modeDry;
        break;
      case AcMode.heat:
        modeVal = _modeHeat;
        break;
      case AcMode.fan:
        modeVal = _modeFan;
        break;
      case AcMode.auto:
        modeVal = _modeAuto;
        break;
    }
    bytes[13] = (state.power ? 0x01 : 0x00) | modeVal;

    // Byte 14: Temperature (temp * 2)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[14] = temp * 2;

    // Byte 15: Fan speed & Swing V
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
    int swingV = 0x0F; // Auto
    if (state.swing == SwingMode.off || state.swing == SwingMode.horizontal) {
      swingV = 0x01; // Fixed position
    }
    bytes[15] = fanVal | (swingV & 0x0F);

    // Defaults for timer / comfort functions
    bytes[16] = 0x00;
    bytes[17] = 0x00;
    bytes[18] = 0x06;
    bytes[19] = 0x60;
    bytes[20] = 0x00;
    bytes[21] = 0x80; // Standard comfort byte
    bytes[22] = state.turbo ? 0x01 : 0x00; // Powerful
    bytes[23] = 0x00;
    bytes[24] = 0x00;
    bytes[25] = 0x00;

    // Byte 26: Checksum for Frame 2
    bytes[26] = _checksum(bytes, 8, 18);

    return _encodeToRawPattern(bytes);
  }

  int _checksum(List<int> bytes, int offset, int length) {
    int sum = 0;
    for (int i = 0; i < length; i++) {
      sum += bytes[offset + i];
    }
    return sum & 0xFF;
  }

  List<int> _encodeToRawPattern(List<int> bytes) {
    List<int> pattern = [];

    // Frame 1
    _encodeFrame(pattern, bytes, 0, 8);
    pattern.add(_gap);

    // Frame 2
    _encodeFrame(pattern, bytes, 8, 19);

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
