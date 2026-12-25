// ─────────────────────────────────────────────
//  MEPOV — TEXTES DE L'APPLICATION
//  Centralisation de tous les textes en dur
//  Pour faciliter la maintenance et l'i18n future
// ─────────────────────────────────────────────

class AppTexts {
  AppTexts._();

  // ───────────────────────────────────────────
  //  GÉNÉRIQUE
  // ───────────────────────────────────────────

  static const String appName = 'Mepov';

  /// Lettre du logo (écran de lancement, barre latérale).
  static const String appInitial = 'M';

  /// Horloge de la barre du haut : « Lun 2 Nov 2026 ».
  static const List<String> clockWeekdays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  static const List<String> clockMonths = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
  static const String appSubtitle = 'Point de vente intelligent';
  static const String copyright = '© 2026 Mepov. Tous droits réservés.';

  static const String loading = 'Chargement...';
  static const String process = 'Traitement...';
  static const String success = 'Succès';
  static const String error = 'Erreur';
  static const String noData = 'Aucune donnée';
  static const String close = 'Fermer';
  static const String back = 'Retour';
  static const String refresh = 'Rafraîchir';
  static const String tableNoResults = 'Aucun résultat';
  static const String tableNoResultsHint = 'Aucun élément ne correspond à la recherche ou aux filtres';
  static const String tableClearFilters = 'Effacer les filtres';
  static const String tableSortedAscending = 'Trié par ordre croissant';
  static const String tableSortedDescending = 'Trié par ordre décroissant';
  static const String currency = 'XOF';
  static const String confirm = 'Confirmer';
  static const String cancel = 'Annuler';
  static const String delete = 'Supprimer';
  static const String edit = 'Modifier';
  static const String save = 'Enregistrer';
  static const String add = 'Ajouter';
  static const String search = 'Rechercher';
  static const String searchClear = 'Effacer la recherche';
  static const String filter = 'Filtrer';
  static const String export = 'Exporter';
  static const String apply = 'Appliquer';
  static const String retry = 'Réessayer';

  // ───────────────────────────────────────────
  //  AUTHENTIFICATION
  // ───────────────────────────────────────────

  static const String authBrandingHeadline = 'Votre point\nde vente,\nréinventé.';
  static const String authFeature1 = 'Gestion rapide et intuitive';
  static const String authFeature2 = 'Sécurité des données garantie';
  static const String authFeature3 = 'Statistiques en temps réel';

  static const String authTitle = 'Bon retour';
  static const String authSubtitle = 'Connectez-vous pour accéder à votre espace';
  static const String authLoginButton = 'Se connecter';
  static const String authLogout = 'Se déconnecter';
  static const String authLogoutConfirm = 'Voulez-vous vous déconnecter ?';

  static const String usernameLabel = 'Nom d\'utilisateur';
  static const String usernameHint = 'Entrez votre identifiant';
  static const String usernameError = 'Veuillez entrer votre nom d\'utilisateur';

  static const String emailLabel = 'Adresse email';
  static const String emailHint = 'Entrez votre adresse email';
  static const String emailError = 'Veuillez entrer votre adresse email';

  static const String passwordLabel = 'Mot de passe';
  static const String passwordHint = 'Entrez votre mot de passe';
  static const String passwordError = 'Veuillez entrer votre mot de passe';
  static const String passwordPlaceholder = '••••••••';
  static const String passwordShow = 'Afficher le mot de passe';
  static const String passwordHide = 'Masquer le mot de passe';
  static const String passwordConfirmLabel = 'Confirmer le mot de passe';
  static const String passwordMismatch = 'Les mots de passe ne correspondent pas';
  static const String passwordMinLength = 'Le mot de passe doit contenir au moins 6 caractères';
  static const String userPasswordChangeLabel = 'Nouveau mot de passe (laisser vide pour ne pas changer)';
  static const String userPasswordChangeHint = '••••••••';

  static const String pinTitle = 'Entrez votre code PIN';
  static const String pinError = 'Code PIN incorrect';

  // ───────────────────────────────────────────
  //  PREMIÈRE CONFIGURATION
  // ───────────────────────────────────────────

  static const String firstSetupStep1Title = 'Créer un\nadministrateur.';
  static const String firstSetupStep2Title = 'Configurer\nle serveur.';
  static const String firstSetupStep1Label = 'Créer le compte administrateur';
  static const String firstSetupStep2Label = 'Configurer le serveur';
  static const String firstSetupStep1Subtitle = 'Ce compte vous permettra d\'administrer l\'application';
  static const String firstSetupStep2Subtitle = 'Renseignez les informations de connexion au serveur';
  static const String firstSetupStep3Title = 'Créer votre\nboutique.';
  static const String firstSetupStep3Label = 'Créer la boutique';
  static const String firstSetupStep3Subtitle = 'Donnez un nom à votre point de vente';
  static const String firstSetupShopNameLabel = 'Nom de la boutique';
  static const String firstSetupShopNameHint = 'Ex : Boutique centrale';
  static const String firstSetupNext = 'Continuer';
  static const String firstSetupFinish = 'Terminer la configuration';

  static const String userSetupTitle = 'Créer un compte administrateur';
  static const String userSetupSubtitle = 'Ce compte vous permettra d\'accéder à l\'application';
  static const String userSetupNameLabel = 'Nom complet';
  static const String userSetupNameHint = 'Ex : Jean Dupont';
  static const String userSetupPinLabel = 'Code PIN (6 chiffres)';
  static const String userSetupPinConfirmLabel = 'Confirmer le code PIN';
  static const String userSetupPinMismatch = 'Les codes PIN ne correspondent pas';
  static const String userSetupPinLength = 'Le code PIN doit contenir 6 chiffres';
  static const String userSetupSuccess = 'Compte créé avec succès';
  static const String userSetupSubmit = 'Créer le compte';

