# Composant AppTable — reste à faire

État au 2026-11-03, après audit de `lib/cores/widgets/app_table.dart` et de ses 9 usages (clients,
crédits, dépenses, catégories de dépense, journal, mouvements, historique des ventes, articles de la
caisse, destinations de transfert). L'application n'a pas été lancée.

Ordre conseillé : d'abord le rechargement (1) et le clavier (2), qui touchent directement la caisse, puis
l'erreur (3) et la sélection (4), puis le reste.

## 🔴 Comportement

- [x] **1. La liste se vide à chaque rechargement** : `isLoading` remplace tout le corps par un spinner.
  Sur la caisse, chaque vente relance le chargement des articles (`SaleScreen` → `LoadProductsRequested`
  → `ProductLoading`) : la liste disparaît puis revient en haut, la position est perdue. Même défaut sur
  les 9 tableaux à chaque rafraîchissement. Garder les lignes sous une barre de progression, comme l'écran
  Caisse et le tableau de bord.
  — Corrigé : la table garde les dernières lignes reçues hors chargement et les affiche sous une barre de
  progression (les écrans n'ont rien à changer, même s'ils passent une liste vide) ; même arbre avec ou
  sans barre, la position de défilement est conservée ; spinner au premier chargement seulement. Testé.
- [x] **2. Lignes inaccessibles au clavier** : `GestureDetector` seul ; ni focus, ni flèches, ni Entrée.
  Impossible de choisir un article de la caisse sans souris. Seuls les boutons d'action
  (`AppTableAction`) prennent le focus, un par un, ligne après ligne.
  — Corrigé : une ligne cliquable prend le focus (Tab), s'active avec Entrée ou Espace, et les flèches haut
  / bas passent d'une ligne à l'autre (déplacement directionnel de Flutter) ; contour accent au focus. Les
  lignes non cliquables ne prennent pas le focus et gardent leur survol. Testé.
- [x] **3. Pas d'état d'erreur** : ni `error` ni `onRetry` ; les écrans passent une liste vide en cas
  d'échec et le tableau affiche « Aucune donnée » (point 3 de `ui-ux-audit.md`).
  — Corrigé : `error` et `onRetry` ; sans lignes précédentes, message et « Réessayer », sinon les lignes
  restent (échec d'une création, etc.). Branché sur la caisse, les clients (l'échec n'était pas reconstruit :
  spinner sans fin), les dépenses, les catégories et le journal ; mouvements et destinations déjà gérés.
  Puis historique des ventes et crédits, qui avaient le même spinner sans fin sur un échec du premier
  chargement. Les historiques de transferts n'utilisent pas `AppTable` (tableau maison, point 10). Testé
  (composant, historique des ventes).
- [x] **4. Sélection confondue avec le survol, comparée par égalité** : même fond et même barre accent
  pour une ligne sélectionnée et une ligne survolée ; dans l'historique des ventes, on ne sait plus quelle
  vente est ouverte quand la souris passe sur d'autres lignes. `selectedItem == items[i]` compare l'objet
  entier (Equatable) : une vente modifiée (paiement ajouté) n'est plus reconnue alors que le panneau reste
  ouvert. Comparer par identifiant.
  — Corrigé : ligne sélectionnée en fond accent clair avec la barre, survol et focus en fond éclairci (le
  focus garde son contour) ; `itemKey` reconnaît la sélection par identifiant, utilisé par l'historique des
  ventes (`s.id`) et les crédits (`c.id`). Testé.

## 🟠 Mise en page

- [x] **5. Montants alignés à gauche** : `AppTableColumn` n'a pas d'alignement ; les montants se
  comparent mieux alignés à droite. Deux écrans le contournent chacun par un `Align`.
  — Corrigé : `AppTableColumn.alignment` (cellule et en-tête) ; montants à droite dans l'historique des
  ventes, la caisse, les crédits et les dépenses ; la cellule de prix de la caisse ne s'aligne plus
  elle-même. Testé.
- [x] **6. Hauteur de ligne fixe** (`rowHeight`, 50 par défaut) : une cellule sur deux lignes est
  rognée. — Corrigé : `rowHeight` est une hauteur minimale, une cellule plus haute agrandit la ligne ;
  les cellules intrinsèques sont libérées en largeur seulement (`UnconstrainedBox`), le surplus coupé.
  Testé.
