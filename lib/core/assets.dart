/// Centralized asset paths so the rest of the app never hardcodes strings.
class A {
  A._();

  static const _base = 'assets/';

  // Loading backgrounds
  static const loadingVertical = '${_base}loading_vertical.webp';
  static const loadingHorizontal = '${_base}loading_horizontal.webp';

  // App icon (also reused as a logo inside the UI)
  static const icon = '${_base}icon.png';

  // Gods / bosses
  static const godZeus = '${_base}god_zeus.webp';
  static const godHades = '${_base}god_hades.webp';
  static const godAres = '${_base}god_ares.webp';
  static const godPoseidon = '${_base}god_poseidon.webp';

  // Heroes / portraits
  static const heroAchilles = '${_base}achilles_portrait.webp';
  static const heroOracle = '${_base}hero_oracle.webp';

  // Locations (battle backgrounds)
  static const locationOlympus = '${_base}location_olympus.webp';
  static const locationUnderworld = '${_base}location_underworld.webp';
  static const locationHell = '${_base}location_hell.webp';

  // Match-3 gems / tiles
  static const gemSword = '${_base}weapon_greek_sword.webp';
  static const gemShield = '${_base}shield_medusa_aegis.webp';
  static const gemRuby = '${_base}gem_red_ruby_heart.webp';
  static const gemDiamond = '${_base}gem_blue_diamond.webp';
  static const gemEmerald = '${_base}gem_green_emerald.webp';
  static const gemOrb = '${_base}gem_cosmic_orb.webp';
  static const gemAmethyst = '${_base}gem_purple_amethyst_heart.webp';

  // Decorative relics
  static const relicLightning = '${_base}relic_amphora_lightning.webp';
  static const relicOwl = '${_base}relic_amphora_owl.webp';
  static const amphoraHeracles = '${_base}amphora_ancient_heracles.webp';
}
