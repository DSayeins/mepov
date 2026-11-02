# Clôture de caisse — plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** clôture de caisse obligatoire et ouverte à tous les utilisateurs : comptage des espèces, écart justifié, ticket Z, blocage au changement de jour, historique de l'écran Caisse caisse par caisse.

**Architecture :** une table `cashier_closures` (instantanés figés) et une date de mise en service (table `app_settings`). Le calcul d'une caisse réutilise `CashierLocalDatasource.getAll(from, to)` sur la période de la caisse, agrégée en un seul `CashierEntry`. Un écran « Clôture de caisse » (route du shell, tous rôles) porté par un `ClosureBloc` dédié ; un `ClosureGuard` (`ChangeNotifier`) dit si une clôture est en attente et le routeur redirige vers l'écran de clôture.

**Tech Stack :** Flutter desktop Windows, BLoC, GetIt, Dartz, GoRouter, sqflite_common_ffi, `pdf` + `printing`, bloc_test + mocktail, SQLite réel en test.

**Spec :** `docs/specs/2026-10-24-cloture-caisse.md` (approuvée le 2026-11-02).

## Global Constraints

- Tout en français : commentaires, commits, textes. Aucun texte affiché en dur : tout dans `AppTexts` (`lib/cores/helpers/app_texts.dart`) ; couleurs dans `AppColors`.
- Architecture du projet : datasource sans try/catch ; repository → `Either<Failure, T>`, erreurs → `DatabaseFailure` ; un fichier par use case ; BLoC en `registerFactory`, le reste en `registerLazySingleton` ; events `…Requested`, `*_event.dart` / `*_state.dart` en `part of`.
- Pas de ligne `Co-Authored-By` dans les commits. Un commit par tâche.
- Migration **v19** (`LocalDatabaseService.currentVersion = 19`). Dates en ISO 8601 local (`toIso8601String()`), comparées en texte ; bornes : début inclus, fin exclue.
- Clôture par **tout utilisateur connecté** ; écran Caisse (historique, réimpression) **réservé aux administrateurs**.
- Pas de fond de caisse, pas de seuil de tolérance, pas d'envoi au serveur (`cashier_closures` et `app_settings` hors de `SyncService`), pas de modification d'une clôture validée.
- Espèces attendues = `CashierEntry.cashBalance` de la caisse.
- Motifs (`ClosureReason`) et libellés : erreur de rendu de monnaie, vente non saisie, dépense non saisie, perte ou vol, autre.
- Textes fixés par la spec : « Clôture de caisse », « Valider la clôture », « Imprimer le ticket Z », « Aucune opération depuis la dernière clôture », « Caisse en cours depuis <date heure> », badge « Ouverte », « Z n°<n> », badge « Juste » (vert) / « Écart <montant signé> » (rouge), intertitre « Avant la mise en service », titre du ticket « TICKET Z ».
- Ticket Z : 80 mm, comme `SaleTicketService` (`PdfPageFormat.roll80`, Sora chargée depuis `assets/fonts/`), construit uniquement depuis l'instantané.
- Tests : `flutter test` doit rester vert ; `flutter analyze` sans remarque ; formatage `dart format --line-length 120` sur les fichiers créés.

## Review Focus

1. **Opération pile à l'instant de clôture** : appartient à la caisse suivante (fin exclue) — test en tâche 2.
2. **Double validation** (double clic, F12 + clic) : une seule clôture, numéros sans trou ni doublon — tests en tâches 2 et 5.
3. **Minuit application ouverte** : le blocage arrive sans redémarrer — test en tâche 7 (horloge injectée).
4. **Dépense supprimée avant validation** : l'instantané est calculé dans la transaction de validation, la dépense supprimée n'y figure pas — test en tâche 2.
5. **Boutique non renseignée** (`ShopService.shopId` null) : la clôture passe avec `shop_id = ''` et numérote quand même — test en tâche 3.

---

### Tâche 1 : données — migration v19, modèle de clôture, agrégation d'une période

