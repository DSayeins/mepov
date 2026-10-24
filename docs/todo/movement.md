# Mouvements de stock — reste à faire

État au 2026-10-12, après audit de la feature `movement` (historique et saisie des mouvements d'un
produit) et des autres écritures dans la table `movements` (ventes, remboursements, transferts).

Ordre conseillé : d'abord les bugs (1 à 5), en commençant par 3, qui conditionne 4 ; puis 6 à 10.

## 🔴 Bug

- [x] **1. Stock négatif possible** : une sortie (`stockOut`) retire la quantité sans vérifier le stock
  disponible (`movement_local_datasource.dart`, `create`), et le formulaire ne la limite pas. Une
  sortie de 50 sur un stock de 10 donne −40. — Corrigé : vérification dans la transaction
  (`InsufficientStockException` → `ValidationFailure` « Stock insuffisant : N disponible »), et dans le
  formulaire d'après `ProductBloc` (testés, dont SQLite).
- [x] **21. En-tête du formulaire qui déborde** (trouvé en testant le point 1) : la colonne titre et
  sous-titre n'était pas contrainte ; le sous-titre de création (~60 caractères) dépassait les 432 px
  disponibles. — Corrigé : `Expanded`, le sous-titre passe à la ligne.
- [x] **2. Impossible d'ajuster le stock à 0** : un ajustement fixe le stock à la quantité saisie, mais
  le validateur du formulaire refuse 0 (`<= 0`, `movement_form_dialog.dart`). C'est pourtant le cas
  courant d'un inventaire où il ne reste rien. — Corrigé : 0 accepté pour un ajustement, toujours
  refusé pour une entrée ou une sortie (testés).
- [x] **3. Erreurs SQLite non gérées** : `getByProduct`, `create` et `update` n'ont pas de `try/catch`
  dans `MovementRepositoryImpl`. Une erreur de base fait planter le gestionnaire du BLoC au lieu de
  produire un `MovementFailure`. — Corrigé : `DatabaseFailure` (testé).
- [x] **4. Chargement sans fin en cas d'échec** : le `buildWhen` de `_MovementList` ignore
  `MovementFailure`. Après un échec, la liste reste en chargement, sans bouton « Réessayer » (même
  défaut que le point 1 de la caisse). — Corrigé : sans liste chargée, message et « Réessayer » ;
  avec une liste (échec d'une création ou d'une modification), la liste reste affichée (testé).
- [x] **5. Historique faux après un transfert** : à l'envoi, le stock est borné à 0
  (`MAX(0, quantity - ?)`, `transfer_local_datasource.dart`, `decrementStock`) mais le mouvement
  enregistre la quantité complète. L'historique ne correspond plus au stock. — Corrigé (choix :
  stock négatif visible) : la quantité envoyée est retirée sans borne ; le stock reste cohérent avec
  l'historique et le négatif signale l'écart à corriger par un ajustement (testé sur SQLite). Le
  dialogue d'envoi limite déjà la quantité au stock : l'écart n'arrive que si le stock baisse entre
  l'envoi et le décompte (transfert mis en file hors ligne).
- [x] **22. Stock négatif à l'affichage** (conséquence du point 5) : vérifier comment la liste des
  produits, l'alerte de stock bas et le panier de vente (quantité maximale) traitent un stock < 0.
  — Corrigé : un produit à stock négatif restait vendable (la vente n'était bloquée que pour `== 0`).
  `Product.isOutOfStock` (`<= 0`, testé) utilisé dans le panneau de vente, qui affiche la quantité
  réelle au lieu de « 0 » ; la liste des produits signale la rupture en rouge, même sans seuil
  d'alerte. Alerte de stock bas et produits peu mouvementés : déjà corrects.

## 🟠 Fonctionnel

- [x] **6. Saisie écrasée sur un ajustement** : Origine et Destination sont modifiables, mais `_enrich`
  (`movement_repository_impl.dart`) les remplace toutes les deux par le nom de la boutique. Ce que
  l'utilisateur tape est perdu sans avertissement. — Corrigé : la boutique ne complète que les champs
  laissés vides (testé).
- [x] **7. Mouvements automatiques modifiables** : les mouvements créés par une vente, un remboursement
  ou un transfert peuvent être édités depuis l'écran (ex. la raison « vente #… »). — Corrigé
  (option retenue : colonne `source`) : migration v13, `movements.source` (`manual`, `sale`, `refund`,
  `transfer`) renseignée par les ventes, remboursements et transferts, et déduite pour l'existant
  (motif, sens). Seuls les mouvements `manual` ont un bouton de modification ; une source inconnue
  n'est pas modifiable (testés : migration, modèle, écritures, écran).
- [x] **8. Raison illisible** : les mouvements de vente ont pour raison `vente #<uuid>`, avec
  l'identifiant complet de 36 caractères. — Corrigé avec le point 7 : affichage « Vente #3f9c2a1b »
  (8 premiers caractères), « Remboursement #… », « Transfert » pour un transfert sans motif. Le motif
  complet reste en base et dans l'export Excel.
- [x] **24. Signaler `movements.source` au backend** : la synchronisation envoie la table `movements`
  entière, donc la nouvelle colonne aussi. À ajouter à une spec backend, comme pour
  `expenses.payment_method`. — Fait : `docs/backend/2026-10-13-sync-source-mouvements.md`, avec les
  règles de stock utiles à leur projet de stock calculé côté serveur. En attente de leur retour.
- [x] **9. Stock actuel absent** : l'écran n'affiche pas le stock du produit, alors qu'on en a besoin
  pour décider d'une sortie ou d'un ajustement. — Corrigé : « Stock : N » dans l'en-tête (rouge si
  ≤ 0). Les produits sont rechargés après chaque mouvement enregistré : sinon le stock affiché et la
  limite de sortie du formulaire restaient ceux d'avant (testés).
