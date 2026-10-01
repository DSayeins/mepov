enum ActivityAction {
  login,
  logout,
  saleCreated,
  paymentCreated,
  productCreated,
  productUpdated,
  productDeleted,
  userCreated,
  userUpdated,
  userDeleted,
  backupCreated;

  String get label => switch (this) {
    ActivityAction.login          => 'Connexion',
    ActivityAction.logout         => 'Déconnexion',
    ActivityAction.saleCreated    => 'Vente créée',
    ActivityAction.paymentCreated => 'Paiement effectué',
    ActivityAction.productCreated => 'Produit ajouté',
    ActivityAction.productUpdated => 'Produit modifié',
    ActivityAction.productDeleted => 'Produit supprimé',
    ActivityAction.userCreated    => 'Utilisateur créé',
    ActivityAction.userUpdated    => 'Utilisateur modifié',
    ActivityAction.userDeleted    => 'Utilisateur supprimé',
    ActivityAction.backupCreated  => 'Sauvegarde créée',
  };

  String toDb() => name;

  static ActivityAction fromDb(String value) =>
      ActivityAction.values.firstWhere((e) => e.name == value);
}
