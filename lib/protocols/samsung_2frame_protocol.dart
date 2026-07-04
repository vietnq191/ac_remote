import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Samsung 2-Frame AC protocol implementation (224-bit / 28-byte total).
/// Protocol: Two 14-byte frames separated by a 10ms gap.
/// Timing: Header 3000µs/3000µs, Bit Mark 500µs, One Space 1500µs, Zero Space 500µs.
class Samsung2FrameProtocol extends AcProtocol {
  static const int _hdrMark = 3000;
  static const int _hdrSpace = 3000;
  static const int _bitMark = 500;
  static const int _oneSpace = 1500;
  static const int _zeroSpace = 500;
  static const int _gap = 10000; // 10ms gap

  static const int _minTemp = 16;
  static const int _maxTemp = 30;

  // Modes
  static const int _modeCool = 0x00;
  static const int _modeDry = 0x10;
  static const int _modeFan = 0x20;
  static const int _modeHeat = 0x30;
  static const int _modeAuto = 0x40;

  // Fan speed
  static const int _fanLow = 0x00;
  static const int _fanMed = 0x20;
  static const int _fanHigh = 0x40;
  static const int _fanAuto = 0x60;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(28, 0);

    // ── Frame 1 (0 to 13) ──
    bytes[0] = 0x02;
    bytes[1] = 0x92;
    bytes[2] = 0x0F;
    bytes[3] = 0x00;
    bytes[4] = 0x00;
    bytes[5] = 0x00; // Power state setup
    bytes[6] = 0x00;
    bytes[7] = 0x00;
    bytes[8] = 0x00;
    bytes[9] = 0x00;
    bytes[10] = 0x00;
    bytes[11] = 0x00;
    bytes[12] = 0x00;
    bytes[13] = _checksum(bytes, 1, 12); // Checksum Frame 1

    // ── Frame 2 (14 to 27) ──
    bytes[14] = 0x02;
    bytes[15] = 0x92;
    bytes[16] = 0x0F;
    bytes[17] = 0x00;
    bytes[18] = 0x00;

    // Byte 19: Mode & Power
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
    bytes[19] = modeVal | (state.power ? 0x01 : 0x02);

    // Byte 20: Temperature (temp - 15)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[20] = (temp - 15) & 0x0F;

    // Byte 21: Fan speed & Swing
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
    int swingVal =
        (state.swing == SwingMode.vertical || state.swing == SwingMode.both)
        ? 0x02
        : 0x00;
    bytes[21] = fanVal | swingVal;

    bytes[22] = 0x00;
    bytes[23] = 0x00;
    bytes[24] = 0x00;
    bytes[25] = 0x00;
    bytes[26] = 0x00;
    bytes[27] = _checksum(bytes, 15, 12); // Checksum Frame 2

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
    _encodeFrame(pattern, bytes, 0, 14);
    pattern.add(_gap);

    // Frame 2
    _encodeFrame(pattern, bytes, 14, 14);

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
