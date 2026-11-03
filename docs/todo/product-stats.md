# Statistiques des articles — reste à faire

État au 2026-11-03, après audit de l'onglet « Statistiques » de l'écran Articles (administrateurs) :
`lib/features/product/presentation/views/product_stats.dart`, requêtes dans
`lib/features/product/data/datasource/product_local_datasource.dart` (`getSalesByProduct`,
`getLowMovementProducts`).

Ordre conseillé : les chiffres faux (1 à 4, avec un filtre de période), puis l'architecture (12), qui
rend le reste testable, puis l'interface.

## 🔴 Chiffres faux ou trompeurs

- [x] **1. Plus / moins vendus regroupés par nom** (`GROUP BY si.product_name`) et non par article : un
  article renommé apparaît en deux lignes, deux articles homonymes sont additionnés, les articles
  supprimés restent classés.
  — Corrigé : regroupement par `product_id`, nom actuel lu dans `products`, articles supprimés exclus ;
  `ProductSalesStat` porte l'identifiant de l'article. Tests SQLite (renommé, homonymes, supprimé).
- [x] **2. « Moins vendus » ignore les articles jamais vendus** : la requête part des lignes de vente ;
  un article sans aucune vente, le vrai « moins vendu », n'apparaît pas.
  — Corrigé : la requête part de `products` (jointures externes) ; « Moins vendus » inclut les articles
  à 0, « Plus vendus » ne garde que les articles vendus au moins une fois. Tests SQLite.
- [x] **3. Remboursements non déduits** : `s.type != 'refund'` écarte les remboursements au lieu de
  retrancher leurs quantités ; un article vendu 10 fois puis remboursé 10 fois reste « 10 vendus ».
  — Corrigé : quantité nette = ventes et crédits − remboursements ; un article à 0 net sort des « Plus
  vendus ». Tests SQLite.
- [x] **4. Aucune période** : classements calculés sur tout l'historique depuis l'installation. Ajouter
  le filtre de dates commun (`AppDateFilterBar`, « Ce mois-ci » par défaut), comme l'historique des
  ventes et la caisse.
  — Corrigé : `AppDateFilterBar` au-dessus des panneaux, « Ce mois-ci » par défaut ; la période va de
  l'écran au datasource (`from` inclus, `to` exclu), sans filtre sur tout l'historique. Seuls les
  classements de ventes en dépendent : « En alerte » et « Faible taux de mouvement » restent hors période
  (voir point 6). Tests SQLite des bornes, du dépôt et du BLoC.
- [x] **5. « Valeur du stock » au prix de vente** : le modèle n'a pas de prix d'achat ; le libellé laisse
  croire à une valeur comptable, et un stock négatif fait baisser le total. Renommer (« Valeur au prix de
  vente ») et ignorer les stocks négatifs, ou ajouter un prix d'achat (décision à prendre).
  — Décidé : prix d'achat facultatif. Corrigé : colonne `products.purchase_price` (migration v20, null
  pour les articles existants), champ « Prix d'achat » (facultatif) dans le formulaire, colonne dans
  l'export Excel. Deux cartes : « Valeur au prix d'achat » (articles qui en ont un, « N articles sans prix
  d'achat » en dessous) et « Valeur au prix de vente » ; stocks nuls ou négatifs ignorés (`StockValue`,
  testé). Le backend ignore le champ à la synchronisation : demande dans
  `docs/backend/2026-11-03-sync-prix-achat.md`.
- [x] **6. « Faible taux de mouvement »** : un article créé il y a moins de 30 jours, sans mouvement, est
  classé dormant ; seuils (30 jours, moins de 3 mouvements) en dur et invisibles ; `date('now')` est en
  UTC alors que les dates sont enregistrées en heure locale.
  — Corrigé : un article créé dans les 30 derniers jours n'est plus signalé ; limite calculée en Dart en
  heure locale (plus de `date('now')`) ; seuils nommés (`ProductStats.lowMovementDays`,
  `lowMovementMaxMovements`) et affichés sous le titre du panneau (`AppStatsPanel.subtitle`). Tests
  SQLite (ancien, récent, limite, sans stock).
- [x] **15. « Plus vendus » du tableau de bord : mêmes défauts** (`_topProducts` dans
  `dashboard_local_datasource.dart`) : regroupé par nom, sans période, et les remboursements y sont
  comptés comme des ventes (aucun filtre sur `sales.type`). À aligner sur la requête corrigée des
  statistiques.
  — Décidé : mois en cours ; requête recopiée (pas de dépendance entre features). Corrigé : regroupement
  par article sous son nom actuel, remboursements déduits, articles supprimés exclus, mois en cours
  (« Meilleures ventes · Ce mois-ci », « Aucune vente ce mois-ci » si vide). Les autres indicateurs du
  tableau de bord restent sur tout l'historique. Tests SQLite.

## 🟠 Interface

- [x] **7. Erreurs avalées** : `result.fold((_) {}, …)` ; en cas d'échec, la liste ne s'affiche jamais,
  sans message. Le paramètre `loading` d'`AppStatsPanel` n'est jamais utilisé (liste nulle = liste vide).
  — Corrigé par le point 12 : chargement affiché, échec affiché avec « Réessayer ». Le paramètre
  `loading` reste inutilisé (le chargement est géré au-dessus des panneaux).
