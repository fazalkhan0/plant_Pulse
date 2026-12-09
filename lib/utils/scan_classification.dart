enum ScanHealthCategory { healthy, diseased, nonCrop }

class ScanClassification {
  ScanClassification._();

  static String normalizeLabel(String label) {
    return label
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  static bool isHealthy(String label) {
    final normalized = normalizeLabel(label);
    return normalized == 'healthy' ||
        normalized == 'rice_healthy' ||
        normalized.endsWith('_healthy') ||
        normalized.contains('healthy_leaf');
  }

  static bool isNonCrop(String label) {
    final normalized = normalizeLabel(label);
    return {
      '0_background',
      'background',
      'not_a_leaf',
      'not_leaf',
      'not_rice',
      'not_rice_leaf',
      'no_rice_leaf_detected',
      'noriceleafdetected',
      'unknown',
      'unrecognized',
      'other',
    }.contains(normalized);
  }

  static ScanHealthCategory categoryFor(String label) {
    if (isHealthy(label)) return ScanHealthCategory.healthy;
    if (isNonCrop(label)) return ScanHealthCategory.nonCrop;
    return ScanHealthCategory.diseased;
  }
}
