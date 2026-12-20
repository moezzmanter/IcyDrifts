class AppConstants {
  AppConstants._();

  static const String appName = 'IcyDrifts';

  // Cloudinary (public unsigned config only — never add your API secret here)
  static const String cloudinaryCloudName = 'c2fz0wxq';
  static const String cloudinaryUploadPreset = 'icydrifts_avatars';

  // Google Cloud OAuth 2.0 "Web client" ID (required by google_sign_in 7.x on Android)
  static const String googleServerClientId =
      '232026728088-05r62knh4699eqsk899heu8bhren4kvf.apps.googleusercontent.com';

  static const int maxPlacesPerReservation = 10;
}
