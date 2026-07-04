import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Panasonic Old AC protocol implementation (88-bit / 11-byte frame).
/// Timing: Header 3500µs/3500µs, Bit Mark 850µs, One Space 2600µs, Zero Space 850µs.
class PanasonicOldProtocol extends AcProtocol {
  static const int _hdrMark = 3500;
  static const int _hdrSpace = 3500;
  static const int _bitMark = 850;
  static const int _oneSpace = 2600;
  static const int _zeroSpace = 850;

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
    List<int> bytes = List<int>.filled(11, 0);

    // Preamble
    bytes[0] = 0x02;
    bytes[1] = 0x20;
    bytes[2] = 0xE0;
    bytes[3] = 0x04;

    // Byte 4: Power and Mode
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
    bytes[4] = (state.power ? 0x01 : 0x00) | modeVal;

    // Byte 5: Temp (temp * 2)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[5] = temp * 2;

    // Byte 6: Fan and Swing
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
    bytes[6] = fanVal | 0x0F; // 0x0F for auto swing

    bytes[7] = 0x00;
    bytes[8] = 0x00;
    bytes[9] = 0x00;

    // Byte 10: Checksum (Sum of bytes 0-9 mod 256)
    int sum = 0;
    for (int i = 0; i < 10; i++) {
      sum += bytes[i];
    }
    bytes[10] = sum & 0xFF;

    return encodePulseDistance(
      bytes: bytes,
      hdrMark: _hdrMark,
      hdrSpace: _hdrSpace,
      bitMark: _bitMark,
      oneSpace: _oneSpace,
      zeroSpace: _zeroSpace,
      footerMark: _bitMark,
    );
  }
}
