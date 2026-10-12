import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/movement/domain/usecases/create_movement.dart';
import 'package:mepov/features/movement/domain/usecases/export_movements.dart';
import 'package:mepov/features/movement/domain/usecases/get_movements_by_product.dart';
import 'package:mepov/features/movement/domain/usecases/update_movement.dart';

part 'movement_event.dart';
part 'movement_state.dart';

class MovementBloc extends Bloc<MovementEvent, MovementState> {
  MovementBloc({
    required GetMovementsByProduct getMovementsByProduct,
    required CreateMovement createMovement,
    required UpdateMovement updateMovement,
    required ExportMovements exportMovements,
    required ActivityLogService activityLogService,
  }) : _getMovementsByProduct = getMovementsByProduct,
       _activityLogService = activityLogService,
       _createMovement = createMovement,
       _updateMovement = updateMovement,
       _exportMovements = exportMovements,
       super(MovementInitial()) {
    on<LoadMovementsRequested>(_onLoad);
    on<CreateMovementRequested>(_onCreate);
    on<UpdateMovementRequested>(_onUpdate);
    on<ExportMovementsRequested>(_onExport);
  }

  final GetMovementsByProduct _getMovementsByProduct;
  final CreateMovement _createMovement;
  final UpdateMovement _updateMovement;
  final ExportMovements _exportMovements;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadMovementsRequested event, Emitter<MovementState> emit) async {
    emit(MovementLoading());
    final result = await _getMovementsByProduct(event.productId);
    result.fold((failure) => emit(MovementFailure(failure.message)), (movements) => emit(MovementLoaded(movements)));
  }

  Future<void> _onCreate(CreateMovementRequested event, Emitter<MovementState> emit) async {
    emit(MovementProcessing());
    final result = await _createMovement(event.movement);
    result.fold((failure) => emit(MovementFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.movementCreated, details: _describe(event.movement));
      add(LoadMovementsRequested(event.movement.productId));
    });
  }

  Future<void> _onUpdate(UpdateMovementRequested event, Emitter<MovementState> emit) async {
    emit(MovementProcessing());
    final result = await _updateMovement(event.movement);
    result.fold((failure) => emit(MovementFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.movementUpdated, details: _describe(event.movement));
      add(LoadMovementsRequested(event.movement.productId));
    });
  }

  /// « Entrée · 10 · Réception fournisseur » pour le journal.
  static String _describe(Movement m) => [m.type.label, '${m.quantity}', ?m.reason].join(' · ');

  Future<void> _onExport(ExportMovementsRequested event, Emitter<MovementState> emit) async {
    emit(MovementExporting(event.movements));
    final result = await _exportMovements(event.productName, event.movements);
    result.fold(
      (failure) => emit(MovementFailure(failure.message)),
      (_) => emit(MovementExported(event.movements)),
    );
  }
}
