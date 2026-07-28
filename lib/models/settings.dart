/// Prayer-time calculation methods, used by the Settings screen and the
/// prayer-times feature added in a later stage. Defined now so the settings
/// persistence schema doesn't need to migrate when that stage lands.
enum CalculationMethod {
  muslimWorldLeague,
  islamicSocietyOfNorthAmerica,
  egyptian,
  ummAlQura,
  karachi,
}
