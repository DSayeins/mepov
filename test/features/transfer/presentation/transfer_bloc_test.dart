import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mepov/features/transfer/domain/usecases/get_pending_transfers.dart';
import 'package:mepov/features/transfer/domain/usecases/get_transfer_history.dart';
import 'package:mepov/features/transfer/domain/usecases/send_transfer.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPending extends Mock implements GetPendingTransfers {}

class _MockGetHistory extends Mock implements GetTransferHistory {}

class _MockSendTransfer extends Mock implements SendTransfer {}

class _MockShopService extends Mock implements ShopService {}

class _MockWorker extends Mock implements TransferWorker {}

class _MockActivityLog extends Mock implements ActivityLogService {}

void main() {
  late StreamController<void> received;
  late _MockGetPending getPending;
  late _MockGetHistory getHistory;

  setUp(() {
    received = StreamController<void>.broadcast();
    getPending = _MockGetPending();
    getHistory = _MockGetHistory();
    when(() => getPending(any())).thenAnswer((_) async => const Right([]));
    when(() => getHistory()).thenAnswer((_) async => const Right([]));
  });

  tearDown(() => received.close());

  TransferBloc build() {
    final shopService = _MockShopService();
    when(() => shopService.shopName).thenReturn('Centre');
    final worker = _MockWorker();
    when(() => worker.onPendingReceived).thenAnswer((_) => received.stream);
    return TransferBloc(
      getPendingTransfers: getPending,
      sendTransfer: _MockSendTransfer(),
      getTransferHistory: getHistory,
      shopService: shopService,
      transferWorker: worker,
      activityLogService: _MockActivityLog(),
    );
  }

  Future<void> receive() async {
    await pumpEventQueue();
    received.add(null);
    await pumpEventQueue();
  }

  blocTest<TransferBloc, TransferState>(
    'transfert reçu pendant l\'affichage des envoyés : la liste des envoyés reste',
    build: build,
    act: (bloc) async {
      bloc.add(const LoadHistoryRequested());
      await receive();
    },
    expect: () => [TransferLoading(), const HistoryLoaded([])],
  );

  blocTest<TransferBloc, TransferState>(
    'transfert reçu pendant l\'affichage des reçus : la liste est rechargée',
    build: build,
    act: (bloc) async {
      bloc.add(const LoadPendingRequested());
      await receive();
    },
    expect: () => [TransferLoading(), const PendingLoaded([]), TransferLoading(), const PendingLoaded([])],
  );
}