  static const String authTokenMissing = 'Token absent de la réponse';
  static const String authError = 'Vos informations sont incorrectes.';
  static const String authSessionExpired = 'La session a expirée';
  static const String authNoSession = 'Aucune session trouvée';
  static const String authOfflineSuccess = 'Connexion hors-ligne';
  static const String authOfflineNoToken = 'Aucune session précédente — une première connexion en ligne est requise';
  static const String authOfflineInvalidCredentials = 'Identifiants incorrects';
  static const String dashboardOfflineNoCache = 'Aucune donnée en cache — une première connexion en ligne est requise';
  static const String dashboardOfflineBanner = 'Données en cache du';
  static const String offlineCacheBanner = 'Mode hors-ligne — données du cache local';

  static const String syncButton       = 'Synchroniser';
  static const String syncInProgress   = 'Synchronisation...';
  static const String syncSuccess      = 'Synchronisé';
  static const String syncError        = 'Échec de la synchronisation';

  // ───────────────────────────────────────────
  //  NAVIGATION
  // ───────────────────────────────────────────

  static const String navDashboard = 'Tableau de bord';
  static const String navProducts = 'Articles';
  static const String navSales = 'Vente';
  static const String navCredits = 'Crédit';
  static const String navExpenses = 'Dépense';
  static const String navClosure = 'Clôture de caisse';
  static const String navCashierHistory = 'Historique de caisse';
  static const String navClients = 'Clients';
  static const String navUsers = 'Utilisateurs';
  static const String navLogout = 'Déconnexion';
  static const String navServer = 'Serveur';
  static const String navLogs = 'Journal';
  static const String navBackup = 'Sauvegarde';

  static const String navCollapse = 'Réduire le menu';
  static const String navExpand = 'Agrandir le menu';
  static String navShortcut(int number) => 'Ctrl+$number';

  /// Info-bulle d'une entrée du menu réduit : « Vente (Ctrl+3) ».
  static String navLabelWithShortcut(String label, String shortcut) => '$label ($shortcut)';
  static const String navSectionPrincipal = 'Principal';
  static const String navSectionFinances = 'Finances';
  static const String navSectionAdmin = 'Admin';
  static const String navSectionSession = 'Session';

  // ───────────────────────────────────────────
  //  RÔLES
  // ───────────────────────────────────────────

  static const String roleAdmin = 'Administrateur';
  static const String roleCashier = 'Caissier';
  static const String roleUser = 'Utilisateur';

  // ───────────────────────────────────────────
  //  CAISSE
  // ───────────────────────────────────────────

  static const String cashierTitle = 'Historique de caisse';
  static const String cashierPayment = 'Paiement';
  static const String cashierExpense = 'Dépense';
  static const String cashierRefund = 'Remboursement';
  static const String cashierTotal = 'Total';
  static const String cashierDate = 'Date';

  static const String cashierExportList = 'Liste des caisses';

  static const String cashierEmptyTitle = 'Aucune caisse trouvée';
  static const String cashierEmptySubtitle = 'Les données de caisse apparaîtront ici';
  static const String cashierEmptyFiltered = 'Aucune opération sur la période';
  static const String cashierClearFilter = 'Effacer le filtre';

  static const String cashierExportSuccess = 'Export réussi';
  static const String cashierExportError = 'Erreur lors de l\'export';

  static const String cashierDetailSales    = 'Ventes et crédits';
  static const String cashierDetailRefunds  = 'Remboursements';
  static const String cashierDetailExpenses = 'Dépenses';
  static const String cashierDetailEmpty    = 'Aucune opération';
  static const String cashierDayOne         = 'jour';
  static const String cashierDayMany        = 'jours';
  static String cashierRegisterCount(int count) => '$count caisse${count > 1 ? 's' : ''}';
  static const String cashierByMethod       = 'Encaissements par mode';
  static const String cashierCashBalance    = 'Espèces attendues en caisse';

  static const String cashierSummaryPayment = 'Encaissements';
  static const String cashierSummaryExpense = 'Dépenses';
  static const String cashierSummaryRefund  = 'Remboursements';
  static const String cashierSummaryNet     = 'Net';
  static const String cashierSummaryCash    = 'Espèces attendues';
  static const String cashierCardCash       = 'En caisse';

  // ───────────────────────────────────────────
  //  PRODUITS
  // ───────────────────────────────────────────

  // ── Promotions ────────────────────────────────────────────────────────
  static const String navPromotions              = 'Promotions';
  static const String promotionTitle             = 'Promotions';
  static const String promotionAdd               = 'Nouvelle promotion';
  static const String promotionEmpty             = 'Aucune promotion';
  static const String promotionEmptySubtitle     = 'Créez votre première promotion';
  static const String promotionDeleteConfirm     = 'Supprimer cette promotion ?';
  static const String promotionProductLabel      = 'Produit';
  static const String promotionTypeLabel         = 'Type de remise';
  static const String promotionTypePercentage    = 'Pourcentage (%)';
  static const String promotionTypeFixed         = 'Montant fixe';
  static const String promotionValueLabel        = 'Valeur';
  static const String promotionValueHintPct      = 'Ex : 20';
  static const String promotionValueHintFixed    = 'Ex : 500';
  static const String promotionStartDateLabel    = 'Date de début';
  static const String promotionEndDateLabel      = 'Date de fin';
  static const String promotionStatusActive      = 'Active';
  static const String promotionStatusExpired     = 'Expirée';
  static const String promotionStatusUpcoming    = 'À venir';
  static const String promotionPercentageMax     = 'Max 100 %';
  static String promotionProductStock(int quantity) => 'Stock : $quantity';