- [x] **8. Pas d'état vide** : sans ventes ni alerte, quatre cartes puis un grand vide.
  — Corrigé : les quatre panneaux restent affichés ; vides, ils le disent (« Aucune vente sur la
  période », « Aucun article en alerte de stock »…) via `AppStatsPanel.emptyMessage` (testé).
- [x] **9. Pas de rafraîchissement** : listes calculées une seule fois à l'ouverture de l'onglet, pas de
  bouton « Rafraîchir ».
  — Corrigé : `AppRefreshButton` à droite du filtre de période ; recharge les articles (cartes, alertes)
  et les indicateurs de la période choisie.
- [x] **10. Classement par quantité seulement** : pas de chiffre d'affaires par article.
  Décidé : chiffre d'affaires de la ligne = sous-total de la ligne − part de la remise globale de la vente
  (`sales.discount`) au prorata, remboursements déduits ; la somme par article égale le total des ventes.
  — Corrigé : `ProductSalesStat.revenue` calculé en SQL (sous-total de ligne ramené au `sales.total` de
  la vente, au prorata ; remboursements déduits), affiché sur chaque ligne à côté des unités ; puces « Par
  quantité » / « Par chiffre d'affaires » pour le critère des deux classements (`ProductSalesSort`, de
  l'écran au datasource). Tests SQLite (prorata, somme = total, remboursement, ordre).
- [x] **11. « Prix moyen »** : moyenne simple des prix catalogue, peu exploitable. — Retiré au point 5 :
  sa place va à la carte « Valeur au prix d'achat ».

## 🧹 Code

- [x] **12. Architecture non respectée** : l'écran appelle `sl<GetBestSellers>()` et les autres cas
  d'usage directement dans `initState`, sans BLoC ; le domaine renvoie des `Map<String, dynamic>`
  (`row['quantity_sold']` analysé à la main) au lieu de modèles. — Corrigé : modèles
  `ProductSalesStat` et `ProductStats` (`domain/models/`), un seul cas d'usage `GetProductStats`
  (remplace `GetBestSellers`, `GetWorstSellers`, `GetLowMovementProducts`), `ProductStatsBloc`
  (chargement, chargé, échec) fourni par l'onglet. Requêtes inchangées (points 1 à 4). Tests du BLoC et
  du dépôt.
- [x] **13. Textes en dur** : `'$qty unité${…}'` (deux fois). — Corrigé : `AppTexts.productStatsUnits`.
- [x] **14. Tests** : aucun test des requêtes de statistiques ni de l'écran (seuls les échecs du
  repository sont couverts).
  — Corrigé : requêtes (SQLite), dépôt, BLoC et valeur du stock testés au fil des points 1 à 13 ; écran
  testé (`product_stats_view_test.dart`) : premier chargement (mois en cours, par quantité), cartes,
  panneaux et états vides, échec puis « Réessayer », tri par chiffre d'affaires, « Rafraîchir ».

## Ce qui a été mal fait

- **Requêtes écrites sur l'historique brut, sans modèle de la donnée.** Le regroupement par nom vient
  de `sale_items.product_name` (nom figé au moment de la vente) pris comme identifiant ; le « moins
  vendu » part des ventes au lieu des articles ; le remboursement est filtré au lieu d'être soustrait.
  Chaque requête a été pensée isolément, sans définir ce que « vendu » veut dire.
- **Aucune période dès le départ.** Les autres écrans (ventes, caisse) ont eu le même défaut et l'ont
  corrigé (« Ce mois-ci » par défaut) ; les statistiques n'ont pas suivi.
- **Couches court-circuitées.** Un `StatefulWidget` qui appelle trois cas d'usage et garde les résultats
  dans des champs nullables : pas d'état de chargement, pas d'erreur, pas de rechargement, rien de
  testable. Les données brutes (`Map`) traversent le domaine jusqu'au widget.
- **Indicateurs choisis parce qu'ils étaient faciles à calculer**, pas parce qu'ils répondent à une
  question du gérant : prix moyen, valeur au prix de vente sans le dire.
- **Pas de tests** : les erreurs 1 à 3 se seraient vues avec trois ventes de test.

## Pistes d'amélioration

- **Modèle `ProductSalesStat`** (article, quantité nette vendue, chiffre d'affaires, nombre de ventes)
  calculé par article (`product_id`), sur une période, remboursements déduits, en partant de `products`
  pour inclure les articles jamais vendus.
- **`ProductStatsBloc`** (chargement, chargé, échec, période) comme les autres écrans ; un seul
  chargement qui renvoie tous les indicateurs de la période.
- **Indicateurs utiles au gérant** :
  - chiffre d'affaires par article et part du total (classement « 80/20 ») ;
  - rotation du stock : quantité vendue sur la période / stock moyen, ou nombre de jours de stock
    restant au rythme actuel (« rupture dans 5 jours ») ;
  - articles dormants : en stock, aucune vente depuis N jours (date de dernière vente affichée) ;
  - ruptures : articles à stock nul ou négatif, avec leur dernière vente ;
  - remises : montant des remises par article (lignes et promotions).
- **Lien vers l'article** : un clic sur une ligne ouvre ses mouvements (`/products/:id/movements`).
- **Export Excel** des statistiques de la période, comme les ventes et la caisse.
- **Prix d'achat** (optionnel, migration) : marge par article et valeur réelle du stock ; à décider
  avec l'utilisateur.
