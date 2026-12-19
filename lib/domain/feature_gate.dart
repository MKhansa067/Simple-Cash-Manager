class FeatureGate {
  static const freeBookLimit = 2;

  static bool canCreateBook({
    required int activeBookCount,
    required bool isPro,
  }) {
    return isPro || activeBookCount < freeBookLimit;
  }
}
