# Ventes — reste à faire

État au 2026-11-02, après audit de la feature (onglet Caisse, panier, historique, détail d'une vente :
`lib/features/sale/`, `lib/features/cart/`).

Ordre conseillé : d'abord les bugs (1 à 4), puis le code-barres (5) et la monnaie à rendre (6), qui
changent le plus le quotidien du caissier, puis le reste.

## 🔴 Bug

- [x] **1. Remboursement annoncé avant d'être enregistré** : `_onConfirm` (`sale_cart_panel.dart`) vide
  le panier et affiche « Remboursement » sans attendre `SaleCreated` ; sur échec, l'utilisateur voit
  un succès puis une erreur, et son panier est perdu. Sur succès, `SaleScreen` affiche en plus
  « Vente confirmée » (mauvais texte pour un remboursement).
  → Fait : `SaleCreated` porte le type de la vente ; le panier n'est vidé et le message affiché qu'à
  sa réception (`SaleScreen`), avec « Remboursement enregistré » (`AppTexts.saleRefundDone`) pour un
  remboursement. Sur échec, panier et mode sont conservés ; le bouton affiche aussi le chargement en
  remboursement. Test : `sale_bloc_test.dart`.
- [x] **2. Remboursement impossible au-delà du stock actuel** : le bouton d'ajout est masqué pour un
  article à stock nul (`sale_product_panel.dart`, `actionsBuilder`) et la quantité du panier est
  plafonnée au stock (`_stockFor`), quel que soit le mode. Un remboursement fait remonter le stock :
  ni l'un ni l'autre ne devrait s'appliquer.
  → Fait : le mode remboursement est remonté dans `_SaleView` (`SaleCartPanel.onRefundChanged` →
  `SaleProductPanel.refund`) ; en remboursement, l'ajout d'un article sans stock est possible et la
  quantité du panier n'est plus plafonnée. Test : `sale_product_panel_test.dart`.
  Reste : en repassant en vente, un panier déjà rempli au-delà du stock n'est pas ramené au stock.
