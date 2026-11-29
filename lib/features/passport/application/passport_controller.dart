import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../data/passport_repository.dart';
import '../domain/passport_stats.dart';

/// Live passport stats derived from arcade state + auth.
class PassportController extends Notifier<PassportStats> {
  @override
  PassportStats build() {
    final arcade = ref.watch(arcadeStateControllerProvider);
    final auth = ref.watch(authControllerProvider);
    return ref.read(passportRepositoryProvider).buildStats(arcade, auth);
  }
}

final passportControllerProvider =
    NotifierProvider<PassportController, PassportStats>(PassportController.new);
