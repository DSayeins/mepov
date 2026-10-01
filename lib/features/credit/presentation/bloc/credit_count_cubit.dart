import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/credit/data/datasource/credit_local_datasource.dart';

class CreditCountCubit extends Cubit<int> {
  CreditCountCubit(this._datasource) : super(0);

  final CreditLocalDatasource _datasource;

  Future<void> load() async {
    final count = await _datasource.countDeferred();
    emit(count);
  }
}