**Files :**
- Modify : `lib/cores/services/local_database_service.dart`
- Create : `lib/cores/models/cashier_closure.dart`
- Modify : `lib/cores/models/cashier_entry.dart`
- Modify : `lib/cores/helpers/app_texts.dart`
- Test : `test/cores/services/local_database_service_test.dart`, `test/cores/models/cashier_closure_test.dart`, `test/cores/models/cashier_entry_test.dart`

**Interfaces :**
- Produit :
  - tables `cashier_closures` (colonnes de la spec, section « Migration », `UNIQUE (shop_id, number)`) et `app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)` ;
  - clé `LocalDatabaseService.closureServiceStartKey = 'closure_service_start'` : valeur = instant de la migration (`onUpgrade < 19`) ou de la création de la base (`onCreate`) ;
  - `enum ClosureReason { changeError, unrecordedSale, unrecordedExpense, lossOrTheft, other }` avec `String get label`, `String toDb()`, `static ClosureReason fromDb(String)` (valeurs `change_error`, `unrecorded_sale`, `unrecorded_expense`, `loss_or_theft`, `other`) ;
  - `class CashierClosure extends Equatable` : `id`, `number`, `shopId`, `shopName`, `periodStart`, `periodEnd`, `paymentsByMethod` (`Map<PaymentMethod, int>`), `expense`, `refund`, `cashExpense`, `cashRefund`, `salesCount`, `expensesCount`, `expected`, `counted`, `gap`, `reason` (`ClosureReason?`), `comment`, `userId`, `userName`, `createdAt` ; `factory CashierClosure.fromMap(Map<String, Object?>)`, `Map<String, Object?> toMap()` (`payments_by_method` en JSON `{"cash": 1000}`) ; getters `int get payment`, `int get net` (payment − expense − refund) ;
  - `static CashierEntry CashierEntry.combine({required String id, required DateTime createdAt, required List<CashierEntry> days})` : somme des montants et des modes, concaténation des listes.

- [ ] **Étape 1 : tests**
  - migration : `v19 : clôtures et date de mise en service` — base neuve : tables présentes, `app_settings` contient `closure_service_start` ; base v2 (`createV2Database`) migrée : la clé existe aussi. Mettre à jour les assertions de version (18 → 19).
  - `cashier_closure_test.dart` : aller-retour `toMap` → `fromMap` identique (Equatable), avec `reason: null` puis `ClosureReason.lossOrTheft` ; `ClosureReason.fromDb('x')` lève `ArgumentError`.
  - `cashier_entry_test.dart` : `combine` de deux jours `{cash: 1000}` et `{cash: 500, wave: 200}`, dépenses 100 et 50 → `paymentsByMethod == {cash: 1500, wave: 200}`, `expense == 150`, `cashBalance` cohérent, listes concaténées.
- [ ] **Étape 2 :** `flutter test test/cores` → échecs attendus (types inexistants, version 18).
- [ ] **Étape 3 :** implémenter (migration dans `_onUpgrade` `if (oldVersion < 19)` et dans `_onCreate` ; libellés des motifs dans `AppTexts`).
- [ ] **Étape 4 :** `flutter test test/cores` → PASS ; `flutter analyze` sans remarque.
- [ ] **Étape 5 :** commit `feat(caisse): clôtures et date de mise en service (migration v19)`.

### Tâche 2 : datasource de clôture

**Files :**
- Create : `lib/features/cashier/data/datasource/closure_local_datasource.dart`
- Test : `test/features/cashier/data/closure_local_datasource_test.dart`

