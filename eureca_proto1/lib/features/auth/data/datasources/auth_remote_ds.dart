import '../../../../core/network/api_client.dart';
import '../models/auth_models.dart';

/// Remote data source communicating with FastAPI `/api/v1/users/*`.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    final json = await _apiClient.postJson(
      '/users/login',
      body: {'email': email.trim().toLowerCase(), 'password': password},
    );
    final session = AuthSessionModel.fromJson(json);
    final fullUser = await fetchUser(session.user.id);
    return session.copyWith(user: fullUser);
  }

  Future<BackendUserModel> register({
    required String email,
    required String password,
    required DateTime birthDate,
    String? name,
    String? dni,
  }) async {
    final body = <String, dynamic>{
      'email': email.trim().toLowerCase(),
      'password': password,
      'birth_date': _isoDate(birthDate),
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (dni != null && dni.trim().isNotEmpty) 'dni': dni.trim().toUpperCase(),
    };
    final json = await _apiClient.postJson('/users/register', body: body);
    return BackendUserModel.fromJson(json);
  }

  Future<BackendUserModel> fetchUser(int userId) async {
    final json = await _apiClient.getJson('/users/$userId');
    return BackendUserModel.fromJson(json);
  }

  Future<BackendUserModel> updateUser({
    required int userId,
    String? name,
    String? email,
    String? dni,
    DateTime? birthDate,
    List<String>? diseases,
    List<String>? sports,
  }) async {
    final body = <String, dynamic>{
      'name': ?name,
      'email': ?email,
      'dni': ?dni,
      if (birthDate != null) 'birth_date': _isoDate(birthDate),
      'diseases': ?diseases,
      'sports': ?sports,
    };
    final json = await _apiClient.patchJson('/users/$userId', body: body);
    return BackendUserModel.fromJson(json);
  }

  Future<void> linkChild({
    required int parentId,
    required int childId,
  }) async {
    await _apiClient.postJson('/users/$parentId/children/$childId');
  }

  static String _isoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
