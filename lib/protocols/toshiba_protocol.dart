import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Toshiba AC protocol implementation.
/// Protocol: 9 bytes (72 bits), Pulse Distance Encoding, 38kHz carrier, LSB-first.
class ToshibaProtocol extends AcProtocol {
  static const int _hdrMark = 4400;
  static const int _hdrSpace = 4400;
  static const int _bitMark = 560;
  static const int _oneSpace = 1620;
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
  static const int _fanAuto = 0x00;
  static const int _fanLow = 0x02;
  static const int _fanMed = 0x04;
  static const int _fanHigh = 0x06;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(9, 0);

    // Toshiba prefix
    bytes[0] = 0xF2;
    bytes[1] = 0x0D;

    // Byte 2: Power and Mode
    // Bit 3 is Power (1 = ON, 0 = OFF). Bits 0-2 are Mode.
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
    bytes[2] = (state.power ? 0x08 : 0x00) | (modeVal & 0x07);

    // Byte 3: Temperature (temp - 17, clamp 17-30)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[3] = (temp - 17) & 0x0F;

    // Byte 4: Fan speed & Swing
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
    // Swing bit: bit 7 (0x80)
    int swingVal = 0x00;
    if (state.swing == SwingMode.vertical || state.swing == SwingMode.both) {
      swingVal = 0x40; // Swing bit in Toshiba is usually 0x40 or 0x80
    }
    bytes[4] = (fanVal & 0x0F) | swingVal;

    bytes[5] = 0x00;
    bytes[6] = 0x00;
    bytes[7] = 0x00;

    // Byte 8: Checksum (XOR of bytes 0 to 7)
    int xorSum = 0;
    for (int i = 0; i < 8; i++) {
      xorSum ^= bytes[i];
    }
    bytes[8] = xorSum & 0xFF;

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
