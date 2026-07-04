/* Single source of truth for all AC brands. Add a value here and the
   compiler forces every switch (logo, models, protocol) to handle it. */
enum AcBrand {
  aquaHaier('Aqua (Haier)', 'assets/logos/haier.png'),
  daikin('Daikin', 'assets/logos/daikin.png'),
  panasonic('Panasonic', 'assets/logos/panasonic.png'),
  samsung('Samsung', 'assets/logos/samsung.png'),
  lg('LG', 'assets/logos/lg.png'),
  sumikura('Sumikura', 'assets/logos/sumikura.png'),
  mitsubishi('Mitsubishi', 'assets/logos/mitsubishi.png'),
  toshiba('Toshiba', 'assets/logos/toshiba.png'),
  carrier('Carrier', 'assets/logos/carrier.png'),
  gree('Gree', 'assets/logos/gree.png');

  final String displayName;
  final String logoAsset;

  const AcBrand(this.displayName, this.logoAsset);

  /* Looks up a brand by its saved display name. Null if unknown. */
  static AcBrand? fromDisplayName(String? name) {
    if (name == null) return null;
    for (final brand in AcBrand.values) {
      if (brand.displayName == name) return brand;
    }
    return null;
  }
}
