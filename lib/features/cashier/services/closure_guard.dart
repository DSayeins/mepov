import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mepov/features/cashier/domain/usecases/get_pending_closure.dart';

/// Signale qu'une caisse contient des opérations d'un jour précédent : tant qu'elle n'est pas clôturée,
/// le routeur renvoie tout utilisateur à l'écran de clôture. Vérifie aussi au passage de minuit,
/// l'application pouvant rester ouverte d'un jour à l'autre.
class ClosureGuard extends ChangeNotifier {
  ClosureGuard(this._getPendingClosure, {DateTime Function() clock = DateTime.now}) : _clock = clock;

  final GetPendingClosure _getPendingClosure;
  final DateTime Function() _clock;

  static const _tick = Duration(minutes: 1);

  Timer? _timer;
  DateTime? _day;
  bool _pending = false;

  // Dernière vérification en échec : retentée au tick suivant, sans attendre le changement de jour.
  bool _failed = false;

  bool get pending => _pending;

  /// Relit l'état de la caisse ; un échec laisse [pending] inchangé. Ne notifie que si [pending] change.
  Future<void> refresh() async {
    final result = await _getPendingClosure();
    _failed = result.isLeft();
    result.fold((failure) => debugPrint('[ClosureGuard] Vérification de la clôture échouée : ${failure.message}'), (
      pending,
    ) {
      if (pending == _pending) return;
      _pending = pending;
      notifyListeners();
    });
  }

  /// Vérifie immédiatement, puis chaque minute relance la vérification quand le jour a changé ou que la
  /// précédente a échoué.
  void start() {
    _timer?.cancel();
    _day = _dayOf(_clock());
    unawaited(refresh());
    _timer = Timer.periodic(_tick, (_) {
      final today = _dayOf(_clock());
      if (today == _day && !_failed) return;
      _day = today;
      unawaited(refresh());
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  static DateTime _dayOf(DateTime time) => DateTime(time.year, time.month, time.day);
}
