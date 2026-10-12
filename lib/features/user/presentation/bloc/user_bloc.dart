import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/user/domain/usecases/create_user.dart';
import 'package:mepov/features/user/domain/usecases/delete_user.dart';
import 'package:mepov/features/user/domain/usecases/get_users.dart';
import 'package:mepov/features/user/domain/usecases/update_user.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc({
    required GetUsers getUsers,
    required CreateUser createUser,
    required UpdateUser updateUser,
    required DeleteUser deleteUser,
    required ActivityLogService activityLogService,
  }) : _getUsers = getUsers,
       _createUser = createUser,
       _updateUser = updateUser,
       _deleteUser = deleteUser,
       _activityLogService = activityLogService,
       super(UserInitial()) {
    on<LoadUsersRequested>(_onLoad);
    on<CreateUserRequested>(_onCreate);
    on<UpdateUserRequested>(_onUpdate);
    on<DeleteUserRequested>(_onDelete);
  }

  final GetUsers _getUsers;
  final CreateUser _createUser;
  final UpdateUser _updateUser;
  final DeleteUser _deleteUser;
  final ActivityLogService _activityLogService;

  List<User> _current() => switch (state) {
    UserLoaded(:final users)     => users,
    UserProcessing(:final users) => users,
    UserCreated(:final users)    => users,
    UserUpdated(:final users)    => users,
    UserDeleted(:final users)    => users,
    UserFailure(:final users)    => users ?? [],
    _                            => [],
  };

  Future<void> _onLoad(LoadUsersRequested event, Emitter<UserState> emit) async {
    emit(UserLoading());
    final result = await _getUsers();
    result.fold((failure) => emit(UserFailure(failure.message)), (users) => emit(UserLoaded(users)));
  }

  Future<void> _onCreate(CreateUserRequested event, Emitter<UserState> emit) async {
    final current = _current();
    emit(UserProcessing(current));
    final result = await _createUser(event.name, event.username, event.password, event.role);
    if (result.isLeft()) {
      result.fold((f) => emit(UserFailure(f.message, users: current)), (_) {});
      return;
    }
    _activityLogService.log(ActivityAction.userCreated, details: event.name);
    final refreshed = await _getUsers();
    refreshed.fold((f) => emit(UserFailure(f.message, users: current)), (users) => emit(UserCreated(users)));
  }

  Future<void> _onUpdate(UpdateUserRequested event, Emitter<UserState> emit) async {
    final current = _current();
    emit(UserProcessing(current));
    final result = await _updateUser(event.id, event.name, event.username, event.role, password: event.password);
    if (result.isLeft()) {
      result.fold((f) => emit(UserFailure(f.message, users: current)), (_) {});
      return;
    }
    _activityLogService.log(ActivityAction.userUpdated, details: event.name);
    final refreshed = await _getUsers();
    refreshed.fold((f) => emit(UserFailure(f.message, users: current)), (users) => emit(UserUpdated(users)));
  }

  Future<void> _onDelete(DeleteUserRequested event, Emitter<UserState> emit) async {
    final current = _current();
    // Nom relevé avant la suppression, pour le journal.
    final name = current.where((u) => u.id == event.id).firstOrNull?.name;
    emit(UserProcessing(current));
    final result = await _deleteUser(event.id);
    if (result.isLeft()) {
      result.fold((f) => emit(UserFailure(f.message, users: current)), (_) {});
      return;
    }
    _activityLogService.log(ActivityAction.userDeleted, details: name);
    final refreshed = await _getUsers();
    refreshed.fold((f) => emit(UserFailure(f.message, users: current)), (users) => emit(UserDeleted(users)));
  }
}
