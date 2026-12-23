# Shell et navigation — reste à faire

État au 2026-11-02, après analyse du shell (`app_shell.dart`, `app_sidebar.dart`, `app_top_bar.dart`)
et du flux de navigation (`app_router.dart`, `app_routes.dart`, `launch_screen.dart`).

Ordre conseillé : d'abord le flux de lancement (1 à 3), puis la table unique des destinations (10), qui
règle 4 à 6, puis le clavier (12, 13), puis le reste.

## 🔴 Bug

- [x] **1. Écoute morte de `LaunchBloc` dans le shell, vers une route inexistante** : `LaunchScreen`
  crée sa propre instance (`registerFactory`) ; le `BlocListener<LaunchBloc>` d'`AppShell` écoute
  celle de `main.dart`, qui ne reçoit aucun événement. S'il se déclenchait, il enverrait vers
  `/login`, qui n'est déclarée dans aucune route (page d'erreur de GoRouter). — Corrigé : écoute,
  fournisseur global de `LaunchBloc` (utilisé par aucun autre écran) et `AppRoutes.login` retirés.
  La perte de session reste gérée par la déconnexion (`AuthLoggedOut` → `/auth`) et, au point 3, par
  le routeur.
- [x] **2. Route et état sans suite** : `AppRoutes.shopSelect` n'a pas de route ;
  `LaunchAuthenticatedWithShop` n'est jamais produit et `LaunchScreen` ne le gère pas (lancement sans
  fin s'il apparaissait). CLAUDE.md décrit un flux `→ /shop-select → AppShell` qui n'existe plus.
  — Corrigé : route, état, résultat de lancement et les 5 textes de la section « Boutique » (aucun
  utilisé) retirés ; flux de CLAUDE.md réécrit d'après le routeur.
- [x] **3. Pas de garde « session requise » dans le routeur** : `redirect` ne contrôle que les routes
  d'administration ; toute route du shell est atteignable sans session. — Corrigé : `appRedirect`
  renvoie au lancement toute route hors `/`, `/auth`, `/first-setup` quand `UserService` est vide,
  puis applique la garde administrateur (testé). Bug latent trouvé au passage : une session dont
  l'utilisateur est introuvable était acceptée (`UserService` vide) ; avec la garde, cela aurait bouclé
  entre le lancement et `/home`. Le lancement la traite désormais comme une absence de session
  (premier test du dépôt de lancement).
- [x] **4. Fil d'Ariane faux sur 7 écrans sur 13** : `_segmentsFor` ne connaît que 7 routes ;
  Clients, Transferts, Promotions, Journal, Sauvegarde et Serveurs affichent « Mepov / Mepov ».
  — Corrigé par le point 10 (testé sur les 13 routes).
- [x] **5. Fil d'Ariane des mouvements jamais reconnu** : l'expression attend un identifiant numérique
  (`\d+`), les produits ont des UUID. — Corrigé par le point 10 (`[^/]+`, testé avec un UUID).
- [x] **6. Aucune section active sur l'écran des mouvements** : comparaison exacte
  (`location == item.route`), « Produits » n'est pas mis en évidence sur `/products/:id/movements`.
  — Corrigé par le point 10 (section active par préfixe, test de la barre latérale).
- [x] **7. Retour des mouvements fragile** : `context.pop()` suppose une arrivée par `push` ; depuis
  un `go()`, il n'y a rien à dépiler. Prévoir `go(AppRoutes.products)` si `canPop()` est faux.
  — Corrigé : `pop()` si possible, sinon liste des articles (testé avec une arrivée directe).

## 🟠 Fonctionnel

- [x] **8. « Serveurs » accessible à tous les rôles** : un caissier peut ouvrir et modifier la
  configuration du serveur. À décider : la réserver aux administrateurs (sauf connexion expirée ?).
  — Décision : ajouter, activer, modifier et supprimer un serveur sont réservés aux administrateurs ;
  tout le monde garde l'écran et « Se connecter » (coller un nouveau jeton), sinon un caissier serait
  bloqué après une connexion expirée. Liste vide : « Demandez à un administrateur… » (testés).
- [x] **9. État des sections perdu** : `ShellRoute` recrée l'écran à chaque changement de section
  (filtres, défilement, onglets). Piste : `StatefulShellRoute.indexedStack`, avec rechargement à
  l'affichage pour les écrans qui doivent rester à jour (tableau de bord).
  — Corrigé autrement : `SectionMemory`, portée par `AppShell`, retient les réglages jusqu'à la
  déconnexion ; les écrans restent recréés, donc à jour. La piste `indexedStack` est écartée : la caisse,
  gardée en arrière-plan, aurait validé une vente sur F12 depuis une autre section. Conservés : onglets
  (articles, vente, dépenses, transferts), recherches (articles, clients, historique des ventes), filtres
  et périodes (stock faible, statistiques, historique des ventes, dépenses, historique de caisse). Non
  conservés, par choix : recherche de la caisse (la douchette écrirait à la suite), règlement en cours,
  défilement, élément sélectionné. Le lien « stock faible » du tableau de bord et l'alerte d'un transfert
  refusé priment sur les réglages retenus. Un filtre retenu devenu sans objet (plus d'alerte de stock,
  catégorie supprimée) reste affiché pour pouvoir le retirer. Testé (`section_memory_test.dart`) ; pas
  vérifié dans l'app lancée.

