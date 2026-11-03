# Tableau de bord — reste à faire

État au 2026-11-03, après audit du tableau de bord : requêtes dans
`lib/features/dashboard/data/datasource/dashboard_local_datasource.dart`, dépôt, modèle `DashboardData`
(`lib/cores/models/dashboard_data.dart`) et écran `lib/features/dashboard/presentation/views/dashboard_screen.dart`,
comparés au schéma SQLite et à la création des ventes (`sale_local_datasource.dart`). L'application n'a
pas été lancée.

Ordre conseillé : d'abord la décision sur la période (5), qui touche toutes les requêtes, puis les
chiffres faux (1 à 4), puis l'interface et le code.

## 🔴 Chiffres faux ou trompeurs

- [x] **1. « Encaissé » compte deux fois chaque vente au comptant** : `_totalEncaisse` additionne le
  `total` des ventes `type = 'sale'` et toute la table `payments`, alors que chaque vente au comptant crée
  déjà son paiement (depuis `108bfbd`). Une vente de 10 000 donne 20 000 encaissés. Les remboursements
  (sortie de caisse) ne sont pas déduits.
  — Corrigé : paiements de la journée (une seule fois) moins les remboursements de la journée (dépenses
  liées à une vente), comme `CashierEntry.payment` et `refund`. Test SQLite.
- [x] **2. « Chiffre d'affaires » ajoute les remboursements** : `SUM(total)` sur toutes les ventes, et le
  total d'un remboursement est positif ; vendu 10 000 puis remboursé 10 000 donne 20 000 au lieu de 0. Même
  défaut dans le graphique mensuel (`_monthlyStats`).
  — Corrigé : remboursements comptés en négatif (`_signedTotal`) dans la carte et le graphique. Test
  SQLite.
- [x] **3. « Ventes » compte les remboursements** : `COUNT(*)` sur toute la table `sales` (crédits
  compris, ce qui se défend ; remboursements, non).
  — Corrigé : seules les ventes et les ventes à crédit sont comptées. Test SQLite.
- [x] **4. « Stock faible » différent de « En alerte » des statistiques articles** : le tableau de bord
  exige `alert_threshold > 0`, `Product.isLowStock` compte aussi un article à stock nul ou négatif avec un
  seuil de 0. Deux nombres pour la même notion.
  — Corrigé : le tableau de bord applique la règle de `Product.isLowStock`, utilisée partout ailleurs
  (liste, statistiques, caisse) : rupture comprise. Test SQLite comparé au modèle.
- [x] **5. Date du jour sur des chiffres de tout l'historique** : l'en-tête affiche la date du jour, mais
  toutes les cartes et les dernières ventes portent sur tout l'historique depuis l'installation (seules
  les « Meilleures ventes » sont sur le mois en cours). Choisir : chiffres du jour, ou filtre de période
  comme ailleurs (décision à prendre).
  — Décidé : chiffres du jour. Corrigé : les flux (« Ventes du jour », « CA du jour », « Encaissé du
  jour ») portent sur la journée (`DatePreset.today`) ; les états (clients, crédits en attente, stock
  faible) restent les valeurs actuelles ; « Meilleures ventes » reste sur le mois en cours (libellé) et
  « Dernières ventes » sur les cinq dernières. Formules inchangées (points 1 à 3). Tests SQLite des bornes
  du jour.

## 🟠 Interface

- [x] **6. Client jamais affiché dans « Dernières ventes »** : `_recentSales` lit la table `sales` seule,
  `sale.client` est toujours `null` ; la branche qui affiche le nom ne sert jamais.
  — Corrigé : les clients des cinq dernières ventes sont lus en une requête et rattachés. Test SQLite.
- [x] **7. Trous dans la grille** : pour un non-administrateur, CA et Encaissé sont remplacés par deux
  emplacements vides ; la deuxième ligne a toujours deux emplacements vides.
  — Corrigé : la grille part des cartes visibles et les répartit en rangées pleines (administrateur :
  3 + 3 ; autres rôles : 4 sur une rangée). Test d'écran (`dashboard_screen_test.dart`).
