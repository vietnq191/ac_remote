import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Mitsubishi Electric AC protocol implementation.
/// Protocol: 18 bytes (144 bits), Pulse Distance Encoding, 38kHz carrier, LSB-first.
class MitsubishiProtocol extends AcProtocol {
  static const int _hdrMark = 3400;
  static const int _hdrSpace = 1700;
  static const int _bitMark = 420;
  static const int _oneSpace = 1280;
  static const int _zeroSpace = 420;

  static const int _minTemp = 16;
  static const int _maxTemp = 31;

  // Modes
  static const int _modeCool = 0x18;
  static const int _modeDry = 0x10;
  static const int _modeHeat = 0x08;
  static const int _modeFan = 0x38;
  static const int _modeAuto = 0x20;

  // Fan speeds
  static const int _fanLow = 0x01;
  static const int _fanMed = 0x02;
  static const int _fanHigh = 0x03;
  static const int _fanAuto = 0x80;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    List<int> bytes = List<int>.filled(18, 0);

    // Fixed preamble bytes for Mitsubishi Electric
    bytes[0] = 0x23;
    bytes[1] = 0xCB;
    bytes[2] = 0x26;
    bytes[3] = 0x01;
    bytes[4] = 0x00;

    // Byte 5: Power status
    bytes[5] = state.power ? 0x20 : 0x00;

    // Byte 6: AC Mode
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
    bytes[6] = modeVal;

    // Byte 7: Temperature (temp - 16)
    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[7] = temp - 16;

    // Byte 8: Fan speed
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
    bytes[8] = fanVal;

    // Bytes 9-16: Defaults/Timers (unused in basic control)
    bytes[9] = 0x00;
    bytes[10] = 0x00;
    bytes[11] = 0x00;
    bytes[12] = 0x00;
    bytes[13] = 0x00;
    bytes[14] = 0x00;
    bytes[15] = 0x00;
    bytes[16] = 0x00;

    // Byte 17: Checksum (Sum of bytes 0 to 16 mod 256)
    int sum = 0;
    for (int i = 0; i < 17; i++) {
      sum += bytes[i];
    }
    bytes[17] = sum & 0xFF;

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
