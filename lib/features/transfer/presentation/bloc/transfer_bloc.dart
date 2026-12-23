import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mepov/features/transfer/domain/usecases/get_pending_transfers.dart';
import 'package:mepov/features/transfer/domain/usecases/get_transfer_history.dart';
import 'package:mepov/features/transfer/domain/usecases/send_transfer.dart';

part 'transfer_event.dart';
part 'transfer_state.dart';

class TransferBloc extends Bloc<TransferEvent, TransferState> {
  TransferBloc({
    required GetPendingTransfers getPendingTransfers,
    required SendTransfer sendTransfer,
    required GetTransferHistory getTransferHistory,
    required ShopService shopService,
    required TransferWorker transferWorker,
    required ActivityLogService activityLogService,
  })  : _getPending = getPendingTransfers,
        _activityLogService = activityLogService,
        _send = sendTransfer,
        _getHistory = getTransferHistory,
        _shopService = shopService,
        super(TransferInitial()) {
    on<LoadPendingRequested>(_onLoadPending);
    on<SendTransferRequested>(_onSend);
    on<LoadHistoryRequested>(_onLoadHistory);

    _pendingSub = transferWorker.onPendingReceived.listen((_) {
      // Seulement si les transferts reçus sont affichés : sinon ils remplaceraient les envoyés.
      if (_showsPending) add(const LoadPendingRequested());
    });
  }

  /// Dernière liste demandée : reçus (vrai) ou envoyés.
  bool _showsPending = false;

  late final StreamSubscription<void> _pendingSub;

  @override
  Future<void> close() {
    _pendingSub.cancel();
    return super.close();
  }

  final GetPendingTransfers _getPending;
  final SendTransfer _send;
  final GetTransferHistory _getHistory;
  final ShopService _shopService;
  final ActivityLogService _activityLogService;

  Future<void> _onLoadPending(LoadPendingRequested event, Emitter<TransferState> emit) async {
    _showsPending = true;
    emit(TransferLoading());
    final shop = _shopService.shopName ?? '';
    final result = await _getPending(shop);
    result.fold(
      (f) => emit(TransferFailure(f.message)),
      (transfers) => emit(PendingLoaded(transfers)),
    );
  }

  Future<void> _onSend(SendTransferRequested event, Emitter<TransferState> emit) async {
    emit(TransferLoading());
    final result = await _send(
      toShop: event.toShop,
      productName: event.productName,
      quantity: event.quantity,
    );
    if (result.isLeft()) {
      result.fold((f) => emit(TransferFailure(f.message)), (_) {});
      return;
    }
    _activityLogService.log(
      ActivityAction.transferSent,
      details: '${event.productName} × ${event.quantity} → ${event.toShop.name}',
    );
    result.fold((_) {}, (queued) => emit(TransferSent(queued: queued)));
  }

  Future<void> _onLoadHistory(LoadHistoryRequested event, Emitter<TransferState> emit) async {
    _showsPending = false;
    emit(TransferLoading());
    final result = await _getHistory();
    result.fold(
      (f) => emit(TransferFailure(f.message)),
      (transfers) => emit(HistoryLoaded(transfers)),
    );
  }
}
