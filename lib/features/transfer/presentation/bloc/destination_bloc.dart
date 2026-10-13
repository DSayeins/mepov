import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/transfer/domain/usecases/get_transfer_destinations.dart';

part 'destination_event.dart';
part 'destination_state.dart';

/// Boutiques vers lesquelles un transfert peut être envoyé (liste du serveur, ou cache hors ligne).
class DestinationBloc extends Bloc<DestinationEvent, DestinationState> {
  DestinationBloc({required GetTransferDestinations getDestinations})
    : _getDestinations = getDestinations,
      super(const DestinationInitial()) {
    on<LoadDestinationsRequested>(_onLoad);
  }

  final GetTransferDestinations _getDestinations;

  Future<void> _onLoad(LoadDestinationsRequested event, Emitter<DestinationState> emit) async {
    emit(const DestinationLoading());
    final result = await _getDestinations();
    result.fold((failure) => emit(DestinationFailure(failure.message)), (shops) => emit(DestinationLoaded(shops)));
  }
}