- [x] **10. Mouvements orphelins** : supprimer un produit ne supprime pas ses mouvements ;
  `deleteByProduct` existe mais n'est appelé nulle part. — Faux positif de l'audit : le repository des
  produits refuse déjà la suppression d'un produit qui a des mouvements (`hasMovements`,
  `productDeleteBlockedByMovements`). Comportement verrouillé par un test ; aucun changement de code.
- [x] **23. `ProductRepositoryImpl` sans gestion d'erreur** (hors feature, vu au point 10) : `getAll`,
  `getById`, `create`, `update` et `delete` laissent remonter les exceptions SQLite au lieu de
  retourner une `DatabaseFailure` (même défaut que celui corrigé sur les dépenses). — Corrigé :
  `DatabaseFailure` ; doublon (`ValidationFailure`), produit introuvable et suppression bloquée par
  des mouvements inchangés (testés).
- [x] **25. Statistiques produits : mauvais type d'échec** : `getLowMovementProducts`,
  `getBestSellers` et `getWorstSellers` renvoient `UnknownFailure` sur une erreur SQLite au lieu de
  `DatabaseFailure` (message générique au lieu du message base de données). — Corrigé :
  `DatabaseFailure` (testé). L'export Excel garde `UnknownFailure` (erreur de fichier, pas de base).
- [x] **26. Modification : un champ vidé n'est pas effacé** : le formulaire passe `null` pour un champ
  vidé, mais `Movement.copyWith` garde alors l'ancienne valeur (`origin ?? this.origin`). Vider
  l'origine, la destination ou le motif d'un mouvement est donc sans effet. — Corrigé : le
  formulaire construit le mouvement modifié explicitement (testé). Comme à la création, un champ
  vidé que la boutique active complète (destination d'une entrée, origine d'une sortie) reprend
  le nom de la boutique.
- [x] **27. `ClientRepositoryImpl` sans gestion d'erreur** (hors feature, vu au point 16) : aucune
  méthode n'a de `try/catch`, les erreurs SQLite remontent au lieu d'une `DatabaseFailure` (même
  défaut que le point 23 sur les produits). — Corrigé : `DatabaseFailure` ; client avec crédits
  (`ValidationFailure`) inchangé (testé, premier test du repository clients).

## 🟡 Confort

- [x] **11. Textes en dur** : « mouvement(s) » dans l'en-tête (`movement_header.dart`), et les exemples
  `Ex : Réassort hebdomadaire`, `Ex : Fournisseur A`, `Ex : Entrepôt B`, `0` dans le formulaire.
  — Corrigé : `AppTexts.movementCount` et `movement*Hint`.
- [x] **12. Navigation au clavier** : le bouton retour (`movement_header.dart`) et les choix de type du
  formulaire (`_TypeOption`) utilisent `GestureDetector`, sans focus. — Corrigé :
  `FocusableActionDetector` (Tab, Entrée ou Espace, bordure accent au focus) ; en modification, les
  choix de type sont aussi exclus du focus (le `IgnorePointer` ne bloquait que la souris).
- [x] **13. Pas d'info-bulle** sur le bouton de modification d'une ligne. — Corrigé : `AppTexts.edit`,
  comme les autres tableaux.
- [x] **20. Erreur de premier chargement affichée deux fois** : notification du `BlocListener` et message
  au centre (depuis le point 4). Même défaut que le point 15 de la caisse. — Corrigé : pas de
  notification tant qu'aucune liste n'est chargée. Elle reste pour les autres échecs (création,
  modification, export, rechargement), où la liste reste affichée sans message au centre (testé).
- [x] **14. Date de la liste** : `DateFormat` sans locale et texte d'une autre feature
  (`AppTexts.cashierDate`), au lieu de `Convert.dateTimeToDisplay`. — Corrigé :
  `Convert.dateTimeToDisplay` et `AppTexts.movementDate` ; import `intl` retiré de l'écran.

## 🧹 Code

- [x] **15. Couleurs et icônes dupliquées** : celles de chaque type sont définies trois fois (formulaire,
  `_TypeCell`, puces de l'en-tête). Les centraliser dans `MovementType`, comme `label`. — Corrigé :
  extension `_MovementTypeStyle` (`movement_type_style.dart`, côté présentation, pour garder le
  modèle indépendant de Flutter), utilisée aussi par `_QuantityDisplay` (quatrième copie de la couleur).
- [x] **16. Code mort** : `deleteByProduct(int)` et `delete(int)` du datasource ne sont jamais appelés,
  et attendent des identifiants `int` alors que ceux des mouvements et des produits sont des `String`.
  — Corrigé : supprimés (l'historique des mouvements ne se supprime pas).
- [x] **17. Mise à jour sans garde-fou** : `update()` réécrit la ligne sans recalculer le stock.
  L'interface ne permet de modifier ni le type ni la quantité, mais rien ne l'empêche côté données.
  — Corrigé : `update()` n'écrit plus que l'origine, la destination et le motif (testé).
- [x] **18. Aucun test** pour la feature (datasource, repository, BLoC, écran). — Corrigé : le
  datasource, le repository et l'écran étaient déjà couverts au fil des points précédents. Il
  manquait le BLoC : `movement_bloc_test.dart` (chargement, création, modification, export ; succès
  et échec).
- [x] **19. Doc obsolète** : `docs/features/movement.md` décrit une ancienne architecture (controller,
  types en `String`, thème sombre, suppression de mouvements). — Corrigé : doc réécrite d'après le
  code actuel (sources, couches, BLoC, écran, tests).
