/// Traffic-light health status used across dashboard, metrics, and alerts.
enum HealthStatus {
  green,
  blue,
  amber,
  red,
  unknown;

  static HealthStatus fromJson(String? value) {
    return switch (value?.toLowerCase()) {
      'green' => HealthStatus.green,
      'blue' => HealthStatus.blue,
      'amber' => HealthStatus.amber,
      'red' => HealthStatus.red,
      _ => HealthStatus.unknown,
    };
  }

  String toJson() => name;

  String get displayLabel => switch (this) {
    HealthStatus.green => 'Normal',
    HealthStatus.blue => 'Deshidratació',
    HealthStatus.amber => 'Precaució',
    HealthStatus.red => 'Alerta',
    HealthStatus.unknown => 'Sense dades',
  };
}

/// Population profile determining personalized baseline thresholds.
enum UserProfileType {
  general,
  elderly,
  chronic,
  athlete,
  heatWorker;

  static UserProfileType fromJson(String? value) {
    return switch (value) {
      'general' => UserProfileType.general,
      'elderly' => UserProfileType.elderly,
      'chronic' => UserProfileType.chronic,
      'athlete' => UserProfileType.athlete,
      'heatWorker' || 'heat_worker' => UserProfileType.heatWorker,
      _ => UserProfileType.general,
    };
  }

  String toJson() => name;

  String get displayLabel => switch (this) {
    UserProfileType.general => 'General',
    UserProfileType.elderly => 'Persona gran',
    UserProfileType.chronic => 'Pacient crònic',
    UserProfileType.athlete => 'Esportista',
    UserProfileType.heatWorker => 'Treball amb calor',
  };

  String get description => switch (this) {
    UserProfileType.general => 'Llindars estàndard per a adults.',
    UserProfileType.elderly =>
      'Major sensibilitat davant deshidratació, caigudes i canvis tèrmics.',
    UserProfileType.chronic =>
      'Seguiment estret de deriva cardíaca i freqüència respiratòria.',
    UserProfileType.athlete =>
      'Adaptat a esforç físic alt i recuperació ràpida.',
    UserProfileType.heatWorker =>
      'Prioritza estrès tèrmic i pèrdua d’hidratació.',
  };
}

/// Physical activity intensity derived from the LIS2DW12 accelerometer.
enum ActivityLevel {
  rest,
  light,
  moderate,
  high;

  static ActivityLevel fromJson(String? value) {
    return switch (value?.toLowerCase()) {
      'rest' => ActivityLevel.rest,
      'light' => ActivityLevel.light,
      'moderate' => ActivityLevel.moderate,
      'high' => ActivityLevel.high,
      _ => ActivityLevel.rest,
    };
  }

  String toJson() => name;

  String get displayLabel => switch (this) {
    ActivityLevel.rest => 'Repòs',
    ActivityLevel.light => 'Lleugera',
    ActivityLevel.moderate => 'Moderada',
    ActivityLevel.high => 'Intensa',
  };

  double get numericLevel => switch (this) {
    ActivityLevel.rest => 0,
    ActivityLevel.light => 1,
    ActivityLevel.moderate => 2,
    ActivityLevel.high => 3,
  };
}

/// Domain category for health and telemetry alerts.
enum AlertCategory {
  dehydration,
  fever,
  cardiacDrift,
  respiratory,
  fall,
  staleData,
  unknown;

  static AlertCategory fromJson(String? value) {
    return switch (value?.toLowerCase()) {
      'dehydration' => AlertCategory.dehydration,
      'fever' => AlertCategory.fever,
      'cardiacdrift' || 'cardiac_drift' => AlertCategory.cardiacDrift,
      'respiratory' => AlertCategory.respiratory,
      'fall' || 'emergency' || 'emergency_escalated_112' => AlertCategory.fall,
      'staledata' || 'stale_data' => AlertCategory.staleData,
      _ => AlertCategory.unknown,
    };
  }

  String toJson() => name;

  String get displayLabel => switch (this) {
    AlertCategory.dehydration => 'Hidratació',
    AlertCategory.fever => 'Temperatura',
    AlertCategory.cardiacDrift => 'Pols cardíac',
    AlertCategory.respiratory => 'Respiració',
    AlertCategory.fall => 'Emergència / Caiguda',
    AlertCategory.staleData => 'Connexió polsera',
    AlertCategory.unknown => 'Avís general',
  };
}

/// Historical time windows supported on the Trends screen.
enum TrendWindow {
  h24('24', '24 hores'),
  d7('168', '7 dies'),
  d30('720', '30 dies');

  const TrendWindow(this.apiValue, this.label);

  /// Hours passed to FastAPI `/telemetry/{user_id}/history?hours=...`.
  final String apiValue;
  final String label;

  int get hours => int.parse(apiValue);
}
