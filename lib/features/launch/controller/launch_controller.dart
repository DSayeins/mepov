import 'package:flutter/foundation.dart';
import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/launch.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/request/launch_request.dart';
import 'package:mepov/cores/request/user_request.dart';
import 'package:mepov/cores/services/database_migration.dart';

class LaunchController {
  final _launchRequest = LaunchRequest();
  final _userRequest = UserRequest();

  /// Initialise l'app et retourne la session active si elle existe.
  Future<User?> initAndGetSession() async {
    debugPrint('  ╔═══════════════════════════════════════════');
    debugPrint('  ║  LaunchController.initAndGetSession()');
    debugPrint('  ╠═══════════════════════════════════════════');

    debugPrint('  ║  [1] Migrations base de données...');
    await DatabaseMigration.run();

    debugPrint('  ║  [2] Vérification première installation...');
    await _setupIfFirstLaunch();

    debugPrint('  ║  [3] Récupération session utilisateur...');
    final user = await _userRequest.getSession();

    if (user != null) {
      debugPrint('  ║  [4] ✓ Session récupérée → ${user.username}');
    } else {
      debugPrint('  ║  [4] ❌ Aucune session');
    }

    debugPrint('  ╚═══════════════════════════════════════════');
    return user;
  }

  Future<void> _setupIfFirstLaunch() async {
    debugPrint('  │  ┌───────────────────────────────────────');
    debugPrint('  │  │  LaunchController._setupIfFirstLaunch()');
    debugPrint('  │  ├───────────────────────────────────────');

    final launch = await _launchRequest.getLast();

    if (launch != null) {
      debugPrint('  │  │  [1] ✓ Déjà initialisé');
      debugPrint('  │  └───────────────────────────────────────');
      return;
    }

    debugPrint('  │  │  [1] ❌ Première installation');
    debugPrint('  │  │  [2] Création utilisateur admin...');

    final adminUser = User.fromMap({
      'name': 'John Doe',
      'username': 'admin',
      'password': Hash.make('admin@1234'),
      'state': true,
      'role': 'admin',
    }).toMap();

    await _userRequest.store(adminUser);
    debugPrint('  │  │  [3] ✓ Utilisateur admin créé');

    debugPrint('  │  │  [4] Marquage application comme initialisée...');
    await _launchRequest.store(Launch.fromMap({'state': true}).toMap());
    debugPrint('  │  │  [5] ✓ Initialisation terminée');
    debugPrint('  │  └───────────────────────────────────────');
  }
}