  static const String productTitle = 'Gestion des articles';
  static const String productName = 'Nom';
  static const String productDescription = 'Description';
  static const String productPrice = 'Prix';
  static const String productPurchasePrice = 'Prix d\'achat';
  static const String productPurchasePriceHint = 'Facultatif';
  static const String productQuantity = 'Quantité';
  static const String productBarcode = 'Code-barres';
  static const String productAlert = 'Seuil d\'alerte';
  static const String productDate    = 'Date d\'ajout';

  static const String productEmptyTitle = 'Aucun article';
  static const String productAddSubtitle = 'Renseignez les informations du nouvel article';
  static const String productEditSubtitle = 'Modifiez les informations de l\'article';
  static const String productEmptySubtitle = 'Ajoutez votre premier article';
  static const String productDeleteConfirm = 'Voulez-vous supprimer cet article ?';
  static const String productDeleteBlockedByMovements = 'Impossible de supprimer un article ayant des mouvements de stock';

  static const String productAlreadyExists = 'Ce produit existe déjà';
  static const String productRegistered = 'Produit enregistré avec succès';
  static const String productUpdated = 'Produit modifié avec succès';
  static const String productDeleted = 'Produit supprimé avec succès';

  static const String productTabList       = 'Articles';
  static const String productTabStats      = 'Statistiques';
  static const String productStatsTotal    = 'Total articles';
  static const String productStatsPurchaseValue = 'Valeur au prix d\'achat';
  static const String productStatsSaleValue     = 'Valeur au prix de vente';
  static String productStatsMissingPurchasePrice(int count) =>
      count == 1 ? '1 article sans prix d\'achat' : '$count articles sans prix d\'achat';
  static const String productStatsLowStock = 'En alerte';
  static const String productStatsLowStockList  = 'Articles en alerte de stock';
  static const String productStatsLowMovement   = 'Faible taux de mouvement';
  static String productStatsLowMovementHint(int maxMovements, int days) =>
      'Moins de $maxMovements mouvements en $days jours (articles créés depuis plus de $days jours)';
  static const String productStatsBestSellers   = 'Plus vendus';
  static const String productStatsWorstSellers  = 'Moins vendus';
  static const String productStatsNoSales       = 'Aucune vente sur la période';
  static const String productStatsSortQuantity  = 'Par quantité';
  static const String productStatsSortRevenue   = 'Par chiffre d\'affaires';
  /// Quantité suivie de « unité », au pluriel au-delà de 1 (0 et les négatifs restent au singulier).
  static String productStatsUnits(int count) => count > 1 ? '$count unités' : '$count unité';
  static const String productStatsNoProducts    = 'Aucun article';
  static const String productStatsNoLowStock    = 'Aucun article en alerte de stock';
  static const String productStatsNoLowMovement = 'Aucun article peu mouvementé';

  static const String clientTitle = 'Clients';
  static const String clientSelect = 'Sélectionner un client';
  static const String clientNew = 'Nouveau client';
  static const String clientName = 'Nom';
  static const String clientPhone = 'Téléphone';
  static const String clientAddSubtitle = 'Renseigner les informations du nouveau client';
  static const String clientEditSubtitle = 'Modifier les informations du client';
  static const String clientEmptyTitle = 'Aucun client';
  static const String clientEmptySubtitle = 'Ajoutez votre premier client';
  static const String clientDeleted = 'Client supprimé avec succès';
  static const String clientDeleteConfirm = 'Êtes-vous sûr de vouloir supprimer ce client ?';
  static const String clientDeleteBlockedByCredits = 'Impossible de supprimer un client ayant des crédits en cours';
  static const String customerAlreadyExists = 'Ce client existe déjà';
  static const String customerRegistered = 'Client enregistré avec succès';
  static const String customerUpdated = 'Client modifié avec succès';
  static const String customerDeleted = 'Client supprimé avec succès';

  // ───────────────────────────────────────────
  //  VENTES
  // ───────────────────────────────────────────

