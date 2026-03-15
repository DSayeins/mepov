import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/launch/controller/launch_controller.dart';

part 'launch_event.dart';
part 'launch_state.dart';

// ─────────────────────────────────────────────
//  LAUNCH BLOC
//  Gestion du démarrage de l'application
// ─────────────────────────────────────────────

class LaunchBloc extends Bloc<LaunchEvent, LaunchState> {
  final LaunchController _controller;

  LaunchBloc(this._controller) : super(const LaunchInitial()) {
    on<LaunchInit>(_onInit);
  }

  Future<void> _onInit(LaunchInit event, Emitter<LaunchState> emit) async {
    debugPrint('╔═════════════════════════════════════════════');
    debugPrint('║  LaunchBloc._onInit()');
    debugPrint('╠═════════════════════════════════════════════');
    debugPrint('║  [1] Émission état LaunchLoading...');

    try {
      emit(const LaunchLoading());
      debugPrint('║  [1] ✓ État LaunchLoading émis');

      debugPrint('║  [2] Appel controller.initAndGetSession()...');
      final user = await _controller.initAndGetSession();

      if (user != null) {
        debugPrint('║  [3] ✓ Session trouvée → ${user.username} (${user.role})');
        debugPrint('║  [4] Émission état LaunchSession');
        emit(LaunchSession(user));
      } else {
        debugPrint('║  [3] ❌ Aucune session active');
        debugPrint('║  [4] Émission état LaunchSuccess');
        emit(const LaunchSuccess());
      }

      debugPrint('╚═════════════════════════════════════════════');
    } catch (e, stackTrace) {
      debugPrint('║  [ERREUR] ${_extractMessage(e)}');
      debugPrint('║  Stack trace:');
      debugPrint('║  $stackTrace');
      debugPrint('╚═════════════════════════════════════════════');
      emit(LaunchFailure(_extractMessage(e)));
    }
  }

  String _extractMessage(dynamic exception) {
    if (exception is CustomException) {
      return exception.message;
    }

    return 'Une erreur est survenue lors du démarrage';
  }
}
