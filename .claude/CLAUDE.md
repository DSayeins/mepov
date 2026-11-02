# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Règles absolues

- Ne prends pas d'initiative sans approbation explicite de l'utilisateur.
- Respecte strictement l'architecture logicielle en place.
- Ne faire que ce qui est demandé — si une action connexe semble nécessaire, la proposer sans l'exécuter.

## Commandes

```bash
# Lancer l'application (desktop Windows)
flutter run -d windows

# Lancer avec variable d'environnement API
flutter run -d windows --dart-define=API_BASE_URL=http://localhost:8000

# Build
flutter build windows

# Tests
flutter test

# Test unitaire ciblé
flutter test test/features/auth/...

# Analyse statique
flutter analyze

# Format
dart format lib/
```

## Architecture

Application Flutter **desktop Windows** (point de vente). Stack : BLoC + GetIt + Dio + Dartz + GoRouter + sqflite_common_ffi.

### Structure des couches (Clean Architecture)

```
feature/
  data/
    datasource/     ← appels API (Dio) ou SQLite ; pas de try/catch ici
    repository/     ← implémente le contrat domain, catch DioException → Failure
  domain/
    models/         ← modèles de domaine (présents dans cores/models/ pour les partagés)
    repository/     ← contrat abstrait
    usecases/       ← un fichier par cas d'usage, retourne Either<Failure, T>
  presentation/
    bloc/           ← auth_bloc.dart + auth_event.dart (part) + auth_state.dart (part)
    views/          ← écrans et widgets propres à la feature
```

> Le dossier s'appelle `presentation/`, pas `view/`.

### Flux de navigation

```
LaunchScreen (/)
  ├─ première utilisation (pas de configuration) → /first-setup → /
  ├─ pas de session                              → /auth → /
  └─ session valide                              → AppShell (/home, /products, …)
```

`AppShell` est un `ShellRoute` qui enveloppe les routes authentifiées avec `AppSidebar` + `AppTopBar`.
La déconnexion (`AuthLoggedOut`) renvoie vers `/auth`. `/server-config` est une route du shell.

### Injection de dépendances

`lib/cores/di/service_locator.dart` — point d'entrée unique (`setupLocator`). Délègue à des modules dans `cores/di/modules/` (`registerCore`, `registerAuth`, `registerLaunch`, `registerServer`, `registerShop`, `registerProduct`). Les modules reçoivent `sl` (et parfois `db`) en paramètre.

- BLoC → `registerFactory`
- Services, repositories, use cases → `registerLazySingleton`

Tout nouveau BLoC global doit également être ajouté au `MultiBlocProvider` dans `main.dart`.

### Base de données locale

`LocalDatabaseService` (sqflite_common_ffi) — SQLite FFI, fichier `mepov.db`. Tables : `servers`, `shops`, `products`. L'instance `Database` est passée explicitement aux modules DI qui en ont besoin.

### Modèles et DTOs

- `cores/models/` — modèles de domaine en lecture (immutables).
- `cores/dtos/` — objets de transfert en écriture (`.toMap()` pour SQLite / sérialisation API).

### Gestion des erreurs

- **Datasource** : laisse remonter les exceptions brutes (`DioException`, erreurs SQLite).
- **Repository** : catch `DioException` → `e.toFailure()` (extension dans `cores/network/dio_exception_ext.dart`), retourne `Either<Failure, T>`.
- **Failure** : hiérarchie dans `cores/error/failure.dart` — `ServerFailure`, `DatabaseFailure`, `ValidationFailure`, `NotFoundFailure`, `UnknownFailure`. Chaque sous-classe a un message par défaut via `AppTexts`.
- **BLoC** : utilise `result.fold(...)` sur les `Either`. Quand le type de succès est une sealed class, utiliser `switch` à l'intérieur du fold.

### Résultats scellés de use case

Certains use cases retournent une sealed class (ex. `LaunchResult`) via `Either<Failure, SealedType>`. Traitement dans le BLoC :

```dart
result.fold(
  (failure) => emit(SomeFailureState(failure.message)),
  (result) => switch (result) {
    FooResult() => emit(FooState()),
    BarResult() => emit(BarState()),
  },
);
```

### Réseau

- `Dio` configuré dans le service locator avec `baseUrl` via `--dart-define=API_BASE_URL`.
- `DioInterceptor` (`cores/network/`) : injecte le Bearer token, supprime le token et rejette sur 401.
- `TokenStorageService` (`cores/services/`) : lecture/écriture/suppression via `FlutterSecureStorage`.
- `ApiResponse` (`cores/network/`) : wrapper `Response<dynamic>` → `data`.
- `ApiEndpoints` (`cores/network/`) : constantes et helpers pour toutes les URL.

### Thème

Light mode uniquement. Police principale : **Sora** ; monospace : **JetBrainsMono**. Tokens dans `cores/themes/` :

- `AppColors` — palette complète
- `AppTextStyles` — styles typographiques
- `AppSpacing` / `AppRadius` — espacements et rayons
- `AppTheme.light` — `ThemeData` Material 3

### Textes

Tous les textes affichés à l'utilisateur sont dans `cores/helpers/app_texts.dart`. Ne jamais écrire de texte en dur dans les widgets ou les classes métier.

### Conventions BLoC

- Events nommés `VerbRequested` ou `NounInitEvent`.
- States : `Initial`, `Loading`, puis états métier spécifiques + `Failure`.
- Les fichiers `*_event.dart` et `*_state.dart` sont des `part of` du bloc principal.

### Tests

Stack : `bloc_test` + `mocktail`. Tester les BLoC avec `blocTest`, mocker les use cases avec `mocktail`.
