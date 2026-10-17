class AppAssets {
  AppAssets._();

  static const String logo = 'assets/images/logo.png';

  /// The brand banner — the editorial photograph behind the home hero, the
  /// splash and the sign-in screens.
  ///
  /// It ships in the bundle rather than being fetched. It is the first thing
  /// anyone sees, so no slow or flaky network should be able to leave it
  /// blank, and a cold start should not wait on a multi-megabyte download
  /// before the hero can paint.
  static const String heroBanner = 'assets/images/hero_banner.jpg';

  static const String fallbackProductImage =
      'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?auto=format&fit=crop&w=1200&q=80';

  /// The same banner over the network, kept for the call sites that hand a
  /// URL straight to `CachedNetworkImage` — the CMS fallback and the artwork
  /// behind a story. Prefer [heroBanner] for anything new.
  static const String fallbackHeroImage =
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=2200&q=90';
  static const String fallbackAboutImage =
      'https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?auto=format&fit=crop&w=2200&q=90';
  static const String menHeroImage =
      'https://images.unsplash.com/photo-1617137984095-74e4e5e3613f?auto=format&fit=crop&w=1600&q=85';
  static const String womenHeroImage =
      'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1600&q=85';
  static const String kidsHeroImage =
      'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=1600&q=85';
}
