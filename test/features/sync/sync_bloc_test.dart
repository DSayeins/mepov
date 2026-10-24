import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_result.dart';
import 'package:mepov/features/sync/domain/usecases/sync_data.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockSyncData extends Mock implements SyncData {}

void main() {
  late _MockSyncData syncData;

  setUp(() => syncData = _MockSyncData());

  blocTest<SyncBloc, SyncState>(
    'serveur qui refuse : échec affiché avec le message du problème, pas de succès',
    build: () => SyncBloc(syncData: syncData),
    setUp: () => when(() => syncData()).thenAnswer(
      (_) async => const Right(SyncResult(synced: 0, failed: 1, pending: 0, issue: SyncNoShop())),
    ),
    act: (bloc) => bloc.add(const SyncRequested()),
    wait: const Duration(seconds: 4),
    expect: () => [SyncInProgress(), SyncFailure(const SyncNoShop().message), SyncInitial()],
  );

  blocTest<SyncBloc, SyncState>(
    'serveur non atteint : échec affiché avec la raison, pas de succès',
    build: () => SyncBloc(syncData: syncData),
    setUp: () => when(() => syncData()).thenAnswer(
      (_) async => const Right(SyncResult(synced: 0, failed: 0, pending: 1, unreachable: SyncUnreachable.noServer)),
    ),
    act: (bloc) => bloc.add(const SyncRequested()),
    wait: const Duration(seconds: 4),
    expect: () => [SyncInProgress(), SyncFailure(SyncUnreachable.noServer.message), SyncInitial()],
  );

  blocTest<SyncBloc, SyncState>(
    'synchronisation réussie',
    build: () => SyncBloc(syncData: syncData),
    setUp: () => when(() => syncData()).thenAnswer((_) async => const Right(SyncResult(synced: 1, failed: 0, pending: 0))),
    act: (bloc) => bloc.add(const SyncRequested()),
    wait: const Duration(seconds: 4),
    expect: () => [SyncInProgress(), const SyncSuccess(SyncResult(synced: 1, failed: 0, pending: 0)), SyncInitial()],
  );
}
