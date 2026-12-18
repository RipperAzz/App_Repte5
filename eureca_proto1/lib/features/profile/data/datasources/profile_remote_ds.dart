import '../../../../core/network/api_client.dart';
import '../models/user_profile_model.dart';

/// Remote data source for user profile and caregiver permissions.
class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<UserProfileModel> fetchProfile() async {
    final json = await _apiClient.getJson('/profile');
    return UserProfileModel.fromJson(json);
  }

  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    final json = await _apiClient.putJson('/profile', body: profile.toJson());
    return UserProfileModel.fromJson(json);
  }
}