  static const String saleTitle = 'Ventes';
  static const String saleCart = 'Panier';
  static const String saleTransaction = 'Transaction';
  static const String saleBrut = 'Brut';
  static const String saleDiscount = 'Réduction';
  static const String saleNet = 'Net';
  static const String saleStatus = 'Statut';
  static const String saleType = 'Type';
  static const String saleCartEmpty = 'Panier vide';
  static const String saleCartEmptySubtitle = 'Ajoutez des produits pour commencer';
  static const String saleCartClear = 'Vider le panier';
  static const String saleCartClearConfirm = 'Retirer tous les articles du panier ?';
  static const String saleSearchHint = 'Rechercher ou scanner un article (« 3* » devant : 3 unités)';
  static const String saleScanNotFound = 'Aucun article ne correspond à ce code';
  static const String saleOutOfStock = 'Stock insuffisant';
  static const String saleCashReceived = 'Montant reçu';
  static const String saleChangeDue = 'À rendre';
  static const String saleAmountMissing = 'Reste à payer';
  static const String saleTicketPrint = 'Imprimer le ticket';
  static const String saleTicketSale = 'Vente';
  static const String saleTicketError = "Impossible d'imprimer le ticket";
  static const String saleTicketReduction = 'Remise';
  static const String saleTicketThanks = 'Merci de votre visite';
  static String saleTicketNumber(String saleId) =>
      'Ticket n° ${saleId.substring(0, saleId.length < 8 ? saleId.length : 8).toUpperCase()}';
  static const String saleUser = 'Utilisateur';
  static const String unknownInitial = '?';
  static const String saleExportClientPhone = 'Tél. client';
  static const String saleRefundExpenseCategory = 'Remboursement';
  static String saleUnitPrice(String price) => '$price / unité';
  static const String saleProductsTitle = 'Articles';
  static String saleProductCount(int count) => '$count article${count > 1 ? 's' : ''}';
  // Motifs des mouvements de stock : la migration v13 reconnaît ces préfixes (« vente # », « remboursement # »).
  static String saleMovementReason(String saleId) => 'vente #$saleId';
  static String refundMovementReason(String saleId) => 'remboursement #$saleId';
  static const String saleConfirmShortcut = 'Valider (F12)';
  static const String saleAddProduct = 'Ajouter au panier';
  static const String saleInCart = 'Dans le panier';
  static const String saleCartRemove = 'Retirer du panier';
  static const String saleQuantityIncrease = 'Augmenter la quantité';
  static const String saleQuantityDecrease = 'Diminuer la quantité';
  static const String saleConfirmKey = 'F12';
  static String salePaymentKey(int number) => 'F$number';
  static const String saleMissingMethod = 'Choisissez un mode de paiement';
  static const String saleMissingClient = 'Choisissez un client pour la vente à crédit';
  static const String saleMissingDownPayment = 'L\'acompte doit être inférieur au total';
  static const String saleMissingSplitAmount = 'Chaque part doit avoir un montant';
  static String saleMissingSplitRest(String amount) => 'Reste à répartir : $amount';
  static String saleMissingSplitExcess(String amount) => 'Les parts dépassent le total de $amount';
  static const String saleHistorySearchHint = 'Client, article ou montant';
  static String saleHistoryCount(int count) => '$count vente${count > 1 ? 's' : ''}';
  static String saleHistorySold(String amount) => 'Vendu $amount';
  static String saleHistoryRefunded(String amount) => 'Remboursé $amount';
  static const String saleSplitPayment = 'Plusieurs modes';
  static const String saleSinglePayment = 'Un seul mode';
  static const String saleSplitAdd = 'Ajouter un mode';
  static const String saleSplitRemaining = 'Reste à répartir';
  static const String saleSplitExcess = 'Excédent';
  static const String saleDownPayment = 'Acompte (facultatif)';
  static const String saleDownPaymentTooHigh = "L'acompte doit être inférieur au total";
  static const String saleRemainingDue = 'Reste dû';
  static const String saleAmount = 'Montant';
  static String saleDownPaymentLog(String parts) => 'Acompte $parts';
  static const String saleSubtotal = 'Sous-total';
  static const String percent = '%';
  static const String saleGlobalDiscount = 'Remise';
  static String saleGlobalDiscountLog(String amount) => 'Remise $amount';
  static String saleDiscountPercentOf(String percent, String amount) => '$percent % = $amount';
  static String saleBy(String name) => 'Par $name';
  static const String salePaymentMethod = 'Moyen de paiement';
  static const String salePayments = 'Paiements';
  static const String saleConfirm = 'Confirmer la vente';
  static const String saleCash = 'Espèces';
  static const String saleCard = 'Carte';
  static const String saleNita = 'Nita';
  static const String saleAmana = 'Amana';
  static const String saleWave = 'Wave';
  static const String saleCredit = 'Crédit';
  static const String saleDate = 'Date';
  static const String closureReasonChangeError = 'Erreur de rendu de monnaie';
  static const String closureReasonUnrecordedSale = 'Vente non saisie';
  static const String closureReasonUnrecordedExpense = 'Dépense non saisie';
  static const String closureReasonLossOrTheft = 'Perte ou vol';
  static const String closureReasonOther = 'Autre';
  static const String ticketZTitle = 'TICKET Z';
  static const String ticketZError = 'Impossible d\'imprimer le ticket Z';
  static String ticketZName(int number) => 'Z n°$number';
  static String ticketZNumber(int number) => 'N° $number';
  static const String ticketZPeriod = 'Période';
  static const String ticketZFrom = 'Du';
  static const String ticketZTo = 'Au';
  static const String ticketZPayments = 'Encaissements';
  static const String ticketZPaymentsTotal = 'Total encaissé';
  static const String ticketZExpenses = 'Dépenses';
  static const String ticketZRefunds = 'Remboursements';
  static const String ticketZCashPart = 'dont espèces';
  static const String ticketZNet = 'Net';
  static const String ticketZExpected = 'Espèces attendues';
  static const String ticketZCounted = 'Espèces comptées';
  static const String ticketZGap = 'Écart';
  static const String ticketZReason = 'Motif';
  static const String ticketZComment = 'Commentaire';
  static const String ticketZSalesCount = 'Nombre de ventes';
  static const String ticketZExpensesCount = 'Nombre de dépenses';
  static String ticketZClosedBy(String name) => 'Clôturé par $name';

  // ───────────────────────────────────────────
  //  CLÔTURE DE CAISSE
  // ───────────────────────────────────────────

