# Caisse — reste à faire

État au 2026-10-01, après les corrections de la feature (signe du net, ventilation par mode de paiement,
accès admin, filtre SQL, plage de dates personnalisée, filtre de dates partagé).

Ordre conseillé : 1, puis 2, 3 et 5. La clôture de caisse (4) est facultative et demande une conception à part.

## 🔴 Bug

- [x] **1. Spinner sans fin si le chargement échoue.** — Corrigé : message + bouton « Réessayer »
  (relance sur la période en cours).
  Le corps de l'écran ne se reconstruit pas sur `CashierFailure`
  (`lib/features/cashier/presentation/views/cashier_screen.dart`, `buildWhen` de `_buildBody`).
  Le message d'erreur s'affiche, puis le spinner tourne indéfiniment, sans bouton « Réessayer ».
- [x] **20. `sales.payment_method` jamais écrit** (hors caisse) : `SaleLocalDatasource.create` n'insère
  pas la colonne, quel que soit le type de vente ; `Sale.paymentMethod` relu depuis la base est donc
  toujours null. Le mode n'existe que dans `payments` (ventes) et `expenses` (remboursements).
  — Corrigé : la colonne est écrite à la création (testé). Les ventes déjà enregistrées restent à null.

## 🟠 Fonctionnel

- [x] **2. Récapitulatif de la période** en haut de l'écran : encaissements, dépenses, net et espèces
  attendues sur la période filtrée. — Fait : 5 `AppStatCard` (remboursements inclus) dans
  `CashierSummaryBar`, calculées par `CashierS ummary.fromEntries` (`cores/models/`, testé).
- [x] **3. Espèces attendues sur la carte du jour**, et pas seulement dans le panneau de détail.
  — Fait : 5e colonne « En caisse » sur `CashierCard` (libellé court pour tenir dans 110 px).
- [x] **4. Clôture de caisse** *(facultatif)* : saisie des espèces comptées, écart avec les espèces
  attendues, validation horodatée, ticket Z. La caisse doit rester utilisable sans clôture ; demande
  une conception à part. — Fait (spec `docs/specs/2026-10-24-cloture-caisse.md`) : écran « Clôture de
  caisse » ouvert à tous, blocage tant que la caisse de la veille n'est pas clôturée, ticket Z 80 mm ;
  l'écran Caisse liste la caisse en cours, les caisses clôturées (Z n°…, badge « Juste » / « Écart »)
  puis les jours d'avant la mise en service, avec l'instantané et la réimpression du ticket Z (testés).
- [x] **5. « Ce mois-ci » par défaut** au lieu de charger tout l'historique au premier affichage.
  — Fait : filtre initial `DatePreset.thisMonth`, premier chargement dans `initState` avec ses bornes.
- [x] **6. Mode de paiement des dépenses.** Les espèces attendues supposent que toutes les dépenses et
  tous les remboursements sont payés en espèces. À confirmer ; sinon, enregistrer le mode de paiement
  des dépenses et l'utiliser dans `CashierEntry.cashBalance`. — Fait (pas toujours en espèces) :
  migration v12 (`expenses.payment_method`, `'cash'` par défaut), champ dans le formulaire de dépense,
  choix du mode en mode remboursement (Espèces présélectionné), `cashBalance` ne retire que les sorties
  en espèces (`cashExpense`, `cashRefund`).
- [x] **21. Synchronisation du mode de paiement des dépenses** : `sync_service` envoie la table
  `expenses` entière, donc la nouvelle colonne `payment_method` aussi. Vérifier que l'API l'accepte et
  la stocke. — Spec transmise au backend : `docs/backend/2026-10-09-sync-mode-de-paiement.md`.
  Confirmé par le backend (`docs/2026-10-09-spec-api-postes.md`, section 1) : validé, stocké, mis à
  jour ; `sales.payment_method` aussi.

## 🟡 Confort

- [x] **7. Garder la liste pendant un rafraîchissement** au lieu de la remplacer par le spinner.
  — Corrigé : la dernière liste reste affichée sous une barre de progression fine (spinner seulement
  au premier chargement et après un échec) ; le nombre de jours reste aussi affiché. À couvrir par
  les tests d'interface du point 14.
- [x] **8. Navigation au clavier** : `CashierCard` et `AppFilterChip` utilisent `GestureDetector`, sans
  focus. Passer par `InkWell` ou `FocusableActionDetector`. — Corrigé avec `FocusableActionDetector`
  (`InkWell` serait masqué par le fond opaque) : Tab, Entrée/Espace, bordure accent au focus ; Suppr
  efface la plage sur la puce (testés).
- [x] **29. `AppTableAction` inaccessible au clavier** : `GestureDetector` sans focus ; les actions des
  tables (modifier, supprimer) et la croix du panneau de détail de la caisse ne sont pas atteignables
  avec Tab. — Corrigé : `FocusableActionDetector`, Entrée/Espace, bordure accent au focus (testé).
- [x] **30. Lignes cliquables d'`AppTable` inaccessibles au clavier** : `_AppTableRow` utilise un
  `GestureDetector` sans focus quand `onTap` est fourni (ex. sélection d'une vente dans l'historique).
  — Fait : point 2 de `app-table.md` (Tab, flèches, Entrée ou Espace, contour au focus).
- [x] **9. Largeur à 1366 px** : avec le panneau de détail (460 px) ouvert et les 5 colonnes de 110 px
  de la carte, la date peut être tronquée (aggravé par le point 3 : +134 px). — En réalité la ligne
  débordait de 46 px. Corrigé : sous 850 px, la carte passe sur deux lignes (date au-dessus, montants
  élastiques en dessous) ; testé à 1094 et 618 px.
