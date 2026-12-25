# Audit UX / UI — reste à faire

État au 2026-11-03, après lecture du code (thème `cores/themes/`, shell, widgets de `cores/widgets/`,
caisse, clôture, tableau de bord, connexion) et mesures sur l'ensemble de `lib/`. L'application n'a
pas été lancée : les points visuels sont à confirmer à l'écran.

Ordre conseillé : d'abord la lisibilité et les blocages (1 à 4), puis le flux caisse (5 à 9), puis
l'harmonisation des boutons et des snackbars (13, 14), puis le reste.

## 🔴 Critique

- [x] **1. Contraste insuffisant sur les actions principales** : texte blanc sur `success` `#34C984`
  ≈ 2,1:1, sur `warning` `#F7A94F` ≈ 2,0:1, sur `accent` `#4F8EF7` ≈ 3,2:1 (WCAG AA : 4,5:1). Le
  bouton « Valider » de la caisse (`sale_cart_panel.dart`) prend ces couleurs selon le mode. Même
  problème pour `textMuted` `#94A3B8` sur blanc (≈ 2,6:1) : dates, badges boutique / utilisateur de
  la barre du haut, placeholders. Prévoir des teintes foncées pour le texte et les fonds pleins, et
  garder les teintes actuelles pour les fonds « soft ». — Corrigé : accent `#2563EB`, success `#15803D`,
  warning `#B45309`, danger `#DC2626`, textMuted `#64748B` (toutes ≥ 4,5:1 avec le blanc) ; fonds
  « soft » inchangés. Test de contraste (`app_colors_test.dart`). `info` (`#5F8EF7`, icône du snackbar
  d'information) n'a pas été modifié. Rendu non vérifié dans l'app lancée.
- [x] **2. Blocage de clôture sans explication** : avec une caisse de la veille non clôturée,
  `appRedirect` (`app_router.dart`) renvoie toute route vers `/closure`, mais aucun texte ne dit
  pourquoi (rien sur « la veille » dans `AppTexts`). Les clics dans la barre latérale semblent sans
  effet. Ajouter un bandeau explicatif sur l'écran de clôture et, idéalement, griser les autres
  entrées. — Corrigé : bandeau « Clôture de la veille à faire » en tête de l'écran de clôture, tant que
  `ClosureGuard.pending` est vrai (il disparaît à la validation). Testé. Pas fait : griser les autres
  entrées de la barre latérale.
- [x] **3. Échec de chargement affiché comme une liste vide** : sur `ProductFailure`, le tableau reçoit
  `[]` et affiche « Aucune donnée » (`sale_product_panel.dart`) ; seul un snackbar passager signale
  l'erreur. « Réessayer » n'existe que sur 5 écrans (tableau de bord, clôture, historique caisse,
  lancement, mouvements) : manque sur articles, clients, dépenses, transferts, etc.
  En partie fait (point 3 de `app-table.md`) : erreur et « Réessayer » dans `AppTable`, branchés sur la
  caisse, les clients, les dépenses, les catégories, le journal, l'historique des ventes et les crédits.
  Puis les écrans sans `AppTable` : `AppErrorState` (extrait d'`AppTable`) sur les articles, les
  promotions, les utilisateurs, les serveurs, les sauvegardes, les transferts (envoyés, reçus, boutiques)
  et le choix du client de la caisse. Les serveurs restaient bloqués sur le chargement après un échec.
  Articles, promotions, serveurs et choix du client gardent leur liste si une autre opération échoue.
  Testé (`load_failure_test.dart`, `sale_cart_panel_test.dart`) ; pas vérifié dans l'app lancée.
  Deux anomalies vues en passant, corrigées ensuite et testées (`load_failure_test.dart`,
  `transfer_bloc_test.dart`) : message et « Réessayer » sous les champs de choix des formulaires d'envoi de
  transfert et de promotion (`AppFieldLoadError`) ; un transfert reçu ne vide plus l'onglet « Envoyés »
  (les reçus ne se rechargent seuls que s'ils sont affichés).
  Anomalie vue, non traitée : en changeant très vite d'onglet dans les transferts, la réponse de l'onglet
  quitté peut arriver en dernier et vider l'onglet affiché.
- [x] **4. Formulaires fermés par un clic hors du dialog** : aucun `barrierDismissible: false` ni
  `PopScope` dans le projet ; un clic à côté d'un formulaire (article, dépense, transfert, paiement)
  perd la saisie sans avertissement. — Corrigé : `barrierDismissible: false` sur les 12 fenêtres de
  saisie (client, dépense, catégorie, mouvement, paiement, article, promotion, remise, serveur, jeton,
  envoi de transfert, utilisateur) ; les sélecteurs (client, articles) et le détail de vente restent
  fermables d'un clic. Échap, que `barrierDismissible: false` désactivait aussi, est rétabli : les 12
  fenêtres passent par `showFormDialog` (`cores/widgets/app_form_dialog.dart`), qui bloque le clic à
  côté et ferme sur Échap, même quand un champ a le focus. Testé.

## 🟠 UX

- [x] **5. Bouton « Valider » grisé sans raison affichée** : mode de paiement non choisi, client
  manquant en crédit, parts différentes du total. Afficher ce qui manque au-dessus du bouton. — Corrigé :
  raison affichée au-dessus du bouton (mode de paiement, client, acompte trop élevé, reste à répartir ou
  excédent des parts, part sans montant) ; rien quand le panier est vide. Testé.
- [x] **6. Remboursement validé par F12 sans confirmation**, alors qu'il remet du stock et sort des
  espèces. — Corrigé : bouton et F12 ouvrent une confirmation qui rappelle le montant ; le panier est relu
  à la confirmation. Testé (au passage, la valeur de repli `SaleEvent` du test est enregistrée dans
  `setUpAll`, elle dépendait de l'ordre des tests).
- [x] **7. Liste d'articles de la caisse inaccessible au clavier** : les lignes d'`AppTable` ne
  prennent pas le focus (ni flèches, ni Entrée) ; `_AddProductButton` et les croix d'effacement des
  champs de recherche (`GestureDetector`) non plus.
  Lignes : point 2 de `app-table.md`. — Corrigé ensuite : `_AddProductButton` focusable (Entrée ou
  Espace, contour au focus, info-bulle « Ajouter au panier ») ; croix d'effacement d'`AppSearchField` et
  de la recherche de la caisse en `IconButton` (« Effacer la recherche »). Testé (caisse) ;
  `AppSearchField` n'a pas de test.
- [x] **8. Raccourcis caisse incomplets** : pas d'Échap pour vider la recherche, pas de touches pour
  les modes de paiement ni de quantité rapide (`3*code`). F12 n'est visible qu'en info-bulle : l'écrire
  sur le bouton. En partie fait : Échap vide la recherche de la caisse (le focus y reste) ; « F12 » écrit
  sur le bouton Valider. Testé. Puis, décidé le 2026-12-25 : F1 à F5
  choisissent Espèces, Carte, Nita, Amana, Wave (écrits sur les boutons ; sans valider ; sans effet en
  crédit, en plusieurs modes, avec Alt/Ctrl/Maj ou si une fenêtre est ouverte) ; « 3* » devant un nom ou un
  code ajoute 3 unités (1 à 999, dans la limite du stock), à Entrée, au scan ou au clic, qui vide alors la
  recherche ; l'indication du champ le dit. Testé, sans débordement à 1366 × 720 ; pas vérifié dans l'app
  lancée ni avec une douchette.
- [x] **9. Total à payer peu visible** : 20 px × facteur d'échelle, comme un titre h1. Sur une caisse,
  il doit dominer (28 à 36 px). — Corrigé : 30 px × facteur d'échelle (24 à 36 selon la hauteur de
  l'écran). Testé. En vérifiant la largeur minimale, débordement trouvé ailleurs : point 27.
- [x] **10. État vide générique** : une recherche sans résultat affiche « Aucune donnée » au lieu de
  « Aucun article pour "…" » avec une action pour effacer. — Fait : point 7 de `app-table.md`
  (« Aucun résultat » ; la croix du champ de recherche efface la saisie).
- [x] **11. Clôture — espèces attendues affichées avant le comptage** : à trancher côté métier ; un
  comptage à l'aveugle les masquerait jusqu'à la saisie. — Décidé le 2026-12-25 : les cacher. Le montant
  compté est saisi puis validé (« Valider le comptage ») ; avant cela, ni montant (les détails permettraient
  de recalculer l'attendu) ni écart. « Recompter » reste possible après l'affichage ; tout comptage avec
  écart est noté au journal dès que l'écart s'affiche (« Comptage avec écart », montant et écart), même si
  l'écran est ensuite quitté. Tous les rôles sont concernés. Testé (`closure_screen_test.dart`,
  `closure_bloc_test.dart`) ; pas vérifié dans l'app lancée.
- [x] **12. Connexion** (`auth_screen.dart`) : pas de focus initial sur l'identifiant, Entrée sur
  l'identifiant ne passe pas au mot de passe, erreur affichée par un `SnackBar` brut au lieu de
  `context.showSnackBar`. — Corrigé : focus sur l'identifiant à l'ouverture ; Entrée passe au mot de passe
  (`AppFormField.textInputAction`, `next`) ; erreur par `context.showSnackBar`. Test de l'écran créé
  (`auth_screen_test.dart`).

## 🟡 Cohérence du design system

- [x] **13. Formes de boutons incohérentes** : `FilledButton` (42 usages) sans `filledButtonTheme`, donc
  en pilule Material 3 (connexion, clôture, « Réessayer »), alors que le bouton de vente force un
  rayon de 8. `elevatedButtonTheme` est défini mais `ElevatedButton` n'est jamais utilisé. — Corrigé :
  `filledButtonTheme` (accent, coins de 8, `AppTextStyles.button`, marges par défaut de Material 3) à
  la place de l'`elevatedButtonTheme` inutilisé. Testé (`app_theme_test.dart`). Les boutons qui forcent
  encore leur forme (Valider de la caisse) restent identiques ; non vérifié dans l'app lancée.
- [x] **14. Snackbars en trois styles** : `AppSnackBar` sur `bgElevated` `#F1F5F9`, presque invisible
  sur le fond `#F8FAFC` ; `snackBarTheme` prévoit un fond foncé ; la connexion en a un troisième. —
  Corrigé : un seul style, fond blanc, bordure et icône de la couleur du type, ombre ; `snackBarTheme`
  aligné (fond blanc, texte principal) ; la connexion passe par `context.showSnackBar` (point 12). Testé
  (`app_snack_bar_test.dart`). La bordure du type « info » (`#5F8EF7`) reste claire (≈ 3:1).
- [x] **15. Styles hors tokens** : 88 `TextStyle(` et 92 `fontSize:` en dur hors `cores/themes`
  (surtout `sale_detail_panel`, `first_setup_screen`, `dashboard_screen`) ; rayons en dur (6, 2, 3,
  14) ; 18 `EdgeInsets` à valeurs brutes.
  Recensé le 2026-11-03 : 59 `TextStyle(` d'interface restants (les 13 des tickets PDF, `pw.TextStyle`,
  sont hors du thème), 10 rayons et 17 `EdgeInsets` bruts. Décidé : jeton le plus proche (écarts de 1 px
  acceptés), en 4 lots. Lot 1 fait : widgets partagés (marque, onglet, puce de filtre, barre du haut,
  recherche). Lot 2 fait : caisse et historique des ventes (jeton `amountTotal`, extension `scaled`
  pour le facteur d'échelle de la caisse). Lot 3 fait : première configuration et lancement (jeton
  `displayHero`, opacités nommées de la barre latérale ; filigrane de 520 px gardé tel quel). Lot 4 fait :
  les 17 autres écrans (28 styles). Plus aucun `TextStyle(` d'interface hors du thème. Puis rayons et
  marges : 6 rayons et 17 `EdgeInsets` bruts passés aux jetons (nouveaux `AppRadius.xs` = 2 pour les
  barres fines, `AppSpacing.xxs` = 2 pour les décalages fins ; thème compris). Plus aucun rayon ni
  `EdgeInsets` en valeurs brutes. Reste sans effet : quelques `copyWith` répètent des valeurs déjà portées
  par leur jeton.
- [x] **16. Couleurs en dur** : podium or / argent / bronze dans `dashboard_screen.dart` ;
  `Color(0xFF080C12)` dans `first_setup_screen.dart`, doublon de `AppColors.sidebarBg`.
  Podium : fait (`AppColors.rank*`, point 13 de `dashboard.md`) ; `first_setup_screen.dart` : fait
  (`AppColors.sidebarBg`, lot 3 du point 15).
- [x] **17. Échelle typographique trop serrée** : h1 / h2 / h3 = 20 / 18 / 16, hiérarchie à peine
  perceptible. — Corrigé : 24 / 20 / 16 (rapport ≈ 1,2), testé (`app_theme_test.dart`). Touche les titres
  de 32 fichiers ; leur mise en page (titres plus grands dans les en-têtes et panneaux étroits) n'a été
  vérifiée ni par leurs tests ni dans l'app lancée.
- [ ] **18. Composants dupliqués** : trois champs de recherche (`AppSearchField`, `_SaleSearchField`,
  champs locaux) qui redéfinissent toutes les bordures ; `AppFormField` redéfinit la décoration du
  thème avec un autre remplissage (`bgSurface` au lieu de `bgElevated`) ; cartes réécrites localement
  (`_Card`, `_StatCard`, `_ServerCard`…).
  Partiel. Champ de recherche : fait, `AppSearchField` est le seul champ (autofocus, Entrée pour la
  douchette avec focus conservé, Échap qui vide la recherche puis ferme le dialogue si le champ est vide,
  largeur libre), testé (`app_search_field_test.dart`) ; caisse, choix des articles d'une promotion,
  choix du client et choix de l'article d'un transfert l'utilisent (hauteur 36 partout : la caisse passe
  de 38 à 36). Les dialogues de promotion et de transfert n'ont pas de test et n'ont pas été vérifiés dans
  l'app lancée. Non retenus pour l'instant : décoration d'`AppFormField` alignée sur le thème, cartes
  locales.
- [x] **19. Titres incohérents** : fil d'Ariane « Mepov / Ventes » puis h1 « Articles » dans le panneau
  produits de la caisse ; le titre ne correspond pas à l'entrée de menu.
  Constat à jour : fil d'Ariane « Vente », puis h1 « Gestion des articles » (titre de l'écran Articles
  réutilisé). Corrigé : titre de panneau « Articles » en h3 (`AppTexts.saleProductsTitle`), le titre
  d'écran reste porté par le fil d'Ariane ; testé (`sale_product_panel_test.dart`). Anomalie vue, non
  traitée : `AppTexts.saleTitle` (« Ventes ») n'est plus utilisé.
- [x] **20. Texte en dur** : `'Stock : ${p.quantity}'` dans `promotion_screen.dart`.
  Corrigé : `AppTexts.promotionProductStock` (pas de test sur cet écran, analyse propre). Vu en
  passant et corrigé aussi : `'Max 100 %'` de la validation du pourcentage, devenu
  `AppTexts.promotionPercentageMax`.
- [x] **21. Titres de section de la barre latérale illisibles** : 9 px, blanc à 25 % sur fond quasi
  noir.
  Corrigé : 11 px, blanc à 50 % (contraste 2,2:1 → 5,3:1 ; les entrées restent au-dessus, 13 px à 55 %),
  testé (`app_theme_test.dart`, `app_sidebar_test.dart`). Effet de bord : `AppColors.sidebarSectionTitle`
  sert aussi au copyright de la première configuration, qui passe de 25 à 50 % ; mise en page de la barre
  non vérifiée dans l'app lancée.

## ⚪ Mineur

- [x] **22. Aucune `Semantics`** dans le projet (lecteurs d'écran). Lignes et en-têtes d'`AppTable`,
  `AppListTile` : point 11 de `app-table.md`. — Le reste : boutons à icône seule nommés (fermer,
  rafraîchir, retour, quantité et retrait du panier) ; onglets, modes de vente et de paiement, type de
  mouvement, rôle annoncés comme choix cochés ou non ; puces de filtre comme cases ; menu avec la section
  active ; champs et listes portant le libellé affiché à côté ; chargements et échecs annoncés ; graphique
  du tableau de bord lu mois par mois. Testé sur l'arbre lu par les lecteurs d'écran
  (`app_semantics_test.dart`) ; pas essayé avec le Narrateur de Windows. Titres d'écran non signalés comme
  titres.
- [ ] **23. Chargements** : spinners uniquement ; le rafraîchissement du tableau de bord remplace tout
  le contenu par un spinner. En partie fait : le tableau de bord (point 10 de `dashboard.md`) et les
  tableaux (point 1 de `app-table.md`) gardent leur contenu sous une barre de progression ; pas de
  squelettes.
- [x] **24. Pas de mise en page adaptative** (2 `MediaQuery` / `LayoutBuilder` en tout, le facteur
  `_s()` de la caisse mis à part) ; barre latérale fixe de 224 px, non repliable. — Barre
  repliable par un bouton (224 → 64 px : icônes, noms en info-bulle, badge des crédits) ; choix gardé sur
  le poste (`SidebarSettings`), pas de repli automatique. Panneaux de détail (ventes, crédits, historique
  de caisse) vérifiés à 1366 × 720, plus petite fenêtre permise, menu déplié : rien ne déborde, largeur
  de 460 px gardée ; seul « Remboursement », coupé en plein mot dans le détail de caisse, est corrigé.
  Testé (`app_sidebar_test.dart`, `detail_panel_narrow_test.dart`) ; pas vérifié dans l'app lancée.
- [x] **25. Pas de tri par colonne** dans `AppTable`. — Fait : point 8 de `app-table.md`.
- [x] **26. Horloge à la seconde** : redessin permanent dans le champ de vision. — Corrigé : heure sans
  les secondes, redessinée seulement quand la minute ou la date change (contrôle chaque seconde, pour
  rester juste après une veille du poste). Testé (`app_top_bar_test.dart`).
- [x] **27. Sélecteur de mode de la caisse qui déborde à 1366 × 720** : dans `sale_cart_controls.dart`
  (bouton de mode, `Row` icône + libellé), « Remboursement » ne tient pas dans un tiers du panneau du
  panier (≈ 514 px) : débordement de 19 px, libellé coupé. Trouvé en testant le point 9 ; antérieur à
  ce point. Piste : libellé en `Flexible` avec « … », ou libellés plus courts. — Corrigé : libellé en
  `Flexible` coupé avec « … », libellé complet en info-bulle. Test du panneau du panier à 1366 × 720,
  sans débordement.
- [x] **28. Commandes encore inaccessibles au clavier** (vu au point 22) : `GestureDetector` sans focus, donc
  ni Tab ni Entrée. Onglets (articles, vente, dépenses, transferts), `AppRefreshButton`, puce « En alerte »
  des articles, mode de paiement d'un crédit (`payment_dialog.dart`), rôle d'un utilisateur, choix des
  articles d'une promotion, dépliage d'une vente dans le détail d'un crédit. — Corrigé : `AppPressable`
  (`cores/widgets`), tiré de la zone cliquable de la caisse, qui l'utilise aussi : Tab, Entrée ou Espace,
  contour ou fond au focus. Les `_TabButton` des dépenses et des transferts, copies d'`AppTabButton`, sont
  remplacés par lui. Testé sur les vrais écrans (`keyboard_access_test.dart`) ; pas vérifié dans l'app
  lancée.
- [x] **29. Boutons sans la police Sora** (vu au point 28) : le `textStyle` des thèmes de `FilledButton`,
  `OutlinedButton` et `TextButton` (`app_theme.dart`) remplace le style ambiant sans indiquer de police ;
  leurs libellés s'affichent dans la police par défaut de Windows. — Corrigé : police indiquée dans ces
  trois thèmes et dans le choix du type de remise d'une promotion. Contrôlé avec la vraie police à
  1366 × 720 (caisse, historiques, clôture, tableau de bord, mouvements, articles, crédits, transferts) :
  aucun débordement. Testé (`app_theme_test.dart`) ; pas vérifié dans l'app lancée.
- [x] **30. Autres textes sans la police Sora** (vu au point 29, même cause, polices relevées par un essai) :
  titre et texte des fenêtres `AlertDialog` (confirmations, réduction, serveur…), messages en bas d'écran
  (`showSnackBar`), liste des modes de paiement de la caisse (`SalePaymentLine`). `AppBarTheme` est
  concerné aussi, mais aucun écran n'a d'`AppBar`. — Corrigé : police indiquée dans les thèmes de
  fenêtre, de message et d'`AppBar`, et dans `SalePaymentLine`. Contrôlé avec la vraie police : aucun
  débordement (panier, paiements, réduction, mouvements). Testé (`app_theme_test.dart`) ; pas vérifié dans
  l'app lancée.
- [x] **31. Caisse — curseur perdu après un clic** (vu au point 8, essai en mode Windows) : cliquer sur un
  article retire le focus du champ de recherche ; le scan suivant n'est pas saisi tant qu'on n'a pas
  recliqué dans le champ. — Corrigé : après un clic dans la liste des articles, le focus revient dans la
  recherche, texte sélectionné (le scan suivant le remplace) ; au clavier, il reste sur le bouton. Testé en
  mode Windows ; pas vérifié dans l'app lancée.
- [x] **32. Caisse — curseur perdu après un clic dans le panier** (vu au point 31, essai en mode Windows) :
  même défaut après un clic sur un mode de paiement, sur « + » du panier ou sur Valider ; après une vente
  validée à la souris, le premier scan de la vente suivante n'est pas saisi. — Corrigé : dès que
  plus rien n'a le focus dans l'écran de vente, il revient dans la recherche (clic, quantité validée par
  Entrée, vente enregistrée, fenêtre fermée) ; cette règle remplace la correction du point 31. Un champ, un
  bouton atteint au clavier, une fenêtre et le menu des modes (paiement en plusieurs modes) gardent le
  leur. Testé sur l'écran entier en mode Windows (`sale_focus_test.dart`) ; pas vérifié dans l'app lancée.
- [x] **33. Fenêtres de saisie — premier champ sans le curseur** (vu au point 32) : dans `showFormDialog`,
  le focus placé à l'ouverture (rétablissement d'Échap) prend la place de l'`autofocus` des champs. Il faut
  cliquer avant de taper : remise, client, catégorie de dépense, encaissement d'un crédit, serveur
  (jeton). Les choix d'articles et de client, ouverts autrement, n'étaient pas touchés. — Corrigé dans
  `showFormDialog` : le champ `autofocus` l'emporte, la fenêtre ne prend le focus que si personne ne l'a ;
  Échap marche aussi après un clic hors du champ. Testé (fenêtre commune, remise, encaissement) ; pas
  vérifié dans l'app lancée.
- [x] **34. Fenêtres sans curseur prévu au départ** (vu au point 33) : article, dépense, mouvement, envoi
  d'un transfert, promotion, utilisateur et ajout d'un serveur n'ont pas d'`autofocus` sur leur premier
  champ. — Corrigé : nom (article, utilisateur, serveur), quantité (mouvement ; en modification, origine ou
  destination, la première modifiable), liste des catégories, des boutiques ou choix des articles (dépense,
  transfert, promotion), qu'Entrée ouvre. Testé (`form_dialogs_focus_test.dart`) ; pas vérifié dans l'app
  lancée.
- [x] **35. Saisie en série — curseur perdu après « Ajouter »** (vu au point 34, à la lecture du code) :
  les fenêtres article et dépense restent ouvertes et se vident après un ajout, mais rien ne ramène le
  curseur au premier champ. — Corrigé : il revient au nom de l'article ou à la liste des catégories (la
  catégorie choisie est gardée). Testé (`form_dialogs_focus_test.dart`) ; pas vérifié dans l'app lancée.