  static String closureLogJust(int number) => 'Z n°$number · Juste';
  static String closureLogGap(int number, String gap) => 'Z n°$number · Écart $gap';
  static String closureLogCount(String counted, String gap) => 'Compté $counted · Écart $gap';
  static const String closureTitle = 'Clôture de caisse';
  static const String closurePendingTitle = 'Clôture de la veille à faire';
  static const String closurePendingMessage =
      'La caisse d\'un jour précédent n\'est pas clôturée. Les ventes et les autres écrans restent '
      'bloqués jusqu\'à sa clôture : comptez les espèces puis validez ci-dessous.';
  static String closureSince(String dateTime) => 'Caisse en cours depuis $dateTime';
  static const String closurePaymentsByMethod = 'Encaissements par mode';
  static const String closurePaymentsTotal = 'Total encaissé';
  static const String closureExpenses = 'Dépenses';
  static const String closureRefunds = 'Remboursements';
  static const String closureCashPart = 'dont espèces';
  static const String closureSalesCount = 'Nombre de ventes';
  static const String closureExpensesCount = 'Nombre de dépenses';
  static const String closureExpected = 'Espèces attendues';
  static const String closureCounted = 'Espèces comptées';
  static const String closureCountedHint = 'Montant compté dans le tiroir';
  static const String closureCountSubmit = 'Valider le comptage';
  static const String closureRecount = 'Recompter';
  static const String closureBlind =
      'Comptez les espèces du tiroir : les montants attendus s\'affichent une fois le comptage validé.';
  static const String closureGap = 'Écart';
  static const String closureReason = 'Motif';
  static const String closureReasonHint = 'Aucun motif';
  static const String closureComment = 'Commentaire';
  static const String closureCommentHint = 'Facultatif';
  static const String closureSubmit = 'Valider la clôture';
  static const String closureConfirmMessage =
      'La clôture est définitive : elle ne pourra plus être modifiée. Valider la clôture ?';
  static const String closureEmpty = 'Aucune opération depuis la dernière clôture';
  static String closureDone(int number) => 'Clôture Z n°$number enregistrée';
  static const String closurePrint = 'Imprimer le ticket Z';
  static const String closureNext = 'Voir la nouvelle caisse';
  static const String cashierHistoryOpen = 'Ouverte';
  static const String cashierHistoryJust = 'Juste';
  static String cashierHistoryGap(String gap) => 'Écart $gap';
  static String cashierHistoryPeriod(String from, String to) => '$from → $to';
  static const String cashierHistoryLegacy = 'Avant la mise en service';
  static const String cashierHistorySnapshot = 'Clôture';

  static const String saleTotal = 'Total';
  static const String saleItemsCount = 'Articles';
  static const String saleItemProduct = 'Produit';
  static const String saleItemQty = 'Qté';
  static const String saleItemUnitPrice = 'P.U.';
  static const String saleItemSubtotal = 'Sous-total';
  static const String saleCaisse = 'Caisse';
  static const String saleHistory        = 'Historique';
  static const String saleExportProducts = 'Produits vendus';
  static const String saleTotalQty       = 'Qté totale';
  static const String saleTotalReduction = 'Réduction totale';
  static const String saleClient  = 'Client';
  static const String saleCompleted        = 'Complétée';
  static const String saleDeferred         = 'En cours';
  static const String saleRefund           = 'Remboursement';
  static const String saleConfirmRefund    = 'Rembourser';
  static const String saleRefundDone       = 'Remboursement enregistré';
  static String saleRefundConfirm(String amount) =>
      'Rembourser $amount ? Les articles reviennent en stock et le montant sort de la caisse.';
  static const String saleSelectRefund     = 'Vente d\'origine (optionnel)';

  // ───────────────────────────────────────────
  //  CLIENTS
  // ───────────────────────────────────────────

  static const String customerTitle = 'Clients';
  static const String customerFirstname = 'Prénom';
  static const String customerLastname = 'Nom';
  static const String customerPhone = 'Téléphone';
  static const String customerCity = 'Ville';

  // ───────────────────────────────────────────
  //  CRÉDITS
  // ───────────────────────────────────────────

  static const String creditTitle   = 'Crédits';
  static const String creditCount   = 'Nb.';
  static const String creditPaid    = 'Payé';
  static const String creditRemain  = 'Restant';
  static const String creditPendingSalesOne  = 'vente en attente';
  static const String creditPendingSalesMany = 'ventes en attente';
  static const String creditDate    = 'Date';
  static const String creditPayment      = 'Enregistrer un paiement';
  static const String creditPaymentHint  = 'Montant reçu';
  static const String creditPaymentExceed = 'Le montant dépasse le restant dû';

  // ───────────────────────────────────────────
  //  DÉPENSES
  // ───────────────────────────────────────────

  static const String expenseTitle         = 'Dépenses';
  static const String expenseAmount        = 'Montant';
  static const String expenseDescription   = 'Description';
  static const String expenseCategory      = 'Catégorie';
  static const String expenseDate          = 'Date';
  static const String expensePaymentMethod = 'Moyen de paiement';
  static const String expenseNew           = 'Nouvelle dépense';
  static const String expenseEdit          = 'Modifier la dépense';
  static const String expenseDeleteConfirm = 'Voulez-vous supprimer cette dépense ?';
  static const String expenseEmpty                   = 'Aucune dépense';
  static const String expenseEmptySubtitle           = 'Enregistrez votre première dépense';

  static const String expenseCategoryTab             = 'Catégories';
  static const String expenseCategoryNew             = 'Nouvelle catégorie';
  static const String expenseCategoryEdit            = 'Modifier la catégorie';
  static const String expenseCategoryName            = 'Nom';
  static const String expenseCategoryDeleteConfirm   = 'Voulez-vous supprimer cette catégorie ?';
  static const String expenseCategoryEmpty           = 'Aucune catégorie';
  static const String expenseCategoryEmptySubtitle   = 'Créez votre première catégorie de dépense';
  static const String expenseCategorySelectHint      = 'Sélectionner une catégorie';

  // ───────────────────────────────────────────
  //  TABLEAU DE BORD
  // ───────────────────────────────────────────

