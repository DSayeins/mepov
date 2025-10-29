import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardController _controller;

  DashboardBloc(this._controller) : super(DashboardInitial()) {
    on<DashboardInitHimself>((event, emit) async {
      try {} on CustomException catch (e) {
        emit(DashboardExceptionCatch(e.message));
      }
    });
  }
}
