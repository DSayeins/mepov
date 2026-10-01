import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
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
  })  : _getPromotions = getPromotions,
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
    result.fold(
      (f) => emit(PromotionFailure(f.message)),
      (_) => add(const LoadPromotionsRequested()),
    );
  }

  Future<void> _onDelete(DeletePromotionRequested event, Emitter<PromotionState> emit) async {
    final result = await _deletePromotion(event.id);
    result.fold(
      (f) => emit(PromotionFailure(f.message)),
      (_) => add(const LoadPromotionsRequested()),
    );
  }
}