  static const String dashboardTitle = 'Tableau de bord';
  static const String dashboardSubtitle = 'Vue d\'ensemble de votre activité';
  static const String dashboardBestSellers = 'Meilleures ventes';
  static String dashboardBestSellersPeriod(String period) => '$dashboardBestSellers · $period';
  static const String dashboardBestSellersEmpty = 'Aucune vente ce mois-ci';
  static const String dashboardStats       = 'Statistiques';
  static String dashboardMonthlyRevenue(int year) => 'Chiffre d\'affaires mensuel $year';
  static const String dashboardSales       = 'Ventes du jour';
  static const String dashboardClients     = 'Clients';
  static const String dashboardCA          = 'CA du jour';
  static const String dashboardEncaisse    = 'Encaissé du jour';
  static const String dashboardCredits     = 'Crédits en attente';
  static const String dashboardLowStock    = 'Stock faible';
  /// « 2 crédits · 15 000 » : nombre de crédits en attente et restant dû (déjà formaté).
  static String dashboardCreditsValue(int count, String amount) =>
      '$count crédit${count > 1 ? 's' : ''} · $amount';
  static String dashboardLowStockValue(int count) => '$count article${count > 1 ? 's' : ''}';
  static const String dashboardRecent      = 'Dernières ventes';
  static const String dashboardQty         = 'Qté vendue';

  // ───────────────────────────────────────────
  //  UTILISATEURS
  // ───────────────────────────────────────────

  static const String userTitle = 'Utilisateurs';
  static const String userAdd = 'Ajouter un utilisateur';
  static const String userEdit = 'Modifier l\'utilisateur';
  static const String userDelete = 'Supprimer l\'utilisateur';
  static const String userCreateError    = 'Cet utilisateur existe déjà.';
  static const String userAdminUnique    = 'Un seul administrateur est autorisé.';
  static const String usernameTaken      = 'Le nom d\'utilisateur a déjà été attribué.';
  static const String userEmpty          = 'Aucun utilisateur';
  static const String userEmptySubtitle  = 'Ajoutez des utilisateurs pour leur donner accès à l\'application';
  static const String userDeleteConfirm  = 'Supprimer cet utilisateur ? Cette action est irréversible.';
  static const String userRoleAdmin      = 'Administrateur';
  static const String userRoleCashier    = 'Caissier';
  static const String userRoleManager    = 'Manager';
  static const String userNameLabel      = 'Nom complet';
  static const String userNameHint       = 'Ex : Jean Dupont';
  static const String userPinLabel       = 'Code PIN (6 chiffres)';
  static const String userRoleLabel      = 'Rôle';

  // ───────────────────────────────────────────
  //  REMBOURSEMENTS
  // ───────────────────────────────────────────

  static const String refundTitle = 'Remboursements';
  static const String refundBrut = 'Montant brut';
  static const String refundNet = 'Montant net';

  // ───────────────────────────────────────────
  //  MOUVEMENTS
  // ───────────────────────────────────────────

  static const String movementTitle = 'Mouvements de stock';
  static const String movementAdd = 'Nouveau mouvement';
  static const String movementAddSubtitle = 'Renseignez le type, la quantité et les détails du mouvement';
  static const String movementEditSubtitle = 'Modifiez l\'origine, la destination ou le motif';
  static const String movementEmpty = 'Aucun mouvement';
  static const String movementEmptySubtitle = 'Les mouvements de ce produit apparaîtront ici';
  static const String movementStockIn = 'Entrée';
  static const String movementStockOut = 'Sortie';
  static const String movementAdjustment = 'Ajustement';
  static const String movementOrigin = 'Origine';
  static const String movementDestination = 'Destination';
  static const String movementReason = 'Motif';
  static const String movementType = 'Type';
  static const String movementDetails = 'Détails';
  static const String movementDate = 'Date';
  static String movementInsufficientStock(int available) => 'Stock insuffisant : $available disponible';
  static String movementCurrentStock(int quantity) => 'Stock : $quantity';
  static String movementCount(int count) => '$count mouvement${count > 1 ? 's' : ''}';
  static const String movementQuantityHint = '0';
  static const String movementReasonHint = 'Ex : Réassort hebdomadaire';
  static const String movementOriginHint = 'Ex : Fournisseur A';
  static const String movementDestinationHint = 'Ex : Entrepôt B';
  static const String movementSourceSale = 'Vente';
  static const String movementSourceRefund = 'Remboursement';
  static const String movementSourceTransfer = 'Transfert';

  // ───────────────────────────────────────────
  //  EXPORT
  // ───────────────────────────────────────────

  static const String exportSuccess = 'Export réussi';
  static const String exportError = 'Erreur lors de l\'export';
  static const String exportConfirm = 'Voulez-vous exporter ces données ?';

  // ───────────────────────────────────────────
  //  VALIDATION
  // ───────────────────────────────────────────

  static const String emptyField = 'Ce champ est obligatoire';
  static const String toShort = 'Trop court';
  static const String equalToZero = 'Doit être supérieur à zéro';
  static const String invalidFormat = 'Format invalide';
  static const String invalidDate = 'Date invalide';
  static const String invalidPhone = 'Numéro de téléphone invalide';
  static const String invalidEmail = 'Email invalide';
  static const String invalidAmount = 'Montant invalide';

  // ───────────────────────────────────────────
  //  DATES
  // ───────────────────────────────────────────

  static const String dateToday = 'Aujourd\'hui';
  static const String dateYesterday = 'Hier';
  static const String dateThisWeek = 'Cette semaine';
  static const String dateThisMonth = 'Ce mois-ci';
  static const String dateThisYear = 'Cette année';
  static const String dateCustom = 'Personnalisée';
  static const String dateRangePickerHelp = 'Choisir une période';
  static const String dateRangeClear = 'Effacer la période';

