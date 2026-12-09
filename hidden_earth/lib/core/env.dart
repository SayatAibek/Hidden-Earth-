class Env {
  const Env._();

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const String openTripMapApiKey = String.fromEnvironment(
    'OPENTRIPMAP_API_KEY',
  );

  static const String name = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'development',
  );

  static const String host = 'api.opentripmap.com';
}