- [x] **7. États vides non différenciés** : titre par défaut « Aucune donnée » ; rien ne distingue « aucun
  élément » de « aucun résultat pour cette recherche ou ce filtre », chaque écran doit penser à passer
  `emptyTitle`. — Corrigé : `isFiltered` (« Aucun résultat », icône de recherche) et `onClearFilters`
  (bouton « Effacer les filtres ») ; branché sur la caisse (recherche), les clients (remplace un état
  maison avec un texte en dur) et l'historique des ventes (recherche, type, statut). Reste à brancher :
  dépenses (catégories, période), journal, mouvements. Testé (composant, caisse, historique).
- [x] **8. Pas de tri par colonne** (point 25 de `ui-ux-audit.md`). — Corrigé : `AppTableColumn.sortKey` ;
  un clic sur l'en-tête (ou Tab puis Entrée) trie par ordre croissant, un second inverse, flèche du sens
  actif ; le tri porte sur une copie (la liste de l'écran ne change pas). Date et montant triables dans
  l'historique des ventes et les dépenses. Testé (composant, historique).
- [x] **13. Largeur des colonnes : proportion (`flex`) seulement** : une date, un statut ou un montant
  prend une part de la largeur au lieu de la place dont il a besoin. Décidé : trois modes,
  `AppColumnWidth.fixed(px)`, `.intrinsic(min, max)` (contenu le plus large, mesuré sur l'en-tête et les
  50 premières lignes, borné par `max`, coupé avec « … » au-delà) et `.flex(n)` (part du reste) ; les
  colonnes flexibles rétrécissent les premières ; `flex:` reste accepté comme raccourci.
  — Corrigé : `AppColumnWidth` dans `app_table.dart` (testé : répartition, bornes, alignement en-tête /
  lignes). Tableaux migrés : dates, statuts, types, nombres et montants en intrinsèque (montants
  `min: 80, max: 160`), textes libres en flexible ; « Reste » des crédits (barre de progression) et le
  tableau des destinations (une colonne) restent flexibles.

## 🧹 Code

- [x] **9. Style d'en-tête en dur** : `TextStyle(fontSize: 10, w700, letterSpacing 0.8)`, identique au
  libellé d'`AppStatCard` ; en faire un token commun. — Corrigé : `AppTextStyles.columnLabel`, utilisé par
  l'en-tête d'`AppTable` (couleur accent pour le tri) et le libellé d'`AppStatCard`.
- [x] **10. Tableaux hétérogènes** : articles et utilisateurs en listes de cartes maison ; les panneaux de
  détail (vente, crédit) recomposent leurs propres en-têtes de colonnes. — Corrigé : variante
  `AppTable(compact: true)` pour le détail d'une vente (articles, paiements) ; composant `AppListTile`
  (ligne ou carte bordée, survol uniforme, focus clavier si `onTap`, `builder` mis en évidence aussi quand
  un bouton de la ligne a le focus) adopté par les articles, les utilisateurs, les promotions et les
  transferts. Les actions d'un article, construites seulement au survol, sont désormais atteignables au
  clavier (visibles au focus) ; plus de curseur « main » trompeur sur la carte. Reste : le détail d'un crédit
  (lignes dépliables, non gérées par `AppTable`). Testé (composants, liste des articles) ; utilisateurs,
  promotions et transferts n'ont pas de test d'écran.
- [x] **11. Accessibilité** : aucune `Semantics` ; les lignes cliquables ne sont pas annoncées comme des
  boutons. — Corrigé : chaque ligne d'`AppTable` est un nœud, bouton si cliquable, avec son état
  sélectionné ; les en-têtes triables sont des boutons qui annoncent le sens du tri ; `AppListTile` est un
  bouton s'il est cliquable. Testé.
- [x] **12. Tests** : seul `AppTableAction` est testé (`app_table_action_test.dart`) ; rien sur `AppTable`
  (chargement, vide, sélection, clic sur une ligne). — Corrigé au fil des points 1 à 13 :
  `app_table_test.dart` (20 tests) couvre la répartition des largeurs (fixe, intrinsèque bornée,
  flexible), l'alignement en-tête / lignes, le premier chargement et le rechargement (lignes et défilement
  gardés), l'échec (avec et sans lignes précédentes), le clavier (Tab, flèches, Entrée ; ligne non
  cliquable sans focus), la sélection par identifiant, l'alignement à droite, la hauteur minimale, le tri,
  l'état vide filtré, la variante compacte et l'accessibilité ; `app_list_tile_test.dart` couvre
  `AppListTile`.
