import '../models/ac_state.dart';
import 'ac_protocol.dart';

/// Daikin AC protocol implementation (standard Daikin protocol).
/// Protocol: 3 sections (8 + 8 + 19 = 35 bytes), Pulse Distance Encoding,
/// 38kHz carrier, LSB-first bit order.
/// Reference: IRremoteESP8266 library - IRDaikinESP class (ir_Daikin.cpp).
/// Used by: Most standard Daikin split AC units (FTK/FTKD/FTV series).
class DaikinProtocol extends AcProtocol {
  // ── Timing constants (µs) from IRremoteESP8266 ──
  static const int _hdrMark = 3650;
  static const int _hdrSpace = 1623;
  static const int _bitMark = 428;
  static const int _oneSpace = 1280;
  static const int _zeroSpace = 428;
  static const int _gap = 29000; // Gap between sections

  // ── Section lengths ──
  static const int _section1Len = 8;
  static const int _section2Len = 8;
  static const int _section3Len = 19;
  static const int _stateLen = 35; // Total bytes

  // ── Temperature range ──
  static const int _minTemp = 18;
  static const int _maxTemp = 32;

  // ── Mode values (bits 4-6 of byte 21) ──
  static const int _modeAuto = 0x0; // 0b000
  static const int _modeDry = 0x2; // 0b010
  static const int _modeCool = 0x3; // 0b011
  static const int _modeHeat = 0x4; // 0b100
  static const int _modeFan = 0x6; // 0b110

  // ── Fan speed values (upper nibble of byte 24) ──
  static const int _fanMin = 0x3; // Level 1 (Low)
  static const int _fanMed = 0x5; // Level 3 (Medium)
  static const int _fanMax =
      0x7; // Level 5 (High)  ← fixed from IRremoteESP8266 notes
  static const int _fanAuto = 0xA; // Auto

  // ── Swing values (nibbles of byte 24 & 25) ──
  static const int _swingOn = 0xF;
  static const int _swingOff = 0x0;

  @override
  int get carrierFrequency => 38000;