- [x] **3. Historique : tout est chargé, plantage au-delà d'environ 30 000 ventes** :
  `SaleLocalDatasource.getAll` charge toutes les ventes et place tous leurs identifiants dans une
  seule clause `IN (…)` (plafond de variables de SQLite). Pas de période par défaut (même défaut que
  la caisse avant son point 5).
  → Fait : `getAll({from, to})` filtre en base ; lignes, paiements, dépenses et clients sont lus par
  sous-requête (plus de liste d'identifiants en paramètre). Période transmise par `LoadSalesRequested`
  → `GetSalesByShop` → repository (qui renvoie désormais `DatabaseFailure` en cas d'erreur).
  L'historique s'ouvre sur « Ce mois-ci » et recharge à chaque changement de période. Le BLoC ne relit
  plus tout l'historique après chaque vente (il est rechargé à son affichage). Tests : 40 000 ventes et
  filtre de période (`sale_local_datasource_test.dart`), période transmise (`sale_bloc_test.dart`).
- [x] **4. Vider le panier sans confirmation** : l'icône corbeille de l'en-tête efface tout le panier
  d'un clic.
  → Fait : `showConfirmDialog` (« Retirer tous les articles du panier ? »), info-bulle « Vider le
  panier » au lieu de « Supprimer ». Test : `sale_cart_panel_test.dart`.

## 🟠 Fonctionnel

- [x] **5. Lecture de code-barres** : la recherche ne porte que sur le nom ; une douchette (code puis
  Entrée) ne fait rien. Rechercher aussi par code-barres, et Entrée ajoute l'article trouvé.
  → Fait : recherche sur le nom ou le code-barres ; Entrée ajoute l'article au code-barres exact, sinon
  l'unique résultat, puis vide la recherche en gardant le focus (champ en `autofocus`). Un article déjà
  au panier voit sa quantité augmenter ; hors remboursement, « Stock insuffisant » au-delà du stock ;
  code inconnu : « Aucun article ne correspond à ce code ». Tests : `sale_product_panel_test.dart`.
- [x] **6. Montant reçu et monnaie à rendre** pour une vente en espèces.
  → Fait : `SaleCashChange` (`sale_cash_change.dart`) sous les modes de paiement, en vente « Espèces »
  avec un panier non vide : « À rendre » ou « Reste à payer », recalculé quand le total change.
  Indicatif (non enregistré, ne bloque pas la validation) ; remis à zéro à chaque vente.
  Test : `sale_cash_change_test.dart`.
- [x] **7. Ticket de vente** : aucune impression, ni à la vente ni depuis l'historique (`pdf` et
  `printing` déjà dans le projet).
  → Fait : ticket 80 mm (`SaleTicketService`, police Sora) : boutique, type, n° (8 premiers caractères
  de l'identifiant), date, lignes avec remise, total, mode de paiement ou client. Case « Imprimer le
  ticket » dans le panier, mémorisée (`SaleTicketSettings`, stockage sécurisé déjà en place) : la
  fenêtre d'impression s'ouvre après la vente. Réimpression depuis le détail d'une vente (icône
  imprimante). Échec : « Impossible d'imprimer le ticket ». `PrintSaleTicket` → repository.
  Tests : `sale_ticket_service_test.dart`, `sale_bloc_test.dart`, `sale_cart_panel_test.dart`.
- [x] **8. Remboursement rattaché à une vente / annulation** : le remboursement est libre (n'importe
  quel article, prix du jour, quantité quelconque) ; le détail d'une vente est en lecture seule, sans
  annulation.
  → Écarté (2026-11-02) : le remboursement libre est conservé, ouvert à tous les utilisateurs (voulu :
  le gérant peut être absent ; trace dans le journal d'activité). Limites connues et acceptées :
  montant au prix du jour (pas au prix payé, ni promotion ni remise d'origine), remboursement possible
  d'un article vendu à crédit non réglé, pas d'annulation (une vente saisie par erreur se rembourse).
- [x] **9. Paiement fractionné et acompte** : un seul mode de paiement par vente ; pas d'acompte à la
  création d'un crédit.
  → Fait (sans migration : `payments` accepte déjà plusieurs lignes par vente) : lien « Plusieurs modes »
  en vente au comptant (`SaleSplitPayment`, `sale_payment_parts.dart`) : lignes mode + montant, la
  première propose le total, chaque ligne ajoutée le reste ; validation si la somme égale le total ;
  monnaie à rendre sur la part en espèces ; `sales.payment_method` vide si plusieurs modes. Crédit :
  « Acompte (facultatif) » et son mode (`SaleDownPayment`), strictement inférieur au total, enregistré
  comme paiement à la date de la vente. Ticket : une ligne par paiement, « Reste dû » pour un crédit.
  Journal : « Espèces 15 000 + Wave 5 000 », « Crédit · Acompte Espèces 10 000 ». Le remboursement
  garde un seul mode (choix utilisateur). Tests : datasource, journal, composants, panier.
- [x] **10. Remise** : montant par ligne seulement ; pas de pourcentage ni de remise globale.
  → Fait : fenêtre de remise commune F / % (`sale_discount_dialog.dart`, montant calculé affiché, plafonné
  à la base), pour une ligne et pour la vente. Remise globale portée par la vente (pas répartie sur
  les lignes, choix utilisateur) : migration v17 (`sales.discount`, 0 par défaut), `CartDiscountUpdated`
  / `CartReady.discount` (remise à zéro quand le panier est vidé), pied du panier « Sous-total /
  Remise / Total », total enregistré remise déduite. Ticket, détail, export (colonne « Remise ») et
  journal la mentionnent. Limite connue : le récapitulatif par article ignore la remise globale.
  Migrations décalées : synchronisation incrémentale en v18, clôture de caisse en v18 ou v19.
- [x] **11. Créer un client pendant une vente à crédit** (aujourd'hui, il faut quitter l'écran).
  → Fait : bouton « Nouveau client » dans la fenêtre de choix du client ; le formulaire de l'écran
  Clients devient public (`ClientFormDialog`, retourne le client saisi). Le client est sélectionné une
  fois son enregistrement confirmé (`ClientOperationSuccess`, liste rechargée) ; en cas d'échec,
  message d'erreur et aucune sélection. Tests : `sale_cart_panel_test.dart`.
- [x] **20. Auteur de chaque vente et remboursement** : la table `sales` n'enregistre pas l'utilisateur ;
  seul le journal d'activité le nomme, sans identifiant de la vente (rapprochement à la main par
  l'heure et le montant). Enregistrer l'utilisateur (identifiant et nom) sur la vente (migration),
  l'afficher dans le détail, l'historique et l'export ; ajouter l'identifiant de la vente au journal.
  → Fait : migration v16 (`sales.user_id`, `sales.user_name`, null pour les ventes existantes) ; le
  repository enregistre l'utilisateur connecté (`UserService`) ; « Par … » dans le détail, colonne
  « Utilisateur » dans l'historique et l'export ; le journal commence par le numéro de ticket
  (« Ticket n° … · montant · paiement »). Numéros de migration décalés : synchronisation incrémentale
  en v17, clôture de caisse en v17 ou v18. Non envoyé au serveur : le backend ignore ces colonnes.
- [x] **12. Historique** : réservé aux administrateurs (un caissier ne voit pas ses ventes du jour) ;
  pas de filtre « Remboursement », pas de recherche (client, article, montant), pas de total sur la
  période filtrée.
  → Fait : historique laissé aux administrateurs (choix utilisateur : le caissier ne le voit pas). Filtre
  « Remboursement » ; recherche par client (nom, téléphone), article ou montant (`matchesSaleQuery`) ;
  en-tête « n ventes · Vendu … · Remboursé … » sur les ventes filtrées. Tests :
  `sale_history_view_test.dart`.

## 🟡 Confort

- [x] **13. Clics en trop** : mode de paiement remis à zéro après chaque vente ; un article déjà au
  panier ne peut plus être ajouté depuis la liste (coche) ; cliquer sur la ligne d'un article ne
  l'ajoute pas.
  → Fait : le dernier mode d'une vente au comptant (un seul mode) est reproposé à la vente suivante et
  en revenant au mode Caisse (mémoire de la session) ; un article déjà au panier garde son bouton
  d'ajout (quantité + 1, dans la limite du stock) à côté de la coche ; un clic sur la ligne ajoute
  l'article. Tests : `sale_product_panel_test.dart`, `sale_cart_panel_test.dart`.
- [x] **14. Clavier** : pas de raccourci pour valider ; Entrée dans la recherche n'ajoute rien ; boutons
  de quantité, modes de paiement, mode de vente, choix du client et remise en `GestureDetector`
  (inaccessibles au clavier).
  → Fait : F12 valide la vente (où que soit le focus dans l'écran de vente, ignorée si une fenêtre est
  ouverte ; info-bulle « Valider (F12) ») ; Entrée dans la recherche ajoute l'article (point 5).
  Quantités (+, −, saisie), remise de ligne, modes de paiement, mode de vente, choix du client et
  clients de la liste passent par `_Pressable` (Tab, Entrée ou Espace, bordure ou fond au focus).
  Tests : F12 dans `sale_cart_panel_test.dart`.
- [x] **15. Panier perdu à la fermeture** : `CartRepositoryImpl` le garde en mémoire seulement.
  → Fait (en base, choix utilisateur) : migration v18, tables `cart_items` (articles dans l'ordre
  d'ajout, quantité, remise de ligne, promotion) et `cart` (ligne unique : remise globale), non
  synchronisées. `CartLocalDatasource` ; `CartRepositoryImpl` en base (erreurs → `DatabaseFailure`) ;
  remise globale via `GetCartDiscount` / `UpdateCartDiscount`. Le panier est rechargé au démarrage
  (`CartLoaded`), vidé après la vente. Mode de paiement et client ne sont pas conservés.
  Migrations décalées : synchronisation incrémentale en v19, clôture de caisse en v19 ou v20.
  Tests : `cart_local_datasource_test.dart`, `cart_bloc_test.dart`, migration.

## 🧹 Code

- [x] **16. `sale_cart_panel.dart` : 1 213 lignes**, dix widgets dans un fichier ; facteur d'échelle
  maison `_s` calculé sur la hauteur de la fenêtre.
  → Fait (le fichier était monté à 1 398 lignes) : découpé en `part` (widgets toujours privés, code
  déplacé sans changement) : `sale_cart_panel.dart` (panneau, état, validation, 514 lignes),
  `sale_cart_item_row.dart` (ligne, quantités, remise), `sale_client_picker.dart` (choix du client),
  `sale_cart_controls.dart` (mode de vente, modes de paiement, case ticket, `_Pressable`, panier vide) ;
  les quatre fichiers formatés. Les nouveaux composants des points 6, 9 et 10 sont déjà dans leurs
  propres fichiers. Le facteur d'échelle `_s` est conservé (le remplacer change l'affichage).
- [x] **17. Textes en dur** : `'/ unité'`, `'Rechercher…'`, `'0'`, `'$count article…'`,
  `'$count vente…'` ; police `'JetBrainsMono'` écrite plusieurs fois au lieu d'`AppTextStyles`.
  → Fait : « / unité », « Rechercher… », nombre d'articles (« n vente(s) » au point 12), en-têtes de
  l'export (« Tél. client », « Réduction »), catégorie de dépense et motifs des mouvements d'un
  remboursement ou d'une vente (valeurs inchangées : la migration v13 reconnaît leurs préfixes) dans
  `AppTexts` ; `AppTextStyles.fontFamilyMono` remplace `'JetBrainsMono'` dans le panier.
- [x] **18. Tests** : aucun test du panier, du BLoC des ventes ni de l'écran (seul le datasource est
  couvert). Le détail d'une vente recharge ses lignes (`LoadSaleItemsRequested`) alors qu'elles sont
  déjà chargées avec l'historique.
  → Fait : tests ajoutés au fil des points — BLoC des ventes (`sale_bloc_test.dart`), panier
  (`cart_bloc_test.dart`, `cart_local_datasource_test.dart`), écrans (`sale_cart_panel_test.dart`,
  `sale_product_panel_test.dart`, `sale_history_view_test.dart`, composants de règlement, remise,
  monnaie), ticket et repository. Le détail n'envoie plus `LoadSaleItemsRequested`.
- [x] **21. Code mort après le point 18** : plus personne n'envoie `LoadSaleItemsRequested` ni n'écoute
  `SaleItemsLoading` / `SaleItemsLoaded` ; `GetSaleItems`, `SaleRepository.getItems` et
  `SaleLocalDatasource.getItems` ne servent plus. À supprimer.
  → Supprimés : événement, états, use case (`get_sale_items.dart`), méthodes du repository et du
  datasource, enregistrement DI et mocks des tests.
- [x] **19. Plantage si un client a un nom vide** : `widget.client.name[0]` (`_ClientTile`).
  → Corrigé : `Client.initial` (première lettre du nom sans espaces, « ? » si vide), utilisé par
  `_ClientTile` et par la liste des clients (`client_table.dart`, même plantage). Test : `client_test.dart`.
