# API et synchronisation — reste à faire

État au 2026-10-13, d'après la réponse de l'équipe backend (`docs/2026-10-09-spec-api-postes.md`) et une
relecture de la couche réseau de l'application.

Ordre conseillé : 3 (401) et 5 (erreurs de synchronisation) d'abord : aujourd'hui, un poste peut arrêter
de synchroniser sans que personne ne le voie. Puis 4, 1 et 2. Les points 6 et 7 sont des failles de
sécurité à traiter rapidement.

## 🔴 Actions demandées par le backend

- [x] **1. Transferts : format de l'envoi.** `TransferRemoteDatasource.send` envoie `from_shop` (désormais
  ignoré, imposé par le compte) et `to_shop` par le nom. Le backend demande `to_shop_id`, mais **aucune
  route ne permet encore de lister les boutiques** : bloqué tant que `GET /api/shops` n'existe pas.
  En attendant, `to_shop` reste accepté. Retirer `from_shop` dès maintenant. — Fait : `from_shop`
  retiré de toute la chaîne (datasource, repository, use case, BLoC, file hors ligne), ainsi que le
  paramètre `shop` des transferts en attente et de l'acquittement (testé). `to_shop_id` → point 12.
- [x] **12. Transferts : `to_shop_id`** (suite du point 1) : bloqué tant que le backend n'a pas de route
  pour lister les boutiques (`GET /api/shops`). Il faudra alors remplacer la liste locale de
  « destinataires » (noms saisis à la main) par les boutiques du serveur. Route demandée le
  2026-10-13 (choix validé : liste du serveur), avec deux questions (exclure la boutique du compte,
  cache hors ligne). — **Débloqué** (réponse backend, section 7.1) : `GET /api/shops` en place
  (`id`, `name`, triée par nom, boutique du compte déjà exclue). Mise en cache autorisée (boutiques ni
  supprimées ni renommées), à rafraîchir après chaque synchronisation réussie. `to_shop` reste
  accepté pendant la transition. — **Corrigé** : destination choisie dans `GET /api/shops`, mise en
  cache dans la table `shop_destinations` (migration v15, rafraîchie à chaque passage du worker de
  transferts, repli sur le cache hors ligne). L'envoi transmet `to_shop_id` ; les transferts déjà en
  file avant la mise à jour partent encore par nom (`to_shop`). L'onglet « Destinataires » devient
  « Boutiques » (lecture seule) ; la feature `recipient` et sa table sont supprimées (choix validé).
- [x] **2. Transferts : erreur 422 sur la destination.** Boutique introuvable, ambiguë, ou identique à la
  sienne : afficher le message du serveur au lieu d'un échec générique. Retirer aussi le paramètre
  `shop` de `getPending` et `acknowledge` (ignoré par le serveur). — Fait : l'envoi direct affichait
  déjà le message du serveur (verrouillé par un test). Le vrai défaut était l'envoi différé (file
  hors ligne) : refusé, il restait en file et repartait toutes les 2 minutes indéfiniment, sans
  personne pour le voir. Désormais, un refus (4xx sauf 401) le retire de la file, l'écrit dans le
  journal réseau et le signale dans la barre du haut avec le message du serveur ; un 401 attend la
  reconnexion. Un acquittement refusé (404) est retiré sans signalement (testés). Paramètre `shop` :
  retiré avec le point 1.
- [x] **13. Signalement d'un transfert différé refusé trop fugace** (vu au point 2) : il partage
  `SyncStatusService` avec la synchronisation, qui l'efface à son prochain succès (≤ 5 minutes), et
  s'affiche sous le libellé « Synchro bloquée ». Envisager une notification propre aux transferts,
  conservée jusqu'à lecture. — Corrigé : une synchronisation réussie n'efface plus un transfert
  refusé ; badge « Transfert refusé », un clic le marque lu et ouvre l'écran Transferts (testé).
  Limite : un seul problème est affiché à la fois ; un problème de synchronisation survenu ensuite le
  remplace (le détail reste dans le journal réseau).
