import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Samsung AC protocol implementation.
/// Protocol: 14 bytes (112 bits), Pulse Distance Encoding, 38kHz carrier, LSB-first.
class SamsungProtocol extends AcProtocol {
  static const int _hdrMark = 3000;
  static const int _hdrSpace = 3000;
  static const int _bitMark = 500;
  static const int _oneSpace = 1500;
  static const int _zeroSpace = 500;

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
    List<int> bytes = List<int>.filled(14, 0);

    // Preambles
    bytes[0] = 0x02;
    bytes[1] = 0x92;
    bytes[2] = 0x0F;
    bytes[3] = 0x00;
    bytes[4] = 0x00;

    // Byte 5: Power & Mode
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
    // Power bit (0x01 for ON, 0x02 for OFF or toggle)
    bytes[5] = modeVal | (state.power ? 0x01 : 0x02);

    // Byte 6: Temperature (offset from 15)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[6] = (temp - 15) & 0x0F;

    // Byte 7: Fan & Swing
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
    int swingVal = 0x00; // off
    if (state.swing == SwingMode.vertical || state.swing == SwingMode.both) {
      swingVal = 0x02; // Swing ON
    }
    bytes[7] = fanVal | swingVal;

    // Remaining bytes
    bytes[8] = 0x00;
    bytes[9] = 0x00;
    bytes[10] = 0x00;
    bytes[11] = 0x00;
    bytes[12] = 0x00;

    // Byte 13: Checksum (Sum of bytes 1 to 12 modulo 256)
    int sum = 0;
    for (int i = 1; i < 13; i++) {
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
