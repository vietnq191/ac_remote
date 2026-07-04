import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Carrier AC protocol implementation (Midea 48-bit protocol compatible).
/// Protocol: 6 bytes (48 bits). Bytes 1, 3, 5 are bitwise NOT of Bytes 0, 2, 4.
/// Timing: Header 4400µs/4400µs, Bit Mark 560µs, One Space 1650µs, Zero Space 560µs.
class CarrierProtocol extends AcProtocol {
  static const int _hdrMark = 4400;
  static const int _hdrSpace = 4400;
  static const int _bitMark = 560;
  static const int _oneSpace = 1650;
  static const int _zeroSpace = 560;

  static const int _minTemp = 17;
  static const int _maxTemp = 30;

  // Modes
  static const int _modeAuto = 0x00;
  static const int _modeCool = 0x01;
  static const int _modeDry = 0x02;
  static const int _modeHeat = 0x03;
  static const int _modeFan = 0x04;

  // Fan speeds
  static const int _fanAuto = 0x1F;
  static const int _fanLow = 0x0C;
  static const int _fanMed = 0x0E;
  static const int _fanHigh = 0x0B;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(6, 0);

    // Byte 0: Carrier Midea preamble
    bytes[0] = 0xB2;

    // Byte 2: Mode and Temperature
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
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    // Temp offset: temp - 17, shifted to upper nibble
    int tempVal = (temp - 17) & 0x0F;
    bytes[2] = (modeVal & 0x07) | (tempVal << 4);

    // Byte 4: Power and Fan speed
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
    // Power bit: bit 5 (0x20)
    int powerVal = state.power ? 0x20 : 0x00;
    bytes[4] = (fanVal & 0x1F) | powerVal;

    // Bytes 1, 3, 5 are bitwise NOT of Bytes 0, 2, 4
    bytes[1] = (~bytes[0]) & 0xFF;
    bytes[3] = (~bytes[2]) & 0xFF;
    bytes[5] = (~bytes[4]) & 0xFF;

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
