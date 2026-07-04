import 'package:flutter_test/flutter_test.dart';
import 'package:ac_remote/models/ac_state.dart';
import 'package:ac_remote/protocols/lg_protocol.dart';
import 'package:ac_remote/protocols/carrier_protocol.dart';

void main() {
  group('Protocol Encoding Tests', () {
    test('LgProtocol encodes state correctly', () {
      final protocol = LgProtocol();
      final state = AcState(
        power: true,
        mode: AcMode.cool,
        temperature: 24,
        fanSpeed: FanSpeed.low,
      );

      final pattern = protocol.encode(state);

      // Verify that pattern is not empty
      expect(pattern, isNotEmpty);
      
      // Header mark and space checks
      expect(pattern[0], 8400); // _hdrMark
      expect(pattern[1], 4200); // _hdrSpace
    });

    test('CarrierProtocol encodes state correctly', () {
      final protocol = CarrierProtocol();
      final state = AcState(
        power: false,
        mode: AcMode.dry,
        temperature: 25,
        fanSpeed: FanSpeed.auto,
      );

      final pattern = protocol.encode(state);

      expect(pattern, isNotEmpty);
      expect(pattern[0], 4400); // _hdrMark
      expect(pattern[1], 4400); // _hdrSpace
    });
  });
}
