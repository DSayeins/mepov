import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/credit/domain/usecases/export_credits.dart';
import 'package:mepov/features/credit/domain/usecases/get_credits.dart';

part 'credit_event.dart';
part 'credit_state.dart';

class CreditBloc extends Bloc<CreditEvent, CreditState> {
  CreditBloc({
    required GetCredits getCredits,
    required ExportCredits exportCredits,
  })  : _getCredits    = getCredits,
        _exportCredits = exportCredits,
        super(CreditInitial()) {
    on<LoadCreditsRequested>(_onLoad);
    on<ExportCreditsRequested>(_onExport);
  }

  final GetCredits    _getCredits;
  final ExportCredits _exportCredits;

  Future<void> _onLoad(
    LoadCreditsRequested event,
    Emitter<CreditState> emit,
  ) async {
    emit(CreditLoading());
    final result = await _getCredits();
    result.fold(
      (failure) => emit(CreditFailure(failure.message)),
      (clients) => emit(CreditLoaded(clients)),
    );
  }

  Future<void> _onExport(
    ExportCreditsRequested event,
    Emitter<CreditState> emit,
  ) async {
    final result = await _exportCredits(event.client);
    result.fold(
      (failure) => emit(CreditFailure(failure.message)),
      (path)    => emit(CreditExported(path)),
    );
  }
}
