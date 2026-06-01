import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/repositories/session_repository.dart';

final sessionControllerProvider = StateNotifierProvider<SessionController, AsyncValue<String?>>((ref) {
  return SessionController(ref);
});

class SessionController extends StateNotifier<AsyncValue<String?>> {
  final Ref _ref;

  SessionController(this._ref) : super(const AsyncValue.data(null));

  Future<void> createSession({
    required String rideName,
    required String rideType,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(authServiceProvider).currentUser;
      if (user == null) throw Exception('User not authenticated');

      final sessionId = await _ref.read(sessionRepositoryProvider).createSession(
            rideName: rideName,
            rideType: rideType,
            userId: user.uid,
          );
      
      state = AsyncValue.data(sessionId);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> joinSession({required String sessionCode}) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(authServiceProvider).currentUser;
      if (user == null) throw Exception('User not authenticated');

      final sessionId = await _ref.read(sessionRepositoryProvider).joinSession(
            sessionCode: sessionCode,
            userId: user.uid,
          );
      state = AsyncValue.data(sessionId);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
