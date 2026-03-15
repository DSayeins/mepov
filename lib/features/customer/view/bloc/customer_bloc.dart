import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/controller/customer_controller.dart';

part 'customer_event.dart';
part 'customer_state.dart';

// ─────────────────────────────────────────────
//  CUSTOMER BLOC
//  Gestion des clients optimisée avec cache
// ─────────────────────────────────────────────

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerController _controller;

  // Cache local
  List<Customer> _customers = [];
  String _searchQuery = '';

  CustomerBloc(this._controller) : super(const CustomerInitial()) {
    on<CustomerInit>(_onInit);
    on<CustomerLoadCustomers>(_onLoadCustomers);
    on<CustomerSearch>(_onSearch);
    on<CustomerCreate>(_onCreate);
    on<CustomerUpdate>(_onUpdate);
    on<CustomerDelete>(_onDelete);
    on<CustomerRefresh>(_onRefresh);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(CustomerInit event, Emitter<CustomerState> emit) async {
    await _loadCustomers(emit);
  }

  Future<void> _onLoadCustomers(CustomerLoadCustomers event, Emitter<CustomerState> emit) async {
    await _loadCustomers(emit);
  }

  Future<void> _loadCustomers(Emitter<CustomerState> emit) async {
    try {
      emit(const CustomerLoading());

      _customers = await _controller.getAll();
      _searchQuery = '';

      emit(CustomerLoaded(customers: _customers));
    } catch (e) {
      emit(CustomerError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RECHERCHE
  // ───────────────────────────────────────────

  Future<void> _onSearch(CustomerSearch event, Emitter<CustomerState> emit) async {
    try {
      _searchQuery = event.query.trim();

      if (_searchQuery.isEmpty) {
        emit(CustomerLoaded(customers: _customers));
        return;
      }

      final results = await _controller.searchByName(_searchQuery);
      emit(CustomerLoaded(customers: results));
    } catch (e) {
      emit(CustomerError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  CRUD OPÉRATIONS
  // ───────────────────────────────────────────

  Future<void> _onCreate(CustomerCreate event, Emitter<CustomerState> emit) async {
    try {
      emit(const CustomerProcessing());

      // Validation
      final errors = _controller.validate(event.customer);
      if (errors.isNotEmpty) {
        emit(CustomerError(errors.join(', ')));
        return;
      }

      await _controller.store(event.customer);

      // Recharger les données
      await _loadCustomers(emit);

      emit(const CustomerCreated());
    } catch (e) {
      emit(CustomerError(_extractMessage(e)));
    }
  }

  Future<void> _onUpdate(CustomerUpdate event, Emitter<CustomerState> emit) async {
    try {
      emit(const CustomerProcessing());

      // Validation
      final errors = _controller.validate(event.customer);
      if (errors.isNotEmpty) {
        emit(CustomerError(errors.join(', ')));
        return;
      }

      await _controller.update(event.customer);

      // Recharger les données
      await _loadCustomers(emit);

      emit(const CustomerUpdated());
    } catch (e) {
      emit(CustomerError(_extractMessage(e)));
    }
  }

  Future<void> _onDelete(CustomerDelete event, Emitter<CustomerState> emit) async {
    try {
      emit(const CustomerProcessing());

      await _controller.delete(event.id);

      // Recharger les données
      await _loadCustomers(emit);

      emit(const CustomerDeleted());
    } catch (e) {
      emit(CustomerError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(CustomerRefresh event, Emitter<CustomerState> emit) async {
    await _loadCustomers(emit);
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  String _extractMessage(dynamic exception) {
    if (exception is Exception) {
      return exception.toString().replaceFirst('Exception: ', '');
    }
    return 'Une erreur est survenue';
  }

  /// Helper : retourne tous les clients
  List<Customer> get customers => _customers;

  /// Helper : retourne la requête de recherche actuelle
  String get searchQuery => _searchQuery;

  /// Helper : vérifie si des données sont chargées
  bool get hasData => _customers.isNotEmpty;

  /// Helper : retourne le nombre total de clients
  int get customersCount => _customers.length;
}