**Interfaces :**
- Consomme : tâche 1 ; `CashierLocalDatasource.getAll({from, to})` (existant).
- Produit : `class ClosureLocalDatasource(Database db, CashierLocalDatasource cashier)` :
  - `Future<DateTime> serviceStart()` ;
  - `Future<DateTime> currentStart(String shopId)` : `period_end` de la dernière clôture de la boutique, sinon `serviceStart()` ;
  - `Future<CashierEntry> summarize(DateTime from, DateTime to)` : `CashierEntry.combine(id: from.toIso8601String(), createdAt: from, days: getAll(from, to))` ;
  - `Future<bool> hasPending(String shopId, DateTime now)` : une vente, un paiement, ou une dépense non supprimée (`deleted_at IS NULL`) dont `created_at` est dans `[currentStart, début du jour de now)` ;
  - `Future<CashierClosure> close({required String shopId, required String shopName, required int counted, ClosureReason? reason, String? comment, required String userId, required String userName, required DateTime now})` : dans **une transaction**, numéro = `MAX(number)` de la boutique + 1, instantané calculé sur `[currentStart, now)` (montants, `salesCount` = ventes et crédits, `expensesCount` = dépenses hors remboursements, `expected = cashBalance`, `gap = counted − expected`), insertion, retour ; `comment` vide → null ;
  - `Future<List<CashierClosure>> getClosures(String shopId, {DateTime? from, DateTime? to})` : filtre sur `period_end` (`from` inclus, `to` exclu), plus récentes d'abord.
  - Les lectures de `summarize` dans la transaction passent par l'exécuteur de la transaction (ajouter à `CashierLocalDatasource.getAll` un paramètre facultatif `DatabaseExecutor? executor`).

- [ ] **Étape 1 : tests (SQLite réel, `LocalDatabaseService.openAt`)**
  - `numérotation par boutique` : deux clôtures → numéros 1 et 2 ; une autre boutique repart à 1.
  - `une vente après la clôture va dans la caisse suivante` : vente à 10 h, clôture à 12 h, vente à 12 h pile et à 14 h → `currentStart` = 12 h, `summarize(currentStart, 15 h).payment` = montants des ventes de 12 h et 14 h.
  - `instantané` : ventes espèces 5 000 et Wave 2 000, dépense espèces 1 000, remboursement espèces 500, `counted` 3 000 → `expected` 3 500, `gap` −500, `paymentsByMethod` {cash: 5000, wave: 2000}, `salesCount` 2, `expensesCount` 1.
  - `une dépense supprimée avant validation n'est pas comptée`.
  - `caisse en attente` : rien → faux ; opération d'aujourd'hui seulement → faux ; opération d'hier → vrai ; opération d'hier antérieure à la mise en service → faux ; opération d'hier puis clôture → faux.
  - `getClosures` filtre sur `period_end`.
- [ ] **Étape 2 :** `flutter test test/features/cashier/data/closure_local_datasource_test.dart` → échec (classe absente).
- [ ] **Étape 3 :** implémenter.
- [ ] **Étape 4 :** tests du dossier `test/features/cashier` → PASS.
- [ ] **Étape 5 :** commit `feat(caisse): calcul, détection et enregistrement des clôtures`.

### Tâche 3 : repository, use cases, injection

**Files :**
- Create : `lib/features/cashier/domain/repository/closure_repository.dart`, `lib/features/cashier/data/repository/closure_repository_impl.dart`, `lib/features/cashier/domain/models/current_register.dart`, use cases `get_current_register.dart`, `close_cash_register.dart`, `get_pending_closure.dart` dans `lib/features/cashier/domain/usecases/`
- Modify : `lib/cores/di/modules/cashier_module.dart`
- Test : `test/features/cashier/data/closure_repository_impl_test.dart`

**Interfaces :**
- Consomme : tâche 2 ; `ShopService` (`shopId`, `shopName`), `UserService` (`id`, `name`).
- Produit :
  - `class CurrentRegister extends Equatable { DateTime start; CashierEntry entry; bool get isEmpty }` (vide = aucun paiement, vente, dépense ni remboursement) ;
  - `abstract class ClosureRepository` : `getCurrentRegister()` → `Either<Failure, CurrentRegister>` ; `close({required int counted, ClosureReason? reason, String? comment})` → `Either<Failure, CashierClosure>` ; `hasPending()` → `Either<Failure, bool>` ; `getClosures({DateTime? from, DateTime? to})` → `Either<Failure, List<CashierClosure>>` ; `printTicketZ(CashierClosure)` → `Either<Failure, Unit>` (implémenté en tâche 4) ;
  - l'implémentation lit boutique et utilisateur dans `ShopService` / `UserService` (`shopId ?? ''`, `shopName ?? AppTexts.appName`, `userId = id?.toString() ?? ''`, `userName = name ?? ''`) et l'heure via un `DateTime Function() clock` injectable (défaut `DateTime.now`) ;
  - use cases `GetCurrentRegister`, `CloseCashRegister`, `GetPendingClosure` (un appel chacun).
