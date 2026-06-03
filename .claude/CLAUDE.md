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

Application Flutter **desktop Windows** (point de vente). Stack : BLoC + GetIt + Dio + Dartz + GoRouter.

### Structure des couches (Clean Architecture)

```
feature/
  data/
    datasource/     ← appels API (Dio), pas de try/catch ici
    repository/     ← implémente le contrat domain, catch DioException → Failure
  domain/
    repository/     ← contrat abstrait
    usecases/       ← un fichier par cas d'usage, retourne Either<Failure, T>
  view/
    bloc/           ← auth_bloc.dart + auth_event.dart (part) + auth_state.dart (part)
```

### Injection de dépendances

`lib/cores/di/service_locator.dart` — GetIt via `sl`. Organisé en fonctions privées par feature (`_registerCore`, `_registerAuth`…). Les BLoC sont enregistrés en `registerFactory`, les services en `registerLazySingleton`.

### Gestion des erreurs

- **Datasource** : laisse remonter les exceptions brutes (`DioException`, `Failure`).
- **Repository** : catch `DioException` → `e.toFailure()` (extension dans `cores/network/dio_exception_ext.dart`), retourne `Either<Failure, T>`.
- **Failure** : hiérarchie dans `cores/error/failure.dart`. Chaque sous-classe a un message par défaut via `AppTexts`.
- **BLoC** : utilise `result.fold(...)` sur les `Either`.

### Réseau

- `Dio` configuré dans le service locator avec `baseUrl` via `--dart-define=API_BASE_URL`.
- `DioInterceptor` (`cores/network/`) : injecte le Bearer token au départ, supprime le token et rejette sur 401.
- `TokenStorageService` (`cores/services/`) : lecture/écriture/suppression via `FlutterSecureStorage`.
- `ApiResponse` (`cores/network/`) : wrapper `Response<dynamic>` → `data`.

### Thème

Light mode uniquement. Tokens dans `cores/themes/` :
- `AppColors` — palette complète
- `AppTextStyles` — styles typographiques
- `AppSpacing` / `AppRadius` — espacements et rayons
- `AppTheme.light` — `ThemeData` Material 3

### Textes

Tous les textes affichés à l'utilisateur sont dans `cores/helpers/app_texts.dart`. Ne jamais écrire de texte en dur dans les widgets ou les classes métier.

### Conventions BLoC

- Events nommés `VerbRequested` ou `AuthInitEvent`.
- States : `Initial`, `Loading`, `Authenticated`, `Unauthenticated`, `Failure`.
- Les fichiers `auth_event.dart` et `auth_state.dart` sont des `part of` du bloc principal.
