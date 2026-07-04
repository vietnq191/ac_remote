import '../models/ac_brand.dart';
import '../protocols/haier_yrw02_protocol.dart';
import '../protocols/haier_ac_protocol.dart';
import '../protocols/daikin_protocol.dart';
import '../protocols/panasonic_protocol.dart';
import '../protocols/panasonic_old_protocol.dart';
import '../protocols/samsung_protocol.dart';
import '../protocols/samsung_2frame_protocol.dart';
import '../protocols/sumikura_protocol.dart';
import '../protocols/lg_protocol.dart';
import '../protocols/mitsubishi_protocol.dart';
import '../protocols/mitsubishi_heavy_protocol.dart';
import '../protocols/toshiba_protocol.dart';
import '../protocols/gree_protocol.dart';
import '../protocols/carrier_protocol.dart';
import '../protocols/ac_protocol.dart';

class IrDatabaseService {
  /* Returns the remote models supported for a brand. */
  static Future<List<String>> getModelsForBrand(AcBrand brand) async {
    switch (brand) {
      case AcBrand.aquaHaier:
        return ['YR-W02 Remote (112-bit)', 'Standard/Older (72-bit)'];
      case AcBrand.mitsubishi:
        return ['Electric (144-bit)', 'Heavy Industries (112-bit)'];
      case AcBrand.panasonic:
        return ['Standard (216-bit)', 'Older Models (88-bit)'];
      case AcBrand.samsung:
        return ['Standard (14-byte)', 'Premium/Newer (28-byte)'];
      case AcBrand.carrier:
        return ['Midea OEM (48-bit)', 'Gree OEM (64-bit)'];
      case AcBrand.daikin:
      case AcBrand.sumikura:
      case AcBrand.lg:
      case AcBrand.toshiba:
      case AcBrand.gree:
        return ['Standard (Universal)'];
    }
  }

  /* Picks the IR encoder for a brand + model. */
  static Future<AcProtocol> getProtocol(AcBrand brand, String model) async {
    final lowerModel = model.toLowerCase();

    switch (brand) {
      case AcBrand.aquaHaier:
        return lowerModel.contains('72-bit')
            ? HaierAcProtocol()
            : HaierAcYrw02Protocol();
      case AcBrand.daikin:
        return DaikinProtocol();
      case AcBrand.panasonic:
        return lowerModel.contains('88-bit')
            ? PanasonicOldProtocol()
            : PanasonicProtocol();
      case AcBrand.samsung:
        return lowerModel.contains('28-byte')
            ? Samsung2FrameProtocol()
            : SamsungProtocol();
      case AcBrand.sumikura:
        return SumikuraProtocol();
      case AcBrand.lg:
        return LgProtocol();
      case AcBrand.mitsubishi:
        return lowerModel.contains('heavy')
            ? MitsubishiHeavyProtocol()
            : MitsubishiProtocol();
      case AcBrand.toshiba:
        return ToshibaProtocol();
      case AcBrand.carrier:
        return lowerModel.contains('gree') ? GreeProtocol() : CarrierProtocol();
      case AcBrand.gree:
        return GreeProtocol();
    }
  }
}