- [ ] **Étape 1 : tests** — avec un datasource simulé : erreur → `DatabaseFailure` ; `close` transmet boutique, utilisateur et heure ; `shopId` null → `''`.
- [ ] **Étape 2 :** test → échec.
- [ ] **Étape 3 :** implémenter, enregistrer datasource, repository et use cases dans `registerCashier`.
- [ ] **Étape 4 :** test → PASS.
- [ ] **Étape 5 :** commit `feat(caisse): repository et cas d'usage de la clôture`.

### Tâche 4 : ticket Z

**Files :**
- Create : `lib/features/cashier/data/service/ticket_z_service.dart`, `lib/features/cashier/domain/usecases/print_ticket_z.dart`
- Modify : `closure_repository_impl.dart` (`printTicketZ`), `cashier_module.dart`, `app_texts.dart`
- Test : `test/features/cashier/data/ticket_z_service_test.dart`

**Interfaces :**
- Consomme : `CashierClosure` (tâche 1).
- Produit : `class TicketZService { Future<Uint8List> build(CashierClosure c); Future<void> print(CashierClosure c); }` (impression : `Printing.layoutPdf`, nom `Z n°<n>`) ; `PrintTicketZ(ClosureRepository)` ; échec d'impression → `UnknownFailure(message: AppTexts.ticketZError)`.
- Contenu (ordre de la maquette validée) : « TICKET Z », numéro, boutique, période ; encaissements par mode puis total ; dépenses et remboursements avec leur part espèces ; net ; espèces attendues, comptées, écart, motif, commentaire ; nombre de ventes et de dépenses ; « Clôturé par <nom> » et date-heure de `createdAt`.
- [ ] **Étape 1 : test** — `build` renvoie un PDF (`%PDF` en tête) pour une clôture avec motif et commentaire, et pour une sans.
- [ ] **Étape 2 :** test → échec.
- [ ] **Étape 3 :** implémenter (reprendre la structure de `SaleTicketService`).
- [ ] **Étape 4 :** test → PASS ; vérifier l'aperçu en générant un PDF dans le dossier temporaire et en le lisant.
- [ ] **Étape 5 :** commit `feat(caisse): ticket Z 80 mm`.

### Tâche 5 : `ClosureBloc` et journal

**Files :**
- Create : `lib/features/cashier/presentation/bloc/closure_bloc.dart`, `closure_event.dart`, `closure_state.dart`
- Modify : `lib/features/log/domain/models/activity_action.dart`, `app_texts.dart`, `cashier_module.dart`
- Test : `test/features/cashier/presentation/closure_bloc_test.dart`

**Interfaces :**
- Consomme : tâches 3 et 4 ; `ActivityLogService.log`.
- Produit :
  - events `ClosureLoadRequested`, `ClosureSubmitted({required int counted, ClosureReason? reason, String? comment})`, `TicketZPrintRequested(CashierClosure)` ;
  - states `ClosureInitial`, `ClosureLoading`, `ClosureReady(CurrentRegister)`, `ClosureSubmitting(CurrentRegister)`, `ClosureDone(CashierClosure)`, `ClosureFailure(String message)` ;
  - `ClosureSubmitted` ignoré si l'état n'est pas `ClosureReady` ou si la caisse est vide ; succès → journal `ActivityAction.cashierClosed` (libellé « Caisse clôturée ») avec détails `Z n°<n> · Écart <montant signé>` (ou `Z n°<n> · Juste`), puis `ClosureDone` ;
  - `TicketZPrintRequested` : échec → `ClosureFailure`, sinon pas de changement d'état.
- [ ] **Étape 1 : tests** — chargement (`ClosureLoading`, `ClosureReady`) ; validation (`ClosureSubmitting`, `ClosureDone`, journal appelé une fois) ; échec (`ClosureFailure`) ; **deux `ClosureSubmitted` d'affilée → un seul appel à `CloseCashRegister`** ; caisse vide → aucun appel.
- [ ] **Étape 2 :** tests → échec.
- [ ] **Étape 3 :** implémenter ; `registerFactory` du bloc.
- [ ] **Étape 4 :** tests → PASS.
- [ ] **Étape 5 :** commit `feat(caisse): bloc de clôture et journalisation`.

