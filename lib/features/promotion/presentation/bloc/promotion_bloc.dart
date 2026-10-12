import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/domain/usecases/create_promotion.dart';
import 'package:mepov/features/promotion/domain/usecases/delete_promotion.dart';
import 'package:mepov/features/promotion/domain/usecases/get_promotions.dart';

part 'promotion_event.dart';
part 'promotion_state.dart';

class PromotionBloc extends Bloc<PromotionEvent, PromotionState> {
  PromotionBloc({
    required GetPromotions getPromotions,
    required CreatePromotion createPromotion,
    required DeletePromotion deletePromotion,
    required ActivityLogService activityLogService,
  })  : _getPromotions = getPromotions,
        _activityLogService = activityLogService,
        _createPromotion = createPromotion,
        _deletePromotion = deletePromotion,
        super(PromotionInitial()) {
    on<LoadPromotionsRequested>(_onLoad);
    on<CreatePromotionRequested>(_onCreate);
    on<DeletePromotionRequested>(_onDelete);
  }

  final GetPromotions _getPromotions;
  final CreatePromotion _createPromotion;
  final DeletePromotion _deletePromotion;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadPromotionsRequested event, Emitter<PromotionState> emit) async {
    emit(PromotionLoading());
    final result = await _getPromotions();
    result.fold(
      (f) => emit(PromotionFailure(f.message)),
      (promotions) => emit(PromotionLoaded(promotions)),
    );
  }

  Future<void> _onCreate(CreatePromotionRequested event, Emitter<PromotionState> emit) async {
    final result = await _createPromotion(
      productIds:   event.productIds,
      productNames: event.productNames,
      type:         event.type,
      value:        event.value,
      startDate:    event.startDate,
      endDate:      event.endDate,
    );
    result.fold((f) => emit(PromotionFailure(f.message)), (_) {
      _activityLogService.log(ActivityAction.promotionCreated, details: event.productNames.join(', '));
      add(const LoadPromotionsRequested());
    });
  }

  Future<void> _onDelete(DeletePromotionRequested event, Emitter<PromotionState> emit) async {
    // Produits relevés avant la suppression, pour le journal.
    final current = state;
    final deleted = current is PromotionLoaded ? current.promotions.where((p) => p.id == event.id).firstOrNull : null;

    final result = await _deletePromotion(event.id);
    result.fold((f) => emit(PromotionFailure(f.message)), (_) {
      _activityLogService.log(ActivityAction.promotionDeleted, details: deleted?.productNames.join(', '));
      add(const LoadPromotionsRequested());
    });
  }
}
