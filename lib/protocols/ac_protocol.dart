import '../models/ac_state.dart';

/// Base class for all AC IR protocols.
abstract class AcProtocol {
  /// The carrier frequency for this protocol, usually 38000 (38kHz).
  int get carrierFrequency => 38000;

  /// Encodes the current AC state into a raw IR pattern (list of microseconds).
  List<int> encode(AcState state);

  /// Helper to encode a list of bytes into a pulse distance modulation pattern.
  List<int> encodePulseDistance({
    required List<int> bytes,
    required int hdrMark,
    required int hdrSpace,
    required int bitMark,
    required int oneSpace,
    required int zeroSpace,
    int? footerMark,
    int? numBits,
    bool msbFirst = false,
  }) {
    final List<int> pattern = [];

    // Header
    if (hdrMark > 0 && hdrSpace > 0) {
      pattern.add(hdrMark);
      pattern.add(hdrSpace);
    }

    final int totalBits = numBits ?? (bytes.length * 8);

    for (int i = 0; i < totalBits; i++) {
      final int byteIndex = i ~/ 8;
      final int bitIndex;
      if (msbFirst) {
        bitIndex = 7 - (i % 8);
      } else {
        bitIndex = i % 8;
      }
      final int bitValue = (bytes[byteIndex] >> bitIndex) & 1;

      pattern.add(bitMark);
      pattern.add(bitValue == 1 ? oneSpace : zeroSpace);
    }

    // Footer
    if (footerMark != null && footerMark > 0) {
      pattern.add(footerMark);
    }

    return pattern;
  }
}
