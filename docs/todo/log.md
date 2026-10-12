# Journal d'activité — reste à faire

État au 2026-10-12, après relecture de la feature `log` (journal des actions, écran « Journal » réservé
aux admins).

Ordre conseillé : d'abord l'architecture (6, 7, 8), qui touche tous les points suivants, puis 1 à 5.

## 🔴 Bug

- [x] **1. Accès non contrôlé** : `LogScreen` ne vérifie pas `isAdmin`. Seule la barre latérale masque
  l'entrée ; la route `/logs` reste accessible à un non-admin (contrairement à l'écran de caisse).
  — Corrigé : contrôle avant chargement, comme la caisse (testé).
- [x] **12. Même défaut sur les autres écrans admin** (hors feature `log`) : les écrans Utilisateurs
  (`/users`) et Sauvegarde (`/backup`) ne vérifient pas `isAdmin`, et le routeur n'a pas de
  `redirect`. Envisager un contrôle centralisé dans `app_router.dart` plutôt qu'écran par écran.
  — Corrigé : `redirect` global du routeur sur `adminRoutes` (caisse, utilisateurs, journal,
  sauvegarde) vers le tableau de bord ; les contrôles des écrans Caisse et Journal restent en
  seconde ligne (testé).
- [x] **2. Erreurs d'écriture non gérées** : les BLoC appellent `_activityLogService.log(...)` sans
  `await` ni gestion d'erreur. Une erreur SQLite pendant l'écriture devient une erreur asynchrone non
  capturée. — Corrigé : `ActivityLogService.log` capture l'erreur (`debugPrint`) et ne lève jamais (testé).
- [x] **3. Action inconnue en base** : `ActivityAction.fromDb` lève une `StateError` sur une valeur
  inconnue (ex. base restaurée depuis une version plus récente). Une seule ligne de ce type fait
  échouer le chargement de tout le journal. — Corrigé : valeur `ActivityAction.unknown`
  (« Action inconnue »), la ligne reste affichée avec son utilisateur et sa date (testé sur SQLite).

## 🟠 Fonctionnel

- [x] **4. Opérations non journalisées** : dépenses, remboursements, clients, mouvements de stock,
  transferts, promotions et restauration d'une sauvegarde. — Corrigé : 13 nouvelles actions, avec
  détails (élément supprimé relevé dans la liste chargée). Le remboursement n'est plus journalisé
  comme « Vente créée ». La restauration est journalisée au démarrage, dans la base restaurée
  (`LocalDatabaseService.consumeRestoreApplied`), car une entrée écrite avant serait écrasée. Testés :
  dépenses, remboursement, restauration ; les autres BLoC sont seulement couverts par l'analyse.
- [x] **15. Opérations encore non journalisées** (hors périmètre du point 4) : catégories de dépenses,
  destinataires, serveurs, configuration initiale. — Corrigé : 10 nouvelles actions, avec détails
  (nom, ou nom et adresse du serveur). La configuration initiale est journalisée une fois terminée,
  avec le nom de la boutique et sans auteur (personne n'est encore connecté). Testés : suppression d'un
  serveur, fin de configuration.
- [x] **5. Pas de purge** : la table `activity_logs` grossit indéfiniment ; l'écran n'en affiche que
  les 200 dernières lignes. — Corrigé : `PurgeActivityLogs` supprime au démarrage les entrées de plus
  de 12 mois ; un échec est seulement tracé (testé).
- [x] **9. Détails manquants** : `productDeleted` est journalisé sans détail (on ne sait pas quel
  produit a été supprimé). `user_id` n'est jamais renseigné par `ActivityLogService`. — Corrigé : nom
  du produit relevé avant suppression ; `UserService` garde l'identifiant (`set(..., id:)`) et le
  journal le renseigne. La connexion enregistre désormais le nom affiché, comme les autres actions, et
  non l'identifiant de connexion (testés).
- [x] **13. Autres actions sans détail** : `userDeleted` (quel utilisateur ?) et `saleCreated` (montant,
  type de vente) sont journalisées sans `details`. — Corrigé : nom de l'utilisateur relevé avant
  suppression ; vente : montant et moyen de paiement, ou « Crédit » (testés).

## 🧹 Code

- [x] **6. Architecture non respectée** : le repository et le use case renvoient `List<ActivityLog>`
  au lieu de `Either<Failure, T>` ; c'est le BLoC qui fait le `try/catch`. — Corrigé : `Either`, le
  repository renvoie une `DatabaseFailure` avec `AppTexts.logLoadError`, le BLoC fait un `fold` (testés).
- [x] **7. Textes en dur** : en-têtes du tableau (« Action », « Utilisateur », « Détails », « Date »),
  libellés de `ActivityAction`, message d'erreur du BLoC. `AppTexts.logLoadError` existe mais n'est
  pas utilisé. — Corrigé : `logCol*` et `logAction*` dans `AppTexts` ; le message d'erreur est réglé
  par le point 6.
- [x] **8. Conventions BLoC** : `LogState` est `abstract` au lieu de `sealed`. — Corrigé : `LogState`
  et `LogEvent` en `sealed`, sous-classes `final`.
- [x] **10. Jetons de thème non utilisés** : `Colors.white` et des rayons de 12 px en dur dans
  `log_screen.dart`, au lieu d'`AppColors` et d'`AppRadius`. Le tableau est construit à la main au lieu
  d'utiliser `AppTable`. — Corrigé : `AppTable` (tokens, état vide et chargement inclus) ; date via
  `Convert.dateTimeToDisplay` (testé).
- [x] **14. Libellés des types de mouvement dupliqués** : `movement_form_dialog.dart` et
  `movement_export_service.dart` refont le `switch` ; utiliser `MovementType.label` (ajouté au point 4).
  — Corrigé : les deux utilisent `MovementType.label`.
- [x] **11. Aucun test** pour la feature (datasource, repository, BLoC, écran). — Fait au fil des
  points : datasource (SQLite), repository, use case de purge, BLoC, service, écran, et journalisation
  dans les BLoC des dépenses, des ventes et des produits.
