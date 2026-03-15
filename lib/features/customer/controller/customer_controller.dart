import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/request/customer_request.dart';

// ─────────────────────────────────────────────
//  CUSTOMER CONTROLLER
//  Gestion des clients
// ─────────────────────────────────────────────

class CustomerController {
  final _customerRequest = CustomerRequest();

  // ───────────────────────────────────────────
  //  CRUD OPÉRATIONS
  // ───────────────────────────────────────────

  /// Retourne tous les clients
  Future<List<Customer>> getAll() async {
    return await _customerRequest.getAll();
  }

  /// Retourne un client par son ID
  Future<Customer?> getById(int id) async {
    try {
      return await _customerRequest.getOne(id);
    } catch (_) {
      return null;
    }
  }

  /// Retourne un client par nom et prénom
  Future<Customer?> getByName(String firstname, String lastname) async {
    final customers = await getAll();
    try {
      return customers.firstWhere(
        (c) =>
            c.firstname.toLowerCase() == firstname.toLowerCase() && c.lastname.toLowerCase() == lastname.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Ajoute un nouveau client
  Future<void> store(Customer customer) async {
    // Vérifier si le client existe déjà
    final existing = await _customerRequest.getCustomer(customer);
    if (existing != null) {
      throw CustomException(message: AppTexts.customerAlreadyExists);
    }

    // Vérifier les champs requis
    if (customer.firstname.isEmpty || customer.lastname.isEmpty) {
      throw CustomException(message: AppTexts.emptyField);
    }

    await _customerRequest.store(customer.toMap());
  }

  /// Met à jour un client existant
  Future<void> update(Customer customer) async {
    // Vérifier si un autre client a les mêmes informations
    final existing = await _customerRequest.getCustomer(customer);
    if (existing != null && existing.id != customer.id) {
      throw CustomException(message: AppTexts.customerAlreadyExists);
    }

    // Vérifier les champs requis
    if (customer.firstname.isEmpty || customer.lastname.isEmpty) {
      throw CustomException(message: AppTexts.emptyField);
    }

    await _customerRequest.update(customer.id, customer.toMap());
  }

  /// Supprime un client
  Future<void> delete(int id) async {
    // Vérifier si le client existe
    final customer = await getById(id);
    if (customer == null) {
      throw CustomException(message: AppTexts.errorNotFound);
    }

    // TODO: Vérifier si le client a des crédits en cours
    // if (await _customerHasActiveCredits(id)) {
    //   throw CustomException(message: AppTexts.customerHasCredits);
    // }

    await _customerRequest.delete(id);
  }

  // ───────────────────────────────────────────
  //  RECHERCHE ET FILTRES
  // ───────────────────────────────────────────

  /// Recherche des clients par nom ou prénom
  Future<List<Customer>> searchByName(String query) async {
    if (query.isEmpty) return await getAll();

    final customers = await getAll();
    final lowerQuery = query.toLowerCase();
    return customers
        .where((c) => c.firstname.toLowerCase().contains(lowerQuery) || c.lastname.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Recherche des clients par téléphone
  Future<List<Customer>> searchByPhone(String phone) async {
    if (phone.isEmpty) return await getAll();

    final customers = await getAll();
    return customers.where((c) => c.phone.contains(phone)).toList();
  }

  /// Recherche des clients par ville
  Future<List<Customer>> searchByCity(String city) async {
    if (city.isEmpty) return await getAll();

    final customers = await getAll();
    final lowerCity = city.toLowerCase();
    return customers.where((c) => c.city.toLowerCase().contains(lowerCity)).toList();
  }

  /// Filtre les clients par ville
  Future<List<Customer>> filterByCity(String city) async {
    final customers = await getAll();
    return customers.where((c) => c.city.toLowerCase() == city.toLowerCase()).toList();
  }

  /// Retourne les villes des clients
  Future<List<String>> getCities() async {
    final customers = await getAll();
    final cities = customers.map((c) => c.city).toSet().toList();
    cities.sort();
    return cities;
  }

  // ───────────────────────────────────────────
  //  STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le nombre total de clients
  Future<int> getCustomersCount() async {
    final customers = await getAll();
    return customers.length;
  }

  /// Retourne les clients par ville
  Future<Map<String, int>> getCustomersByCity() async {
    final customers = await getAll();
    final byCity = <String, int>{};

    for (final customer in customers) {
      byCity[customer.city] = (byCity[customer.city] ?? 0) + 1;
    }

    return byCity;
  }

  // ───────────────────────────────────────────
  //  VALIDATION
  // ───────────────────────────────────────────

  /// Vérifie si un client est valide
  bool isValid(Customer customer) {
    return customer.firstname.isNotEmpty && customer.lastname.isNotEmpty && customer.phone.isNotEmpty;
  }

  /// Valide et retourne les erreurs
  List<String> validate(Customer customer) {
    final errors = <String>[];

    if (customer.firstname.isEmpty) {
      errors.add('Le prénom est obligatoire');
    }
    if (customer.lastname.isEmpty) {
      errors.add('Le nom est obligatoire');
    }
    if (customer.phone.isEmpty) {
      errors.add('Le téléphone est obligatoire');
    }
    if (customer.phone.isNotEmpty && customer.phone.length < 8) {
      errors.add('Le numéro de téléphone doit contenir au moins 8 chiffres');
    }

    return errors;
  }
}