### Tâche 6 : écran « Clôture de caisse »

**Files :**
- Create : `lib/features/cashier/presentation/views/closure_screen.dart`, `closure_form.dart`
- Modify : `lib/cores/router/app_routes.dart` (`closure = '/closure'`), `app_router.dart` (route du shell), `lib/cores/router/app_destinations.dart` (entrée `NavSection.finances`, `adminOnly: false`, icône `Icons.lock_clock_outlined`, placée avant l'historique de caisse), `app_texts.dart`
- Test : `test/features/cashier/presentation/closure_screen_test.dart` ; mettre à jour `test/cores/widgets/app_sidebar_test.dart` si le nombre d'entrées y est vérifié

**Interfaces :**
- Consomme : tâche 5.
- Produit : `ClosureScreen` (fournit `ClosureBloc` et envoie `ClosureLoadRequested`). Contenu : « Caisse en cours depuis <date heure> », encaissements par mode, dépenses et remboursements (part espèces), nombre de ventes et de dépenses, espèces attendues ; `ClosureForm` : espèces comptées (`CurrencyInputFormatter`), écart en direct (rouge si non nul), motif (`DropdownButtonFormField<ClosureReason?>`) et commentaire visibles seulement si l'écart est non nul, « Valider la clôture » avec `showConfirmDialog`. Caisse vide : « Aucune opération depuis la dernière clôture », pas de formulaire. `ClosureDone` : message de succès, bouton « Imprimer le ticket Z », bouton pour revenir à la caisse suivante (`ClosureLoadRequested`).
- [ ] **Étape 1 : tests** (bloc simulé) — écart en direct ; motif masqué si écart nul, visible sinon ; validation après confirmation envoie `ClosureSubmitted` avec montant, motif, commentaire ; caisse vide → message, pas de bouton ; `ClosureDone` → bouton d'impression envoie `TicketZPrintRequested`.
- [ ] **Étape 2 :** tests → échec.
- [ ] **Étape 3 :** implémenter (composants clavier : `FocusableActionDetector` comme `AppFilterChip`).
- [ ] **Étape 4 :** tests → PASS ; `flutter test` complet.
- [ ] **Étape 5 :** commit `feat(caisse): écran de clôture ouvert à tous`.

### Tâche 7 : blocage au changement de jour

**Files :**
- Create : `lib/features/cashier/services/closure_guard.dart`
- Modify : `lib/cores/router/app_router.dart` (`appRedirect`, `refreshListenable`), `lib/cores/widgets/app_shell.dart` (démarrage et arrêt), `closure_screen.dart` (rafraîchir la garde sur `ClosureDone`), `cashier_module.dart`
- Test : `test/features/cashier/closure_guard_test.dart`, `test/cores/router/app_router_test.dart` (créer s'il n'existe pas)

**Interfaces :**
- Consomme : `GetPendingClosure` (tâche 3).
- Produit :
  - `class ClosureGuard extends ChangeNotifier` : `ClosureGuard(GetPendingClosure, {DateTime Function() clock = DateTime.now})` ; `bool get pending` ; `Future<void> refresh()` (échec → `pending` inchangé) ; `void start()` (refresh puis `Timer.periodic(1 min)` : refresh quand le jour de `clock()` change) ; `void stop()` ; notifie seulement si `pending` change. Enregistré en `registerLazySingleton`.
  - `appRedirect` : après le contrôle de session, `if (sl<ClosureGuard>().pending && location != AppRoutes.closure) return AppRoutes.closure;` puis la garde administrateur. `GoRouter(refreshListenable: sl<ClosureGuard>())`.
  - `AppShell` : `start()` dans `initState`, `stop()` dans `dispose`.
- [ ] **Étape 1 : tests**
  - garde : `refresh` met `pending` à vrai et notifie ; **horloge passée au lendemain + tick du minuteur → nouveau `refresh`** (`fakeAsync`) ; échec du use case → `pending` inchangé.
  - redirection : en attente → `/sales` redirigé vers `/closure` pour un caissier comme pour un administrateur ; `/closure` non redirigé ; pas en attente → comportement actuel inchangé ; routes publiques jamais redirigées.
- [ ] **Étape 2 :** tests → échec.
- [ ] **Étape 3 :** implémenter.
- [ ] **Étape 4 :** tests → PASS ; `flutter test` complet.
- [ ] **Étape 5 :** commit `feat(caisse): blocage tant que la clôture de la veille n'est pas faite`.

### Tâche 8 : historique de l'écran Caisse, caisse par caisse

**Files :**
- Create : `lib/features/cashier/domain/models/cashier_history.dart`, `lib/features/cashier/presentation/views/closure_snapshot.dart`
- Modify : `cashier_repository.dart` / `cashier_repository_impl.dart` (`getHistory`), `get_cashier.dart`, `cashier_bloc.dart` / `cashier_state.dart` / `cashier_event.dart`, `cashier_screen.dart`, `cashier_card.dart`, `cashier_detail_panel.dart`, `cashier_module.dart`, `app_texts.dart`, `docs/todo/cashier.md` (point 4 coché), `docs/features/` (doc de la caisse si elle existe)
- Test : `test/features/cashier/data/cashier_repository_impl_test.dart`, `test/features/cashier/presentation/cashier_bloc_test.dart`, `cashier_screen_test.dart`, `cashier_card_test.dart`

**Interfaces :**
- Consomme : tâches 2 à 4.
- Produit :
  - `class CashRegister extends Equatable { CashierEntry entry; CashierClosure? closure; }` (`closure` null = caisse en cours) et `class CashierHistory extends Equatable { CashRegister? current; List<CashRegister> closed; List<CashierEntry> legacyDays; List<CashierEntry> get entries }` (`entries` : toutes les lignes affichées, pour `CashierSummary.fromEntries` et l'export) ;
  - `CashierRepository.getHistory({DateTime? from, DateTime? to})` : caisse en cours retenue si maintenant est dans la période ; caisses clôturées retenues sur `period_end` ; jours d'avant la mise en service = `getAll(from, min(to, serviceStart))` ;
  - `CashierLoaded(CashierHistory history)` (remplace la liste ; `CashierExporting` / `CashierExported` / `CashierExportFailure` gardent `List<CashierEntry>`) ; event `TicketZReprintRequested(CashierClosure)`, traité avec `PrintTicketZ` (tâche 4), nouvelle dépendance de `CashierBloc` ; échec → snackbar via un état `CashierPrintFailure(entries, message)` sur le modèle de `CashierExportFailure` ;
  - `CashierCard` : paramètres facultatifs `CashierClosure? closure` et `bool isCurrent` → titre « Caisse en cours depuis … » + badge « Ouverte », ou « Z n°<n> » + période + badge « Juste » / « Écart … » ; sans eux, affichage actuel (journée) ;
  - `CashierDetailPanel` : paramètre facultatif `CashierClosure? closure` → section instantané (`ClosureSnapshot`) et bouton « Imprimer le ticket Z ».
- [ ] **Étape 1 : tests** — repository : répartition courante / clôturées / jours anciens et filtre sur `period_end` ; bloc : `CashierLoaded(history)`, réimpression ; écran : sections dans l'ordre (en cours, clôturées, intertitre « Avant la mise en service »), badges « Juste » et « Écart », bouton de réimpression dans le détail d'une caisse clôturée. Adapter les tests existants à `CashierLoaded(history)`.
- [ ] **Étape 2 :** tests → échec.
- [ ] **Étape 3 :** implémenter.
- [ ] **Étape 4 :** `flutter test` complet → PASS ; `flutter analyze` sans remarque.
- [ ] **Étape 5 :** cocher le point 4 de `docs/todo/cashier.md` avec une note ; commit `feat(caisse): historique caisse par caisse et réimpression du ticket Z`.

## Laissé à l'implémenteur

Mise en page fine de l'écran de clôture, du bloc et du ticket ; découpage interne des widgets ; requêtes SQL exactes de `hasPending` ; libellés non fixés par la spec (messages d'erreur, info-bulles), à placer dans `AppTexts`.
