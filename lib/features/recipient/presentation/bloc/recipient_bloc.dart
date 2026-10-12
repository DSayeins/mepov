import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/recipient/domain/models/recipient.dart';
import 'package:mepov/features/recipient/domain/usecases/create_recipient.dart';
import 'package:mepov/features/recipient/domain/usecases/delete_recipient.dart';
import 'package:mepov/features/recipient/domain/usecases/get_recipients.dart';

part 'recipient_event.dart';
part 'recipient_state.dart';

class RecipientBloc extends Bloc<RecipientEvent, RecipientState> {
  RecipientBloc({
    required GetRecipients getRecipients,
    required CreateRecipient createRecipient,
    required DeleteRecipient deleteRecipient,
    required ActivityLogService activityLogService,
  })  : _getRecipients = getRecipients,
        _createRecipient = createRecipient,
        _deleteRecipient = deleteRecipient,
        _activityLogService = activityLogService,
        super(const RecipientInitial()) {
    on<LoadRecipientsRequested>(_onLoad);
    on<CreateRecipientRequested>(_onCreate);
    on<DeleteRecipientRequested>(_onDelete);
  }

  final GetRecipients _getRecipients;
  final CreateRecipient _createRecipient;
  final DeleteRecipient _deleteRecipient;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadRecipientsRequested event, Emitter<RecipientState> emit) async {
    emit(const RecipientLoading());
    final result = await _getRecipients();
    result.fold(
      (f) => emit(RecipientFailure(f.message)),
      (recipients) => emit(RecipientLoaded(recipients)),
    );
  }

  Future<void> _onCreate(CreateRecipientRequested event, Emitter<RecipientState> emit) async {
    final result = await _createRecipient(event.name);
    result.fold((f) => emit(RecipientFailure(f.message)), (_) {
      _activityLogService.log(ActivityAction.recipientCreated, details: event.name);
      add(const LoadRecipientsRequested());
    });
  }

  Future<void> _onDelete(DeleteRecipientRequested event, Emitter<RecipientState> emit) async {
    // Nom relevé avant la suppression, pour le journal.
    final current = state;
    final name = current is RecipientLoaded ? current.recipients.where((r) => r.id == event.id).firstOrNull?.name : null;

    final result = await _deleteRecipient(event.id);
    result.fold((f) => emit(RecipientFailure(f.message)), (_) {
      _activityLogService.log(ActivityAction.recipientDeleted, details: name);
      add(const LoadRecipientsRequested());
    });
  }
}
