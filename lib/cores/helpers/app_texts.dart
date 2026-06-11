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
  static const String appSubtitle = 'Point de vente intelligent';
  static const String copyright = '© 2026 Mepov. Tous droits réservés.';

  static const String loading = 'Chargement...';
  static const String process = 'Traitement...';
  static const String success = 'Succès';
  static const String error = 'Erreur';
  static const String noData = 'Aucune donnée';
  static const String currency = 'XOF';
  static const String confirm = 'Confirmer';
  static const String cancel = 'Annuler';
  static const String delete = 'Supprimer';
  static const String edit = 'Modifier';
  static const String save = 'Enregistrer';
  static const String add = 'Ajouter';
  static const String search = 'Rechercher';
  static const String filter = 'Filtrer';
  static const String export = 'Exporter';
  static const String apply = 'Appliquer';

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
  static const String userSetupPinLabel = 'Code PIN (4 chiffres)';
  static const String userSetupPinConfirmLabel = 'Confirmer le code PIN';
  static const String userSetupPinMismatch = 'Les codes PIN ne correspondent pas';
  static const String userSetupPinLength = 'Le code PIN doit contenir 4 chiffres';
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
  static const String navCashierHistory = 'Historique de caisse';
  static const String navClients = 'Clients';
  static const String navUsers = 'Utilisateurs';
  static const String navLogout = 'Déconnexion';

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
  static const String cashierSubtitle = 'Consultez et exportez les données de caisse';
  static const String cashierNumber = 'Numéro';
  static const String cashierPayment = 'Paiement';
  static const String cashierExpense = 'Dépense';
  static const String cashierRefund = 'Remboursement';
  static const String cashierTotal = 'Total';
  static const String cashierDate = 'Date';

  static const String cashierFilterTitle = 'Filtrer les données';
  static const String cashierFilterStart = 'Début';
  static const String cashierFilterEnd = 'Fin';
  static const String cashierFilterButton = 'Filtrer';
  static const String cashierFilterApply = 'Appliquer';

  static const String cashierExportList = 'Liste des caisses';
  static const String cashierExportSummary = 'Récapitulatif';
  static const String cashierExportButton = 'Exporter les données';

  static const String cashierEmptyTitle = 'Aucune caisse trouvée';
  static const String cashierEmptySubtitle = 'Les données de caisse apparaîtront ici';
  static const String cashierLoading = 'Chargement des caisses...';

  static const String cashierExportSuccess = 'Export réussi';
  static const String cashierExportError = 'Erreur lors de l\'export';

  // ───────────────────────────────────────────
  //  PRODUITS
  // ───────────────────────────────────────────

  static const String productTitle = 'Gestion des articles';
  static const String productName = 'Nom';
  static const String productDescription = 'Description';
  static const String productPrice = 'Prix';
  static const String productQuantity = 'Quantité';
  static const String productBarcode = 'Code-barres';
  static const String productAlert = 'Seuil d\'alerte';
  static const String productDate    = 'Date d\'ajout';

  static const String productEmptyTitle = 'Aucun article';
  static const String productAddSubtitle = 'Renseignez les informations du nouvel article';
  static const String productEditSubtitle = 'Modifiez les informations de l\'article';
  static const String productEmptySubtitle = 'Ajoutez votre premier article';
  static const String productDeleteConfirm = 'Voulez-vous supprimer cet article ?';

  static const String productAlreadyExists = 'Ce produit existe déjà';
  static const String productRegistered = 'Produit enregistré avec succès';
  static const String productUpdated = 'Produit modifié avec succès';
  static const String productDeleted = 'Produit supprimé avec succès';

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
  static const String saleCompleted = 'Complétée';
  static const String saleDeferred = 'En cours';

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
  static const String dashboardStats       = 'Statistiques';
  static const String dashboardSales       = 'Ventes';
  static const String dashboardClients     = 'Clients';
  static const String dashboardCA          = 'Chiffre d\'affaires';
  static const String dashboardEncaisse    = 'Encaissé';
  static const String dashboardCredits     = 'Crédits en attente';
  static const String dashboardLowStock    = 'Stock faible';
  static const String dashboardRecent      = 'Dernières ventes';
  static const String dashboardQty         = 'Qté vendue';
  static const String dashboardRetry       = 'Réessayer';

  // ───────────────────────────────────────────
  //  UTILISATEURS
  // ───────────────────────────────────────────

  static const String userTitle = 'Utilisateurs';
  static const String userAdd = 'Ajouter un utilisateur';
  static const String userEdit = 'Modifier l\'utilisateur';
  static const String userDelete = 'Supprimer l\'utilisateur';
  static const String userCreateError = 'Cet utilisateur existe deja.';
  static const String usernameTaken = 'Le nom d\'utilisateur a deja été attribuer.';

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
  //  BOUTIQUE
  // ───────────────────────────────────────────

  static const String navShopSwitch   = 'Changer de boutique';
  static const String shopSelectTitle = 'Choisissez votre boutique';
  static const String shopSelectSubtitle = 'Sélectionnez la boutique sur laquelle vous souhaitez travailler';
  static const String shopEmpty = 'Aucune boutique disponible';
  static const String shopEmptySubtitle = 'Contactez votre administrateur';

  // ───────────────────────────────────────────
  //  DATES
  // ───────────────────────────────────────────

  static const String dateToday = 'Aujourd\'hui';
  static const String dateYesterday = 'Hier';
  static const String dateThisWeek = 'Cette semaine';
  static const String dateThisMonth = 'Ce mois-ci';
  static const String dateThisYear = 'Cette année';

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
  static const String serverActivate = 'Activer';
  static const String serverDelete = 'Supprimer';
  static const String serverNameLabel = 'Nom';
  static const String serverNameHint = 'Ex : Serveur local';
  static const String serverAddressLabel = 'Adresse IP';
  static const String serverAddressHint = 'Ex : 192.168.1.10';
  static const String serverPortLabel = 'Port';
  static const String serverPortHint = 'Ex : 8000';
  static const String serverEmailLabel = 'Email administrateur';
  static const String serverEmailHint = 'Ex : admin@example.com';
  static const String serverPasswordLabel = 'Mot de passe';
  static const String serverPasswordHint = '••••••••';
  static const String serverAdded = 'Serveur ajouté avec succès';
  static const String serverActivated = 'Serveur activé';
  static const String serverDeleted = 'Serveur supprimé';
  static const String serverNoActive = 'Aucun serveur actif. Veuillez en activer un.';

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