## 🟡 Confort

- [x] **12. Barre latérale inaccessible au clavier** : `_NavTile` et `_LogoutTile` utilisent
  `GestureDetector` sans focus. Reprendre le modèle de `_TopBarAction`. — Corrigé :
  `FocusableActionDetector` (Tab, Entrée ou Espace, bordure accent au focus, survol inchangé) ; la
  déconnexion au clavier demande la même confirmation (testés).
- [x] **13. Pas de raccourcis de section** (ex. Ctrl+1 à Ctrl+9, F2 pour Ventes) : utile sur un poste
  de caisse. — Fait : Ctrl+1 à Ctrl+9 ouvrent les entrées de la barre latérale dans l'ordre affiché
  pour le rôle connecté (`visibleDestinations`, choix proposé par Claude, l'utilisateur n'ayant pas de
  préférence) ; raccourci rappelé en info-bulle de chaque entrée (testés).
- [x] **14. Même icône pour Clients et Utilisateurs** (`people_outline_rounded`). — Corrigé :
  `manage_accounts_outlined` pour Utilisateurs ; test d'unicité des icônes de la table.

## 🧹 Code

- [x] **10. Navigation décrite à trois endroits** : barre latérale (icône, libellé, `if (isAdmin)`),
  fil d'Ariane (table à part) et routeur (`adminRoutes`) divergent (cause de 4 à 6). Une seule table
  de destinations (route, libellé, icône, section, réservé admin, routes enfants), lue par les trois ;
  section active par préfixe. — Corrigé : `cores/router/app_destinations.dart` (`appDestinations`,
  `destinationOf`, `breadcrumbFor`, `NavSection`) ; barre latérale construite depuis la table,
  `adminRoutes` remplacé par `adminOnly` (sous-écrans compris), fil d'Ariane sans table propre.
  Une route inconnue n'affiche plus que « Mepov » (au lieu de « Mepov / Mepov »).
- [x] **11. L'horloge reconstruit toute la barre du haut chaque seconde** : l'isoler dans son propre
  widget. Les badges boutique et utilisateur ne se mettent à jour que grâce à cet effet de bord : les
  brancher sur leurs services. — Corrigé : `_ClockSection` porte son propre minuteur, `AppTopBar`
  devient sans état (testé : le tic ne reconstruit pas le fil d'Ariane). Badges laissés tels quels :
  boutique et utilisateur ne changent qu'au lancement ou à la connexion, qui reconstruisent le shell.
- [x] **15. Textes en dur** : jours et mois abrégés de l'horloge, logo `'M'`, police `'Sora'` écrite
  dans `_LogoutTile`. — Corrigé : `AppTexts.clockWeekdays`, `clockMonths`, `appInitial` (logo de la
  barre latérale, de l'écran de lancement et `AppLogo`) ; police forcée retirée de la déconnexion,
  alignée sur le reste de l'application (voir point 18).
- [x] **18. Police Sora jamais appliquée** (vue au point 15) : CLAUDE.md la donne comme police
  principale et `pubspec.yaml` la déclare, mais ni `AppTheme.light` ni `AppTextStyles` ne la
  désignent : toute l'application s'affiche dans la police par défaut de Windows. Ajouter
  `fontFamily: 'Sora'` au thème changerait l'apparence de tous les écrans : à valider visuellement.
  — Fait (validé par l'utilisateur) : `AppTheme.light` déclare `AppTextStyles.fontFamily` ; graisse
  800 (`Sora-ExtraBold.ttf`) déclarée dans `pubspec.yaml` ; la déconnexion part du style ambiant au
  lieu de le remplacer (testé). Apparence des écrans à vérifier après relance complète.
- [x] **17. Écran Serveurs (vu au point 8)** : textes en dur (« Actif », `'$count serveur…'`) ;
  `_connecting` est une constante toujours fausse (indicateur de connexion jamais affiché) ; police
  `'JetBrainsMono'` écrite dans `_TokenDialog` ; `server_list_item.dart` est un fichier vide.
  — Corrigé : `AppTexts.serverActive`, `serverCount` ; `_connecting` et sa branche morte retirés (la
  connexion par jeton est instantanée, rien à attendre) ; style `AppTextStyles.inputMono` ; fichier
  vide supprimé.
- [x] **16. Couleurs hors thème dans la barre latérale** : `Color(0xFF080C12)`, `Colors.white` avec
  opacité, tailles de police en dur, au lieu de `AppColors` et `AppTextStyles`. — Corrigé : groupe
  `AppColors.sidebar*` (fond, points, séparateur, survol, titres, icônes, textes, déconnexion ; même
  rendu à l'arrondi de l'opacité près) et styles `AppTextStyles.nav*` (logo, marque, section, entrée,
  badge).