  @override
  List<int> encode(AcState state) {
    final bytes = List<int>.filled(_stateLen, 0);

    // ═══════════════════════════════════════════
    // Section 1 (bytes 0–7): Fixed preamble
    // ═══════════════════════════════════════════
    bytes[0] = 0x11;
    bytes[1] = 0xDA;
    bytes[2] = 0x27;
    bytes[3] = 0x00;
    bytes[4] = 0xC5;
    bytes[5] = 0x00; // Comfort mode (bit 0) – leave off
    bytes[6] = 0x00;
    // bytes[7] = checksum (calculated later)

    // ═══════════════════════════════════════════
    // Section 2 (bytes 8–15): Fixed preamble
    // ═══════════════════════════════════════════
    bytes[8] = 0x11;
    bytes[9] = 0xDA;
    bytes[10] = 0x27;
    bytes[11] = 0x00;
    bytes[12] = 0x42;
    bytes[13] = 0x00;
    bytes[14] = 0x00;
    // bytes[15] = checksum (calculated later)

    // ═══════════════════════════════════════════
    // Section 3 (bytes 16–34): AC state data
    // ═══════════════════════════════════════════
    bytes[16] = 0x11;
    bytes[17] = 0xDA;
    bytes[18] = 0x27;
    bytes[19] = 0x00;
    bytes[20] = 0x00;

    // ── Byte 21: Power | OnTimer | OffTimer | pad | Mode(3) | pad ──
    // Bitfield layout (LSB to MSB, C++ bitfield packing on little-endian):
    //   bit 0: Power (0=off, 1=on)
    //   bit 1: OnTimer enable
    //   bit 2: OffTimer enable
    //   bit 3: reserved (set to 0)
    //   bits 4-6: Mode (3 bits)
    //   bit 7: reserved
    final int mode = _encodeMode(state.mode);
    final int power = state.power ? 1 : 0;
    bytes[21] = (power & 0x01) | ((mode & 0x07) << 4);

    // ── Byte 22: pad(1) | Temp(7) ──
    // Temperature value stored in bits 1-7 (bit 0 unused).
    // Actual byte value = temp << 1.
    final int temp = state.temperature.clamp(_minTemp, _maxTemp);
    bytes[22] = (temp << 1) & 0xFE;

    // ── Byte 23: reserved ──
    bytes[23] = 0x00;

    // ── Byte 24: SwingV(4) | Fan(4) ──
    // Lower nibble: Swing vertical (0x0=off, 0xF=auto-swing)
    // Upper nibble: Fan speed
    final int fan = _encodeFan(state.fanSpeed);
    int swingV = _swingOff;
    if (state.swing == SwingMode.vertical || state.swing == SwingMode.both) {
      swingV = _swingOn;
    }
    bytes[24] = (swingV & 0x0F) | ((fan & 0x0F) << 4);

    // ── Byte 25: SwingH(4) | pad(4) ──
    int swingH = _swingOff;
    if (state.swing == SwingMode.horizontal || state.swing == SwingMode.both) {
      swingH = _swingOn;
    }
    bytes[25] = swingH & 0x0F;

    // ── Bytes 26-30: Timer settings ──
    // Not implemented; set to defaults from IRremoteESP8266 stateReset().
    bytes[26] = 0x00;
    bytes[27] = 0x06; // Default
    bytes[28] = 0x60; // Default
    bytes[29] = 0x00;
    bytes[30] = 0x00;

    // ── Byte 31: Powerful(1) | pad(7) ──
    // Bit 0 = Powerful/Turbo. Bits 6-7 are reserved (0xC0 in default).
    bytes[31] = 0xC0 | (state.turbo ? 0x01 : 0x00);

    // ── Byte 32: pad(1) | Econo(1) | pad(6) ──
    bytes[32] = 0x00;

    // ── Byte 33: pad(1) | Eye(1) | Mold(1) | Quiet(1) | pad(4) ──
    bytes[33] = 0x00;

    // ── Checksums ──
    // Each section's last byte = sum of previous bytes in that section (& 0xFF).
    bytes[7] = _checksum(bytes, 0, _section1Len - 1);
    bytes[15] = _checksum(bytes, _section1Len, _section2Len - 1);
    bytes[34] = _checksum(bytes, _section1Len + _section2Len, _section3Len - 1);

    return _encodeToRawPattern(bytes);
  }

  // ── Mode encoder ──
  int _encodeMode(AcMode mode) {
    switch (mode) {
      case AcMode.cool:
        return _modeCool;
      case AcMode.dry:
        return _modeDry;
      case AcMode.heat:
        return _modeHeat;
      case AcMode.fan:
        return _modeFan;
      case AcMode.auto:
        return _modeAuto;
    }
  }

  // ── Fan speed encoder ──
  int _encodeFan(FanSpeed fan) {
    switch (fan) {
      case FanSpeed.low:
        return _fanMin;
      case FanSpeed.medium:
        return _fanMed;
      case FanSpeed.high:
        return _fanMax;
      case FanSpeed.auto:
        return _fanAuto;
    }
  }

  // ── Checksum: sum of `count` bytes starting at `offset` ──
  int _checksum(List<int> bytes, int offset, int count) {
    int sum = 0;
    for (int i = offset; i < offset + count; i++) {
      sum += bytes[i];
    }
    return sum & 0xFF;
  }

  // ═══════════════════════════════════════════
  // Raw IR pattern encoding
  // ═══════════════════════════════════════════
  List<int> _encodeToRawPattern(List<int> bytes) {
    final pattern = <int>[];

    // Section 1 → gap → Section 2 → gap → Section 3
    _encodeSection(pattern, bytes, 0, _section1Len);
    pattern.add(_gap); // Space between section 1 and 2

    _encodeSection(pattern, bytes, _section1Len, _section2Len);
    pattern.add(_gap); // Space between section 2 and 3

    _encodeSection(pattern, bytes, _section1Len + _section2Len, _section3Len);
    // No trailing gap after last section

    return pattern;
  }

  /// Encodes one section: [header_mark, header_space, data_bits..., footer_mark]
  void _encodeSection(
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
