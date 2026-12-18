import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_cache.dart';
import '../../data/datasources/auth_remote_ds.dart';
import '../../data/models/auth_models.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(apiClientProvider));
});

/// Default mock user returned when `USE_MOCK_API=true`.
final _defaultMockSession = AuthSessionModel(
  accessToken: 'mock-eurecat-token',
  user: BackendUserModel(
    id: 1,
    email: 'elena@eurecat.cat',
    name: 'Elena Puig',
    dni: '12345678A',
    birthDate: DateTime(1995, 9, 12),
    age: 31,
    diseases: const ['Asma', 'Al·lèrgies respiratòries'],
    sports: const [],
  ),
);

class AuthNotifier extends AsyncNotifier<AuthSessionModel?> {
  @override
  Future<AuthSessionModel?> build() async {
    final config = ref.watch(appConfigProvider);
    final cache = ref.watch(localCacheProvider);

    if (config.useMockApi) {
      final cachedJson = await cache.loadAuthSessionJson();
      if (cachedJson != null) {
        final session = AuthSessionModel.fromJson(cachedJson);
        ref.read(authTokenProvider.notifier).setToken(session.accessToken);
        return session;
      }
      ref
          .read(authTokenProvider.notifier)
          .setToken(_defaultMockSession.accessToken);
      return _defaultMockSession;
    }

    final cachedJson = await cache.loadAuthSessionJson();
    if (cachedJson == null) {
      return null;
    }

    final restored = AuthSessionModel.fromJson(cachedJson);
    ref.read(authTokenProvider.notifier).setToken(restored.accessToken);

    try {
      final freshUser = await ref
          .read(authRemoteDataSourceProvider)
          .fetchUser(restored.user.id);
      final updated = restored.copyWith(user: freshUser);
      await cache.saveAuthSessionJson(updated.toJson());
      return updated;
    } catch (_) {
      return restored;
    }
  }

  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final config = ref.read(appConfigProvider);
    final cache = ref.read(localCacheProvider);

    if (rememberMe) {
      await cache.saveRememberedEmail(email);
    } else {
      await cache.saveRememberedEmail(null);
    }

    if (config.useMockApi) {
      final mockSession = _defaultMockSession.copyWith(
        user: _defaultMockSession.user.copyWith(email: email.trim().toLowerCase()),
      );
      ref.read(authTokenProvider.notifier).setToken(mockSession.accessToken);
      await cache.saveAuthSessionJson(mockSession.toJson());
      state = AsyncData(mockSession);
      return;
    }

    final session = await ref
        .read(authRemoteDataSourceProvider)
        .login(email: email, password: password);
    ref.read(authTokenProvider.notifier).setToken(session.accessToken);
    await cache.saveAuthSessionJson(session.toJson());
    state = AsyncData(session);
  }

  Future<void> register({
    required String email,
    required String password,
    required DateTime birthDate,
    String? name,
    String? dni,
  }) async {
    final config = ref.read(appConfigProvider);
    final cache = ref.read(localCacheProvider);

    if (config.useMockApi) {
      final session = AuthSessionModel(
        accessToken: 'mock-eurecat-token',
        user: BackendUserModel(
          id: 1,
          email: email.trim().toLowerCase(),
          name: (name?.trim().isNotEmpty == true) ? name!.trim() : 'Usuari Nou',
          dni: dni?.trim().toUpperCase(),
          birthDate: birthDate,
          age: DateTime.now().year - birthDate.year,
          diseases: const [],
          sports: const [],
        ),
      );
      ref.read(authTokenProvider.notifier).setToken(session.accessToken);
      await cache.saveAuthSessionJson(session.toJson());
      state = AsyncData(session);
      return;
    }

    final ds = ref.read(authRemoteDataSourceProvider);
    await ds.register(
      email: email,
      password: password,
      birthDate: birthDate,
      name: name,
      dni: dni,
    );
    final session = await ds.login(email: email, password: password);
    ref.read(authTokenProvider.notifier).setToken(session.accessToken);
    await cache.saveAuthSessionJson(session.toJson());
    state = AsyncData(session);
  }

  Future<void> updateUserProfile({
    String? name,
    String? email,
    String? dni,
    DateTime? birthDate,
    List<String>? diseases,
    List<String>? sports,
  }) async {
    final current = state.value;
    if (current == null) return;

    final config = ref.read(appConfigProvider);
    final cache = ref.read(localCacheProvider);

    final optimisticUser = current.user.copyWith(
      name: name ?? current.user.name,
      email: email ?? current.user.email,
      dni: dni ?? current.user.dni,
      birthDate: birthDate ?? current.user.birthDate,
      diseases: diseases ?? current.user.diseases,
      sports: sports ?? current.user.sports,
    );
    final optimisticSession = current.copyWith(user: optimisticUser);
    state = AsyncData(optimisticSession);

    if (config.useMockApi) {
      await cache.saveAuthSessionJson(optimisticSession.toJson());
      return;
    }

    try {
      final savedUser = await ref
          .read(authRemoteDataSourceProvider)
          .updateUser(
            userId: current.user.id,
            name: name,
            email: email,
            dni: dni,
            birthDate: birthDate,
            diseases: diseases,
            sports: sports,
          );
      final updatedSession = current.copyWith(user: savedUser);
      await cache.saveAuthSessionJson(updatedSession.toJson());
      state = AsyncData(updatedSession);
    } catch (e) {
      state = AsyncData(current);
      rethrow;
    }
  }

  Future<void> linkChild(int childId) async {
    final current = state.value;
    if (current == null) return;
    final config = ref.read(appConfigProvider);
    final cache = ref.read(localCacheProvider);
    if (config.useMockApi) return;

    final ds = ref.read(authRemoteDataSourceProvider);
    await ds.linkChild(parentId: current.user.id, childId: childId);
    final fresh = await ds.fetchUser(current.user.id);
    final updated = current.copyWith(user: fresh);
    await cache.saveAuthSessionJson(updated.toJson());
    state = AsyncData(updated);
  }

  Future<void> refreshUser() async {
    final current = state.value;
    if (current == null) return;
    final config = ref.read(appConfigProvider);
    if (config.useMockApi) return;

    final fresh = await ref
        .read(authRemoteDataSourceProvider)
        .fetchUser(current.user.id);
    final updated = current.copyWith(user: fresh);
    await ref.read(localCacheProvider).saveAuthSessionJson(updated.toJson());
    state = AsyncData(updated);
  }

  Future<void> logout() async {
    ref.read(authTokenProvider.notifier).setToken('');
    await ref.read(localCacheProvider).clearAuthSession();
    await ref.read(localCacheProvider).clearDashboardSnapshot();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthSessionModel?>(
  AuthNotifier.new,
);
