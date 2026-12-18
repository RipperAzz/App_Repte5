import '../../../dashboard/data/models/biometric_reading_model.dart';
import '../../../dashboard/domain/enums/health_enums.dart';

/// Contract for querying historical biometric readings across time windows.
abstract interface class TrendsRepository {
  Future<List<BiometricReadingModel>> fetchHistory(TrendWindow window);
}