- [x] **10. Écran vide** : indiquer le filtre actif et proposer de l'effacer. — Corrigé : rappel de la
  période (`DateFilter.label`, aussi utilisé par `AppDateFilterBar`) et bouton « Effacer le filtre »
  (testés).
- [x] **11. Sélecteur de période en anglais** : ajouter `flutter_localizations` et la locale `fr_FR`
  dans `main.dart` (corrige aussi le sélecteur de dates des promotions). — Corrigé. Effet de bord :
  `intl` redescend de 0.20.3 à 0.20.2 (version imposée par le SDK via `flutter_localizations`).
- [x] **15. Erreur de chargement affichée deux fois** : snackbar du `BlocListener` + message au centre
  de l'écran (depuis le point 1). Retirer la snackbar pour `CashierFailure`. — Corrigé : snackbar retirée.
- [x] **17. Nombre de jours périmé après un échec** : `_DayCount` (`cashier_header.dart`) ne se
  reconstruit pas sur `CashierFailure` et garde l'ancien nombre affiché. — Corrigé : le nombre est
  masqué sur échec.
- [x] **18. Montant négatif peu visible dans le récapitulatif** : `AppStatCard` n'affiche la couleur que
  sur l'icône ; un net ou des espèces attendues négatifs gardent un montant de couleur neutre.
  — Corrigé : paramètre optionnel `valueColor` sur `AppStatCard` (testé), rouge si négatif.
- [x] **19. Couleur du net incohérente** : vert (`success`) sur `CashierCard`, bleu (`accent`) dans le
  panneau de détail. — Corrigé : vert partout (carte, récapitulatif, panneau) ; le bleu reste réservé
  aux espèces attendues.
- [x] **25. Écran des dépenses vidé après un échec** : sur `ExpenseFailure`, `_fromState` renvoie une
  liste vide ; un échec de création ou de suppression affiche l'état « Aucune dépense » à la place de
  la liste existante (`expense_screen.dart`). — Corrigé : la dernière liste chargée reste affichée
  (non couvert par un test d'interface).
- [x] **22. Mode de paiement des dépenses non affiché** : ni dans la table des dépenses, ni dans le
  panneau de détail de la caisse, ni dans l'export Excel des dépenses. — Corrigé : colonne « Moyen de
  paiement » dans la table et l'export, ligne sous la catégorie dans le panneau de détail.
- [x] **27. Remboursements modifiables depuis la table des dépenses** : la suppression est masquée pour
  `isRefund`, mais pas la modification. Modifier le montant désynchronise la dépense de sa vente
  `refund` (`expense_table.dart`, `actionsBuilder`). — Corrigé : bouton de modification masqué.
- [x] **28. Icônes d'action décalées** : dans la table des dépenses, l'emplacement vide qui remplace un
  bouton fait 24 px alors qu'un `AppTableAction` en fait 30 ; pour un non-admin, l'icône de
  modification est décalée de 6 px par rapport aux lignes d'un admin. — Corrigé : constante
  `AppTableAction.size` (30) utilisée par le bouton et par les emplacements vides.

## 🧹 Code

- [x] **12. Format de date dupliqué** (« Lundi 1 octobre 2026 », majuscule recalculée) dans
  `cashier_card.dart` et `cashier_detail_panel.dart` : extraire un helper dans `Convert`. — Corrigé :
  `Convert.dayToDisplay` (testé).
- [x] **13. Textes inutilisés dans `AppTexts`** : `cashierFilterStart`, `cashierFilterEnd`,
  `cashierFilterButton`, `cashierFilterApply`, `cashierFilterTitle`, `cashierExportSummary`,
  `cashierNumber`, `cashierSubtitle`, `cashierLoading`. — Corrigé : supprimés, ainsi que
  `cashierExportButton`, lui aussi inutilisé.
- [x] **14. Tests d'interface de l'écran** (le BLoC, le datasource, le repository et les filtres sont
  déjà testés). — Fait : `cashier_screen_test.dart` (accès non-admin, chargement du mois en cours,
  échec et « Réessayer », période vide et effacement du filtre, rafraîchissement, panneau de détail),
  en plus des tests de `CashierCard` et `CashierEmptyState`.
- [x] **16. Texte « Réessayer » dupliqué** : `cashierRetry` et `dashboardRetry` ont la même valeur ;
  `launch_screen.dart` l'écrit en dur. Envisager un texte commun dans `AppTexts`. — Corrigé :
  `AppTexts.retry`, utilisé par la caisse, le tableau de bord et l'écran de lancement.
- [x] **23. `ExpenseRepositoryImpl` sans gestion d'erreur** : `getAll`, `create`, `update` et `delete`
  laissent remonter les exceptions SQLite au lieu de retourner une `DatabaseFailure`. — Corrigé
  (try/catch → `DatabaseFailure`, testé).
- [x] **24. `ExpenseRemoteDatasource` inutilisé** : enregistré nulle part dans la DI, appelé nulle part.
  — Corrigé : supprimé, ainsi que les 5 autres datasources distants inutilisés (dashboard, client,
  sale, movement, product). Seul `TransferRemoteDatasource` reste.
- [x] **26. Endpoints inutilisés dans `ApiEndpoints`** (après le point 24) : seuls `ping`, `sync`, `login`
  et les trois `transfer*` sont encore référencés. `logout`, `me`, `saleStore`, `expense*`,
  `dashboard`, `paymentStore`, `movement*`, `client*` et `product*` ne le sont plus. — Corrigé :
  endpoints inutilisés supprimés.
