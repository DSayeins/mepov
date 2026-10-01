import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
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
  })  : _getRecipients = getRecipients,
        _createRecipient = createRecipient,
        _deleteRecipient = deleteRecipient,
        super(const RecipientInitial()) {
    on<LoadRecipientsRequested>(_onLoad);
    on<CreateRecipientRequested>(_onCreate);
    on<DeleteRecipientRequested>(_onDelete);
  }

  final GetRecipients _getRecipients;
  final CreateRecipient _createRecipient;
  final DeleteRecipient _deleteRecipient;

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
    result.fold(
      (f) => emit(RecipientFailure(f.message)),
      (_) => add(const LoadRecipientsRequested()),
    );
  }

  Future<void> _onDelete(DeleteRecipientRequested event, Emitter<RecipientState> emit) async {
    final result = await _deleteRecipient(event.id);
    result.fold(
      (f) => emit(RecipientFailure(f.message)),
      (_) => add(const LoadRecipientsRequested()),
    );
  }
}
