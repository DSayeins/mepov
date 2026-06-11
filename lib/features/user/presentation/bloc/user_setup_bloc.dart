import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/domain/usecases/create_user.dart';

part 'user_setup_event.dart';
part 'user_setup_state.dart';

class UserSetupBloc extends Bloc<UserSetupEvent, UserSetupState> {
  UserSetupBloc({required CreateUser createUser})
      : _createUser = createUser,
        super(UserSetupInitial()) {
    on<UserSetupSubmitted>(_onSubmitted);
  }

  final CreateUser _createUser;

  Future<void> _onSubmitted(UserSetupSubmitted event, Emitter<UserSetupState> emit) async {
    emit(UserSetupLoading());
    final result = await _createUser(event.name, event.pin, UserRole.admin);
    result.fold(
      (failure) => emit(UserSetupFailure(failure.message)),
      (_) => emit(UserSetupSuccess()),
    );
  }
}
