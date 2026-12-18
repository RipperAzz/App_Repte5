import '../../data/models/user_profile_model.dart';

/// Contract for loading and updating user profile, consent, and caregivers.
abstract interface class ProfileRepository {
  Future<UserProfileModel> fetchProfile();

  Future<UserProfileModel> updateProfile(UserProfileModel profile);
}