- [x] **3. 401 sur n'importe quelle route : supprimer le token et redemander la connexion.** Aujourd'hui,
  `DioInterceptor` ne fait rien sur un 401 (`onRefreshToken` n'est pas branché) : le token reste en
  place, et la synchronisation échoue en silence à chaque passage. Cas concernés : token inutilisé
  90 jours, déconnexion, révocation ou régénération par un administrateur. À noter : le CLAUDE.md
  affirme que l'intercepteur « supprime le token et rejette sur 401 », ce qui est faux. — Corrigé :
  sur un 401 (hors connexion elle-même), le token est supprimé et « Connexion au serveur expirée »
  est signalé dans la barre du haut (badge « Synchro bloquée ») ; un clic ouvre l'écran Serveurs, et
  enregistrer un nouveau token lève le signalement (testé). Le CLAUDE.md est désormais exact.
- [x] **4. 429 à la connexion au serveur.** Après 5 tentatives par minute, afficher « Trop de tentatives,
  réessayez dans N secondes » (en-tête `Retry-After`). Aujourd'hui, `ServerAuthService.login` avale
  toutes les erreurs (`catch (_) → null`) : un 429 est indiscernable d'un mauvais mot de passe.
  — Sans objet : `ServerAuthService.login` n'est appelé nulle part. L'application ne se connecte pas au
  serveur par e-mail et mot de passe : l'utilisateur colle un token dans l'écran Serveurs. Aucune
  requête `POST /api/auth/login` n'est envoyée, donc pas de 429 possible. À revoir si une connexion
  par identifiants est ajoutée (point 14).
- [x] **14. `ServerAuthService` inutilisé** (vu au point 4) : enregistré dans la DI, jamais appelé.
  Le supprimer, ou l'utiliser pour une connexion par identifiants dans l'écran Serveurs (il faudrait
  alors gérer le 429 du point 4 et sortir du `catch (_) → null`). — Supprimé (fichier et
  enregistrement DI) ; récupérable dans l'historique git si une connexion par identifiants est ajoutée.
- [x] **5. Erreurs de synchronisation.** Journaliser la `reference` des erreurs 500 et le détail des
  erreurs 422 (nom du champ, ex. `expenses.0.amount`, pas le texte). Signaler le 403 « Aucune
  boutique associée à ce compte » à l'utilisateur ou à l'administrateur. Aujourd'hui, `SyncService`
  classe tout 4xx en échec sans détail, visible seulement dans `debugPrint`. — Corrigé : `SyncIssue`
  (401, 403, 422 avec les champs, 500 avec la référence), écrit dans le journal réseau et partagé par
  `SyncStatusService` : la synchronisation automatique (toutes les 5 minutes) est enfin visible dans
  la barre du haut. Le bouton de synchronisation ne s'affichait plus en succès quand le serveur
  refusait les données (testés : service, intercepteur, BLoC).
- [x] **11. Barre du haut au clavier et sans test d'interface** (vu aux points 3 et 5) : le bouton de
  synchronisation et le badge « Synchro bloquée » utilisent `GestureDetector`, sans focus ; leur
  affichage n'est pas couvert par un test (la barre du haut dépend de `GoRouterState`). — Corrigé :
  `_TopBarAction` (`FocusableActionDetector`, Entrée/Espace, bordure accent au focus) pour le bouton et
  le badge ; tests d'interface dans un `GoRouter` minimal (badge, navigation, clavier). Le bouton
  « Synchroniser » gagne une marge intérieure de 8 px (place de la bordure de focus).

## 🔐 Sécurité (relevé dans l'application)

- [x] **6. Certificats TLS non vérifiés.** `badCertificateCallback = (cert, host, port) => true` dans
  `core_module.dart` et `server_auth_service.dart` : n'importe quel certificat est accepté, donc une
  interception (homme du milieu) est possible, y compris sur la connexion qui transmet le mot de passe.
  Si c'est pour des serveurs locaux en certificat auto-signé, prévoir plutôt un certificat épinglé.
  — Corrigé (les serveurs en nom de domaine ont un certificat valide) : HttpClient personnalisé retiré
  des deux clients ; vérification standard avec les autorités reconnues par le système (testé). Les
  serveurs désignés par une adresse IP restent en `http` (pas de TLS), sans changement.
- [x] **7. Journal réseau trop bavard.** Le `LogInterceptor` du client principal écrit le corps complet
  des requêtes et réponses dans le fichier journal réseau, dont tout le payload de synchronisation
  (noms et téléphones des clients, ventes). Limiter aux méthodes, URL et codes de réponse. — Corrigé :
  corps et en-têtes retirés ; les détails utiles d'une erreur de synchronisation (champs, référence)
  sont journalisés par `SyncService` depuis le point 5 (testé).
- [x] **15. Anciens journaux réseau** (conséquence du point 7) : sur les postes déjà installés,
  `network.log` et `network.old.log` (documents de l'utilisateur) contiennent encore les corps écrits
  avant le correctif, jusqu'à 4 Mo de données clients. Les supprimer une fois au premier lancement de
  cette version, ou laisser la rotation les écraser. — Corrigé : le journal s'appelle désormais
  `network-v2.log` ; les anciens fichiers sont supprimés à la première ouverture du journal (sans
  marqueur à mémoriser, l'opération est sans effet ensuite) (testé). Pour une recherche dans les
  journaux d'un poste : chercher `network-v2.log` dans les documents de l'utilisateur.

## 💬 Décisions et réponses au backend

- [x] **8. Répondre aux questions du backend** (sections 2 et 6 de leur document) — Fait :
  `docs/backend/2026-10-13-reponse-api-postes.md` (un poste par boutique, historique complet gardé en
  local, destination choisie dans la liste des boutiques du serveur : `GET /api/shops` demandé).
  - Combien de postes peuvent travailler en même temps sur une même boutique ?
  - Le poste garde-t-il tout l'historique en local ? Constat côté app : oui, seul le journal d'activité
    est purgé (12 mois).
  - Comment la boutique de destination d'un transfert est-elle choisie ? Constat côté app : dans une
    liste de « destinataires » saisis à la main dans l'application (table locale `recipients`), dont le
    nom doit correspondre exactement à celui de la boutique côté serveur.
- [x] **9. Cadrer avec le backend** : suppressions logiques, stock calculé côté serveur à partir des
  mouvements (voir `docs/backend/2026-10-13-sync-source-mouvements.md` pour les règles de stock), et
  synchronisation incrémentale. — Position transmise dans la même réponse : suppressions logiques à
  cadrer (proposition `deleted_at` sur `products`, `expenses`, `clients`, trois questions posées) ;
  stock calculé côté serveur et synchronisation incrémentale écartés pour l'instant (un seul poste par
  boutique, volume sans problème).
- [x] **16. Suppressions logiques** (suite du point 9) : en attente des réponses du backend. Ajouter
  ensuite `deleted_at` aux tables `products`, `expenses` et `clients` (migration), masquer ces lignes
  dans l'interface et les envoyer dans la synchronisation au lieu de les supprimer. — Réponse backend
  (section 7.2) : format proposé, identique au nôtre (`deleted_at` ISO 8601, `null` = active, valeur
  non date refusée en 422). Le serveur masque les lignes sans les supprimer, pas de restauration, et
  traite lui-même les lignes supprimées avant le changement. **Format à leur confirmer** avant qu'ils
  le développent ; ordre de déploiement libre. — Fait : format confirmé
  (`docs/backend/2026-10-13-confirmation-deleted-at.md`). Migration v14 (`deleted_at` sur `products`,
  `expenses`, `clients`) ; supprimer renseigne `deleted_at` au lieu d'effacer ; lignes masquées des
  listes, doublons, totaux de caisse, tableau de bord, produits peu mouvementés et réception de
  transfert ; nom conservé dans l'historique des ventes et crédits ; lignes supprimées envoyées dans
  la synchronisation (testés sur SQLite).
- [x] **17. Suppression d'un produit avec mouvements** (conséquence du point 16) : elle reste bloquée
  (`productDeleteBlockedByMovements`). Ce blocage évitait de perdre l'historique avec une suppression
  réelle ; la suppression logique le conserve. Décider s'il faut le lever. — Décision : le blocage
  est conservé. Aucun changement.
- [x] **18. Journal réseau illisible** : `network-v2.log` contient des lignes tronquées (`xtra: {}`,
  `rror: true`). Une requête produit plusieurs lignes, écrites en parallèle sans attente : les
  écritures se recouvrent en fin de fichier. — Corrigé : écritures en file, lecture après les
  écritures en cours (testé).
- [x] **19. Synchronisation sans adresse de serveur** : `No host specified in URI /sync` alors qu'un
  serveur actif existe en base (vu le 2026-10-24 à 12:14). Cause à identifier. — Cause : aucun
  serveur n'était actif au moment de la synchronisation (activé ensuite, base modifiée à 12:19) ;
  aucun chemin du code ne laisse l'adresse vide avec un serveur actif. Vrai défaut : une
  synchronisation manuelle qui n'atteint pas le serveur (pas de serveur, handshake, réseau)
  s'affichait en **succès**. Corrigé : `SyncResult.unreachable` (aucun serveur actif, connexion
  sécurisée refusée, réseau), échec affiché avec la raison, raison journalisée ; rien n'est envoyé
  sans serveur actif. La synchronisation automatique reste silencieuse (testés).
- [x] **20. Erreur de handshake sur le poste du client** depuis la vérification TLS rétablie. Le
  certificat (Let's Encrypt YE1, chaîne YE1 ← ISRG Root YE ← X2 ← X1) est valide ; piste : racine
  absente du magasin Windows du poste (Windows ajoute les racines à la demande pour les navigateurs,
  pas pour Dart). — Cause confirmée : `unable to get local issuer certificate` sur le poste du
  client ; serveur sain (SSL Labs : A, chaîne complète jusqu'à ISRG Root X1). Corrigé : ISRG Root X1
  embarquée (`cores/network/trusted_roots.dart`, empreinte vérifiée) et ajoutée aux racines du
  système pour Dio ; validation inchangée (testé). À confirmer sur le poste du client.
- [x] **21. `receiveTimeout` sur toutes les requêtes chez le client** (après le point 20) : depuis son
  poste, `/ping` met 9,8 s, dont 8,2 s de handshake TLS (0,4 s depuis le poste de développement) ;
  la limite de 10 s était dépassée. — Corrigé : connexion 30 s, réponse 60 s (testé). Les pings des
  workers de synchronisation et de transferts imposaient en plus 3 s : la synchronisation
  automatique ne partait jamais sur ce poste ; ils utilisent désormais les délais globaux (testé).
  Cause des 8 s de handshake non établie (vérification de révocation de `curl.exe` ou réseau du
  client). Une piste IPv6 (connexions forcées en IPv4) a été essayée puis annulée : le journal du
  poste montre que `/ping`, `/shops` et `/transfers/pending` répondent.
- [x] **22. `/sync` ne répond pas en 60 s sur un poste client** (journal du poste, 2026-10-24) :
  seule la synchronisation échoue (`receiveTimeout` à 10 s puis à 60 s), les autres requêtes
  aboutissent. Chaque synchronisation envoie toutes les tables en entier ; sur ce poste, le volume
  dépasse ce que le serveur traite en 60 s. C'est la limite « volume » de l'audit commun (section 7.3
  de `docs/2026-10-09-spec-api-postes.md`), reportée car « le volume n'est pas un problème ».
  Pistes : délai plus long pour `/sync` seul (court terme) ; synchronisation incrémentale avec le
  backend (durable) ; durée et limites d'exécution à vérifier côté serveur. — Cause trouvée côté
  backend (mesurée en local, 2026-10-24) : la validation `*` de `SyncController` croît bien plus vite
  que le volume (1 000 ventes : 40 s ; 2 000 : 4 min) ; ligne par ligne, mêmes règles : 4,4 s pour
  2 000 ventes, 22 s pour 10 000. Autres limites vues : un seul `upsert` par table (plafond MySQL de
  65 535 valeurs, vers 7 000 lignes de vente) ; toute la base réécrite à chaque synchronisation.
  — Corrigé dans le backend à la demande de l'utilisateur (`mepov-backend` 797d57f, poussé) :
  validation ligne par ligne (`SyncPayloadValidator`, mêmes règles, champs inconnus écartés, erreurs
  `table.index.champ` inchangées) ; upserts et vérifications d'appartenance par lots de 500. Test :
  2 000 ventes synchronisées bien sous 30 s (suite backend 146 tests). **Effectif seulement après
  déploiement du backend sur le serveur** (aucun déploiement automatique). Réécriture complète à
  chaque synchronisation : point 23.
- [ ] **23. Synchronisation incrémentale** (demandée le 2026-10-24, après le point 22) : remplacer
  l'envoi complet des tables par un service plus poussé (n'envoyer que ce qui a changé depuis la
  dernière synchronisation réussie). Protocole à concevoir avec le backend (proposition « volume »
  de la section 7.3 de `docs/2026-10-09-spec-api-postes.md`).
- [ ] **10. Communiquer aux utilisateurs** : l'interface web est désormais réservée aux administrateurs.
