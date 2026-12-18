import '../../../dashboard/domain/enums/health_enums.dart';
import '../models/user_profile_model.dart';

/// In-memory mock data source for user profile, consent, and caregivers.
class ProfileMockDataSource {
  UserProfileModel _profile = const UserProfileModel(
    id: 'user-demo-01',
    displayName: 'María López',
    profileType: UserProfileType.elderly,
    sharingEnabled: true,
    caregivers: [
      CaregiverContactModel(
        id: 'cg-1',
        name: 'Carlos López',
        relation: 'Hijo',
        phoneOrEmail: '+34 612 345 678',
        receiveAmberAlerts: true,
        receiveRedAlerts: true,
      ),
      CaregiverContactModel(
        id: 'cg-2',
        name: 'Centro de Salud Cap Nord',
        relation: 'Enfermería',
        phoneOrEmail: 'seguimiento@capnord.cat',
        receiveAmberAlerts: false,
        receiveRedAlerts: true,
      ),
    ],
  );

  Future<UserProfileModel> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 90));
    return _profile;
  }

  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    _profile = profile;
    return _profile;
  }
}