  // ───────────────────────────────────────────
  //  MESSAGES D'ERREUR
  // ───────────────────────────────────────────

  static const String errorGeneric = 'Une erreur est survenue';
  static const String errorConnection = 'Erreur de connexion';
  static const String errorDatabase = 'Erreur de base de données';
  static const String errorNetwork = 'Problème de réseau';
  static const String errorTimeout = 'Délai d\'attente dépassé';
  static const String errorUnauthorized = 'Accès non autorisé';
  static const String errorNotFound = 'Élément non trouvé';
  static const String errorAlreadyExists = 'Cet élément existe déjà';

  // ───────────────────────────────────────────
  //  SERVEUR
  // ───────────────────────────────────────────

  static const String serverTitle = 'Configuration du serveur';
  static const String serverSubtitle = 'Ajoutez et activez un serveur pour continuer';
  static const String serverAdd = 'Ajouter un serveur';
  static const String serverContinue = 'Continuer';
  static const String serverEmpty = 'Aucun serveur configuré';
  static const String serverEmptySubtitle = 'Ajoutez un serveur pour démarrer';
  static const String serverEmptyNotAdmin = 'Demandez à un administrateur d\'ajouter un serveur';
  static const String serverActivate = 'Activer';
  static const String serverActive = 'Actif';
  static String serverCount(int count) => '$count serveur${count > 1 ? 's' : ''}';
  static const String serverDelete = 'Supprimer';
  static const String serverNameLabel = 'Nom';
  static const String serverNameHint = 'Ex : Serveur local';
  static const String serverAddressLabel = 'Adresse';
  static const String serverAddressHint = 'Ex : 192.168.1.10 ou monserveur.com';
  static const String serverAddressInvalid = 'Adresse IP ou nom de domaine invalide';
  static const String serverPortLabel = 'Port';
  static const String serverPortHint = 'Ex : 8000';
  static const String serverEmailLabel = 'Email administrateur';
  static const String serverEmailHint = 'Ex : admin@example.com';
  static const String serverPasswordLabel = 'Mot de passe';
  static const String serverPasswordHint = '••••••••';
  static const String serverAdded = 'Serveur ajouté avec succès';
  static const String serverActivated = 'Serveur activé';
  static const String serverDeleted = 'Serveur supprimé';
  static const String serverDeleteConfirm = 'Voulez-vous supprimer ce serveur ?';
  static const String serverNoActive    = 'Aucun serveur actif. Veuillez en activer un.';
  static const String serverTokenLabel  = 'Collez votre token d\'authentification ci-dessous.';
  static const String serverTokenHint   = 'eyJ0eXAiOiJKV1QiLCJhbGci...';

  // ───────────────────────────────────────────
  //  TRANSFERTS
  // ───────────────────────────────────────────

  // ───────────────────────────────────────────
  //  BOUTIQUES DE DESTINATION
  // ───────────────────────────────────────────

  static const String transferShopsTitle         = 'Boutiques';
  static const String transferShopsSubtitle      = 'Boutiques vers lesquelles envoyer un transfert, fournies par le serveur';
  static const String transferShopsEmpty         = 'Aucune boutique';
  static const String transferShopsEmptySubtitle = 'La liste apparaîtra à la prochaine connexion au serveur';
  static const String transferSelectProduct      = 'Sélectionner un article';
  static const String transferSelectShop         = 'Sélectionner une boutique';

  // ───────────────────────────────────────────
  //  TRANSFERTS
  // ───────────────────────────────────────────

  static const String navTransfers = 'Transferts';
  static const String transferTitle = 'Transferts';
  static const String transferTabSent = 'Envois';
  static const String transferTabReceived = 'Reçus';
  static const String transferTabHistory = 'Historique';
  static const String transferSend = 'Envoyer';
  static const String transferSendTitle = 'Envoyer un transfert';
  static const String transferToShopLabel = 'Boutique destinataire';
  static const String transferToShopHint = 'Nom de la boutique';
  static const String transferProductLabel = 'Article';
  static const String transferProductHint = 'Nom de l\'article';
  static const String transferQuantityLabel = 'Quantité';
  static const String transferQuantityHint = 'Ex : 10';
  static const String transferSentSuccess = 'Transfert envoyé';
  static const String transferSentQueued = 'Transfert mis en file d\'attente (hors ligne)';
  static const String transferEmptyReceived = 'Aucun transfert reçu';
  static const String transferEmptyHistory = 'Aucun historique de transfert';
  static const String transferStatusPending = 'En attente';
  static const String transferStatusAcknowledged = 'Traité';
  static const String transferQuantityError = 'Quantité invalide';
  static const String transferQuantityExceedsStock = 'Quantité supérieure au stock disponible';

  // ───────────────────────────────────────────
  //  MESSAGES DE SUCCÈS
  // ───────────────────────────────────────────

  // ───────────────────────────────────────────
  //  JOURNAL D'ACTIVITÉ
  // ───────────────────────────────────────────

  static const String syncBlocked                 = 'Synchro bloquée';
  static const String syncTransferRejected        = 'Transfert refusé';
  static const String syncIssueUnauthorized       = 'Connexion au serveur expirée : reconnectez-vous depuis l\'écran Serveurs.';
  static const String syncIssueNoShop             = 'Aucune boutique associée à ce compte : contactez l\'administrateur du serveur.';
  static const String syncIssueInvalidData        = 'Données refusées par le serveur : le détail est dans le journal réseau.';
  static const String syncIssueServerError        = 'Erreur du serveur : nouvel essai automatique dans 5 minutes.';
  static const String syncUnreachableNoServer     = 'Aucun serveur actif : activez-en un depuis l\'écran Serveurs.';
  static const String syncUnreachableInsecure     = 'Connexion sécurisée refusée par ce poste (certificat) : le détail est dans le journal réseau.';
  static const String syncUnreachableNetwork      = 'Serveur injoignable : vérifiez la connexion internet.';
  static String syncIssueTransferRejected(String product, String toShop, String? reason) =>
      'Transfert refusé par le serveur ($product vers $toShop)${reason == null ? '' : ' : $reason'}. '
      'Le stock n\'a pas été décompté.';

