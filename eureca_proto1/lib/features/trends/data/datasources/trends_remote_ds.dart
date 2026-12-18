import '../../../../core/network/api_client.dart';
import '../../../dashboard/data/models/biometric_reading_model.dart';
import '../../../dashboard/domain/enums/health_enums.dart';

/// Remote data source fetching historical readings from FastAPI `/api/v1/telemetry/{user_id}/history`.
class TrendsRemoteDataSource {
  const TrendsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<BiometricReadingModel>> fetchHistory(
    int userId,
    TrendWindow window,
  ) async {
    final items = await _apiClient.getJsonList(
      '/telemetry/$userId/history',
      queryParameters: {'hours': window.hours},
    );
    return items.map(BiometricReadingModel.fromJson).toList();
  }
}
