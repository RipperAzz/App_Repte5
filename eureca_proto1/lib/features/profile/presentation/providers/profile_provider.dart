import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../dashboard/domain/enums/health_enums.dart';
import '../../data/datasources/profile_mock_ds.dart';
import '../../data/datasources/profile_remote_ds.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((
  ref,
) {
  return ProfileRemoteDataSource(ref.watch(apiClientProvider));
});

final profileMockDataSourceProvider = Provider<ProfileMockDataSource>((ref) {
  return ProfileMockDataSource();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    config: ref.watch(appConfigProvider),
    remoteDataSource: ref.watch(profileRemoteDataSourceProvider),
    mockDataSource: ref.watch(profileMockDataSourceProvider),
  );
});

class ProfileNotifier extends AsyncNotifier<UserProfileModel> {
  @override
  Future<UserProfileModel> build() {
    return ref.watch(profileRepositoryProvider).fetchProfile();
  }

  Future<void> selectProfileType(UserProfileType type) async {
    final current = state.value;
    if (current == null) return;
    await _save(current.copyWith(profileType: type));
  }

  Future<void> setSharingEnabled(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await _save(current.copyWith(sharingEnabled: enabled));
  }

  Future<void> updateCaregiverAlerts({
    required String caregiverId,
    bool? receiveAmberAlerts,
    bool? receiveRedAlerts,
  }) async {
    final current = state.value;
    if (current == null) return;
    final updatedCaregivers = current.caregivers.map((cg) {
      if (cg.id != caregiverId) return cg;
      return cg.copyWith(
        receiveAmberAlerts: receiveAmberAlerts ?? cg.receiveAmberAlerts,
        receiveRedAlerts: receiveRedAlerts ?? cg.receiveRedAlerts,
      );
    }).toList();
    await _save(current.copyWith(caregivers: updatedCaregivers));
  }

  Future<void> addCaregiver({
    required String name,
    required String relation,
    required String phoneOrEmail,
  }) async {
    final current = state.value;
    if (current == null) return;
    final newCaregiver = CaregiverContactModel(
      id: 'cg-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      relation: relation.trim(),
      phoneOrEmail: phoneOrEmail.trim(),
      receiveAmberAlerts: false,
      receiveRedAlerts: true,
    );
    await _save(
      current.copyWith(caregivers: [...current.caregivers, newCaregiver]),
    );
  }

  Future<void> removeCaregiver(String caregiverId) async {
    final current = state.value;
    if (current == null) return;
    await _save(
      current.copyWith(
        caregivers: current.caregivers
            .where((cg) => cg.id != caregiverId)
            .toList(),
      ),
    );
  }

  Future<void> _save(UserProfileModel next) async {
    state = AsyncData(next);
    final saved = await ref.read(profileRepositoryProvider).updateProfile(next);
    state = AsyncData(saved);
  }
}

/// Contract provider consumed by `/profile`.
final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, UserProfileModel>(
      ProfileNotifier.new,
    );