  static const String logTitle           = 'Journal d\'activité';
  static const String logSubtitle        = 'Historique des actions effectuées';
  static const String logEmpty           = 'Aucune activité';
  static const String logEmptySubtitle   = 'Les actions effectuées apparaîtront ici';
  static const String logLoadError       = 'Impossible de charger le journal.';

  static const String logColAction       = 'Action';
  static const String logColUser         = 'Utilisateur';
  static const String logColDetails      = 'Détails';
  static const String logColDate         = 'Date';

  static const String logActionLogin          = 'Connexion';
  static const String logActionLogout         = 'Déconnexion';
  static const String logActionSaleCreated    = 'Vente créée';
  static const String logActionPaymentCreated = 'Paiement effectué';
  static const String logActionProductCreated = 'Produit ajouté';
  static const String logActionProductUpdated = 'Produit modifié';
  static const String logActionProductDeleted = 'Produit supprimé';
  static const String logActionUserCreated    = 'Utilisateur créé';
  static const String logActionUserUpdated    = 'Utilisateur modifié';
  static const String logActionUserDeleted    = 'Utilisateur supprimé';
  static const String logActionBackupCreated  = 'Sauvegarde créée';
  static const String logActionBackupRestored   = 'Sauvegarde restaurée';
  static const String logActionRefundCreated    = 'Remboursement effectué';
  static const String logActionExpenseCreated   = 'Dépense ajoutée';
  static const String logActionExpenseUpdated   = 'Dépense modifiée';
  static const String logActionExpenseDeleted   = 'Dépense supprimée';
  static const String logActionClientCreated    = 'Client ajouté';
  static const String logActionClientUpdated    = 'Client modifié';
  static const String logActionClientDeleted    = 'Client supprimé';
  static const String logActionMovementCreated  = 'Mouvement de stock ajouté';
  static const String logActionMovementUpdated  = 'Mouvement de stock modifié';
  static const String logActionTransferSent     = 'Transfert envoyé';
  static const String logActionPromotionCreated = 'Promotion créée';
  static const String logActionPromotionDeleted = 'Promotion supprimée';
  static const String logActionExpenseCategoryCreated = 'Catégorie de dépense ajoutée';
  static const String logActionExpenseCategoryUpdated = 'Catégorie de dépense modifiée';
  static const String logActionExpenseCategoryDeleted = 'Catégorie de dépense supprimée';
  static const String logActionRecipientCreated       = 'Destinataire ajouté';
  static const String logActionRecipientDeleted       = 'Destinataire supprimé';
  static const String logActionServerAdded            = 'Serveur ajouté';
  static const String logActionServerUpdated          = 'Serveur modifié';
  static const String logActionServerActivated        = 'Serveur activé';
  static const String logActionServerDeleted          = 'Serveur supprimé';
  static const String logActionFirstSetupCompleted    = 'Configuration initiale terminée';
  static const String logActionCashierClosed          = 'Caisse clôturée';
  static const String logActionCashierCounted         = 'Comptage avec écart';
  static const String logActionUnknown        = 'Action inconnue';

  // ───────────────────────────────────────────
  //  SAUVEGARDE
  // ───────────────────────────────────────────

  static const String backupTitle                 = 'Sauvegarde';
  static const String backupSubtitle              = 'Sauvegarder et restaurer les données de la boutique';
  static const String backupCreate                = 'Sauvegarder maintenant';
  static const String backupRestoreFromFile       = 'Restaurer depuis un fichier';
  static const String backupRestore               = 'Restaurer';
  static const String backupAutoTitle             = 'Sauvegardes automatiques';
  static const String backupAutoEmpty             = 'Aucune sauvegarde automatique';
  static const String backupAutoEmptySubtitle     = 'Une sauvegarde est créée à chaque fermeture de l\'application';
  static const String backupCreatedPrefix         = 'Sauvegarde enregistrée :';
  static const String backupRestoreConfirmTitle   = 'Restaurer cette sauvegarde ?';
  static const String backupRestoreConfirmMessage =
      'Les données actuelles seront remplacées. Une copie de sécurité est conservée. L\'application va redémarrer.';
  static const String backupInvalidFile           = 'Ce fichier n\'est pas une sauvegarde Mepov valide';
  static const String backupNewerVersion          = 'Sauvegarde créée par une version plus récente de Mepov';
  static const String backupRestoreFailed         =
      'La restauration a échoué : les données précédentes ont été conservées.';
  static const String backupSaveDialogTitle       = 'Enregistrer la sauvegarde';
  static const String backupPickDialogTitle       = 'Choisir une sauvegarde';
  static const String backupSizeKb                = 'Ko';
  static const String backupSizeMb                = 'Mo';
  static const String firstSetupRestoreLink       = 'Restaurer une sauvegarde existante';

  // ───────────────────────────────────────────
  //  MESSAGES DE SUCCÈS
  // ───────────────────────────────────────────

  static const String successCreate = 'Création réussie';
  static const String successUpdate = 'Modification réussie';
  static const String successDelete = 'Suppression réussie';
  static const String successSave = 'Enregistrement réussi';
  static const String successLogin = 'Connexion réussie';
  static const String successLogout = 'Déconnexion réussie';
}
