import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// LG AC protocol implementation.
/// Protocol: 28 bits (encoded into 4 bytes, sent LSB-first).
/// Timing: Header 8400µs/4200µs, Bit Mark 560µs, One Space 1600µs, Zero Space 560µs.
class LgProtocol extends AcProtocol {
  static const int _hdrMark = 8400;
  static const int _hdrSpace = 4200;
  static const int _bitMark = 560;
  static const int _oneSpace = 1600;
  static const int _zeroSpace = 560;

  static const int _minTemp = 18;
  static const int _maxTemp = 30;

  // Mode values
  static const int _modeCool = 0;
  static const int _modeDry = 1;
  static const int _modeFan = 2;
  static const int _modeAuto = 3;
  static const int _modeHeat = 4;

  // Fan speed
  static const int _fanLow = 0;
  static const int _fanMed = 2;
  static const int _fanHigh = 4;
  static const int _fanAuto = 5;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    // We will build a 28-bit integer, which can be stored in a 4-byte list.
    // Nibbles (4 bits each):
    // N0 = 8, N1 = 8 (Manufacturer code 0x88)
    // N2 = Mode & Power (If Power is off, N2 = 0xC. Otherwise N2 = mode)
    // N3 = Temperature (temp - 15)
    // N4 = Fan Speed
    // N5 = 0
    // N6 = 0
    // N7 = Checksum (sum of N0 to N6 mod 16)

    int n0 = 8;
    int n1 = 8;

    int n2 = _modeCool;
    if (!state.power) {
      n2 = 0xC; // Power Off command
    } else {
      switch (state.mode) {
        case AcMode.cool:
          n2 = _modeCool;
          break;
        case AcMode.dry:
          n2 = _modeDry;
          break;
        case AcMode.fan:
          n2 = _modeFan;
          break;
        case AcMode.auto:
          n2 = _modeAuto;
          break;
        case AcMode.heat:
          n2 = _modeHeat;
          break;
      }
    }

    int temp = state.temperature.clamp(_minTemp, _maxTemp);
    int n3 = temp - 15;

    int n4 = _fanAuto;
    switch (state.fanSpeed) {
      case FanSpeed.low:
        n4 = _fanLow;
        break;
      case FanSpeed.medium:
        n4 = _fanMed;
        break;
      case FanSpeed.high:
        n4 = _fanHigh;
        break;
      case FanSpeed.auto:
        n4 = _fanAuto;
        break;
    }

    int n5 = 0;
    int n6 = 0;

    // Checksum
    int checksum = (n0 + n1 + n2 + n3 + n4 + n5 + n6) & 0x0F;
    int n7 = checksum;

    // Build the 28-bit value (LSB-first transmission, Nibble 0 is sent first)
    // Let's pack nibbles into 4 bytes:
    // Byte 0: N1(4) | N0(4)
    // Byte 1: N3(4) | N2(4)
    // Byte 2: N5(4) | N4(4)
    // Byte 3: N7(4) | N6(4)
    List<int> bytes = List<int>.filled(4, 0);
    bytes[0] = (n0 & 0x0F) | ((n1 & 0x0F) << 4);
    bytes[1] = (n2 & 0x0F) | ((n3 & 0x0F) << 4);
    bytes[2] = (n4 & 0x0F) | ((n5 & 0x0F) << 4);
    bytes[3] = (n6 & 0x0F) | ((n7 & 0x0F) << 4);

    return encodePulseDistance(
      bytes: bytes,
      hdrMark: _hdrMark,
      hdrSpace: _hdrSpace,
      bitMark: _bitMark,
      oneSpace: _oneSpace,
      zeroSpace: _zeroSpace,
      footerMark: _bitMark,
      numBits: 28,
    );
  }
}
