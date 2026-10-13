import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/transfer/domain/usecases/get_transfer_destinations.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetDestinations extends Mock implements GetTransferDestinations {}

void main() {
  late _MockGetDestinations getDestinations;

  setUp(() => getDestinations = _MockGetDestinations());

  const est = Shop(id: 'b-est', name: 'Boutique Est');

  blocTest<DestinationBloc, DestinationState>(
    'charge les boutiques de destination',
    build: () => DestinationBloc(getDestinations: getDestinations),
    setUp: () => when(() => getDestinations()).thenAnswer((_) async => const Right([est])),
    act: (bloc) => bloc.add(const LoadDestinationsRequested()),
    expect: () => [const DestinationLoading(), const DestinationLoaded([est])],
  );

  blocTest<DestinationBloc, DestinationState>(
    'échec : message de l\'échec',
    build: () => DestinationBloc(getDestinations: getDestinations),
    setUp: () => when(() => getDestinations()).thenAnswer((_) async => const Left(DatabaseFailure(message: 'ko'))),
    act: (bloc) => bloc.add(const LoadDestinationsRequested()),
    expect: () => [const DestinationLoading(), const DestinationFailure('ko')],
  );
}