- [x] **8. Cartes non cliquables** : « Stock faible » pourrait ouvrir les articles filtrés sur les
  alertes, « Crédits en attente » l'écran Crédits, une dernière vente son détail.
  — Corrigé : « Crédits en attente » ouvre `/credits`, « Stock faible » ouvre la liste des articles filtrée
  (`AppRoutes.productsLowStock`, paramètre lu par le routeur) ; cartes focusables (Tab, Entrée), chevron et
  bordure au survol. Tests d'écran. Le détail d'une dernière vente reste à faire (point 15).
- [x] **9. Graphique non identifié** : même titre « Statistiques » que la section du dessus ; ni ce qu'il
  mesure (CA mensuel), ni l'année, ni axe de valeurs.
  — Corrigé : titre « Chiffre d'affaires mensuel <année> », axe des montants à gauche (quatre
  graduations). Test d'écran.
- [x] **10. Rafraîchissement et erreur** : tout l'écran passe au spinner pendant le rechargement ; le
  dépôt transforme une erreur SQLite en `UnknownFailure` (message générique) au lieu de
  `DatabaseFailure` comme les autres dépôts.
  — Corrigé : les derniers chiffres restent affichés sous une barre de progression pendant un
  rechargement (comme l'écran Caisse) ; le dépôt renvoie `DatabaseFailure`. Tests d'écran et du dépôt.
- [x] **15. Dernière vente → détail** : un clic sur une ligne de « Dernières ventes » n'ouvre rien.
  L'historique des ventes est un onglet réservé aux administrateurs de `/sales`, filtré sur le mois par
  défaut, et ne sait pas ouvrir une vente précise : prévoir un paramètre de route (onglet et vente
  sélectionnée) et décider du comportement pour un caissier.
  — Décidé : administrateurs seuls, comme l'historique ; pour un caissier, la ligne reste non cliquable.
  Corrigé : les cinq dernières ventes sont chargées complètes (lignes, paiements, client) ; un clic (ou Tab
  puis Entrée) ouvre `SaleDetailPanel` dans une fenêtre, avec la réimpression du ticket (échec signalé).
  Pas de route : le détail s'ouvre sans quitter le tableau de bord. Tests SQLite et d'écran.

## 🧹 Code

- [x] **11. `_StatCard` duplique `AppStatCard`** à l'identique.
  — Corrigé : `_StatCard` supprimé ; `AppStatCard` reçoit `onTap` (focus clavier, chevron, bordure au
  survol). Les cartes du tableau de bord perdent leur ombre portée, comme celles des autres écrans.
- [x] **12. Textes en dur** : `'crédit${…}'`, `'article${…}'`, mois du graphique (`'Jan'`, `'Fév'`…).
  — Corrigé : `AppTexts.dashboardCreditsValue`, `dashboardLowStockValue` ; mois du graphique lus dans
  `AppTexts.clockMonths` (même liste, déjà présente). Test d'écran.
- [x] **13. Styles hors tokens** : six `TextStyle(` en dur, couleurs du podium or / argent / bronze (déjà
  relevé au point 16 de `ui-ux-audit.md`).
  — Corrigé : couleurs du podium en tokens (`AppColors.rankGold`… `rankBronzeBorder`), nouveau style
  `AppTextStyles.badge` (pastilles, mois de l'axe), montants en `amountXs` ; plus aucun `TextStyle(` ni
  `Color(0x…)` dans l'écran. Petits écarts visuels : quantité et info-bulle du graphique en chasse fixe.
- [x] **14. Tests** : aucun test du BLoC, de l'écran ni des cartes ; seule la requête des meilleures
  ventes est testée (`dashboard_local_datasource_test.dart`). Les erreurs 1 à 3 se seraient vues avec une
  vente et un remboursement de test.
  — Corrigé : requêtes (`dashboard_local_datasource_test.dart`, une vente et un remboursement par
  indicateur), dépôt, BLoC (`dashboard_bloc_test.dart`) et écran (`dashboard_screen_test.dart` : grille
  selon le rôle, cartes cliquables et clavier, valeurs, graphique, rafraîchissement, échec).

## Ce qui a été mal fait

- **Indicateurs écrits table par table, sans définition des notions.** Chaque carte a son SQL, sans
  définition commune de « vente », « chiffre d'affaires », « encaissé ». L'écran Caisse et la clôture ont
  ces définitions, testées ; le tableau de bord ne les reprend pas.
- **Aucune période dès le départ**, comme les statistiques des articles avant leur correction.
