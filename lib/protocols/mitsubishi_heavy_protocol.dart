import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Mitsubishi Heavy Industries AC protocol implementation.
/// Protocol: 14 bytes (112 bits), Pulse Distance Encoding, 38kHz carrier, LSB-first.
class MitsubishiHeavyProtocol extends AcProtocol {
  static const int _hdrMark = 3200;
  static const int _hdrSpace = 1600;
  static const int _bitMark = 400;
  static const int _oneSpace = 1200;
  static const int _zeroSpace = 400;

  static const int _minTemp = 17;
  static const int _maxTemp = 30;

  // Modes
  static const int _modeAuto = 0x00;
  static const int _modeCool = 0x01;
  static const int _modeDry = 0x02;
  static const int _modeFan = 0x03;
  static const int _modeHeat = 0x04;

  // Fan speeds
  static const int _fanAuto = 0x00;
  static const int _fanLow = 0x01;
  static const int _fanMed = 0x02;
  static const int _fanHigh = 0x03;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(14, 0);

    // Preamble for Mitsubishi Heavy
    bytes[0] = 0x52;
    bytes[1] = 0xAE;
    bytes[2] = 0xC3;
    bytes[3] = 0x26;
    bytes[4] = 0x11;

    // Byte 5: Power and Mode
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
    // Power is bit 3 (0x08)
    bytes[5] = (modeVal & 0x07) | (state.power ? 0x08 : 0x00);

    // Byte 6: Temperature (bitwise inverted temp - 17)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    int tempVal = (temp - 17) & 0x0F;
    bytes[6] = tempVal | ((~tempVal & 0x0F) << 4);

    // Byte 7: Fan Speed & Swing V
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
    int swingV =
        (state.swing == SwingMode.vertical || state.swing == SwingMode.both)
        ? 0x04
        : 0x00;
    bytes[7] = (fanVal & 0x03) | swingV;

    // Defaults
    bytes[8] = 0x00;
    bytes[9] = 0x00;
    bytes[10] = 0x00;
    bytes[11] = 0x00;
    bytes[12] = 0x00;

    // Byte 13: Checksum (Sum of bytes 0 to 12 mod 256)
    int sum = 0;
    for (int i = 0; i < 13; i++) {
      sum += bytes[i];
    }
    bytes[13] = sum & 0xFF;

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
