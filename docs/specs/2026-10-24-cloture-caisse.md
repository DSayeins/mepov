# Clôture de caisse — conception

Date : 2026-10-24, révisée le 2026-11-02 (la clôture est ouverte à tous les utilisateurs). Point 4 de
`docs/todo/cashier.md`. Décisions prises avec l'utilisateur ; les choix faits par Claude sont marqués
**(choix Claude)**.

## Pourquoi

Les espèces sont comptées en fin de journée (par le gérant, ou par le caissier quand le gérant est
absent, en voyage par exemple). Aujourd'hui, l'application calcule les espèces attendues mais ne
garde aucune trace du comptage ni des écarts. La clôture enregistre ce comptage,
l'écart avec l'attendu et sa justification, et produit un ticket Z.

## Notions

- **Caisse** : période entre deux clôtures. La caisse en cours contient tout ce qui s'est passé
  depuis la dernière clôture. Dès qu'une clôture est validée, une nouvelle caisse commence : une
  vente faite après la clôture appartient à la caisse suivante, même le même jour.
- **Clôture** : comptage des espèces qui ferme la caisse en cours. Elle est numérotée (Z n°1, n°2…,
  par boutique), horodatée, et ne se modifie plus une fois validée.
- **Mise en service** : instant où la fonctionnalité est installée (migration). Les opérations
  antérieures ne font partie d'aucune caisse et restent affichées par jour, comme aujourd'hui.

## Objectifs

1. Clôture **obligatoire** : au changement de jour, l'application est bloquée tant que la caisse en
   cours contient des opérations d'un jour précédent.
2. Saisie des espèces comptées, calcul de l'écart, justification facultative, par n'importe quel
   utilisateur connecté ; le ticket Z et l'historique disent qui a clôturé.
3. Historique de caisse par caisse (une ligne = un ticket Z).
4. Ticket Z imprimable et réimprimable à l'identique.

## Hors périmètre

- Fond de caisse (rejeté par l'utilisateur) : l'attendu reste calculé comme aujourd'hui
  (`CashierEntry.cashBalance`, sur la période de la caisse).
- Envoi des clôtures au serveur : elles restent sur le poste (`sync_service` envoie une liste de
  tables explicite ; la nouvelle table n'y est pas ajoutée).
- Modification ou annulation d'une clôture validée.
- Seuil de tolérance : aucun (décision utilisateur).
- Écran de réglages.

## Comportement

### Qui

Tout utilisateur connecté clôture (administrateur, gérant, caissier) : le gérant peut être absent, la
boutique ne doit pas rester bloquée (décision utilisateur). L'écran Caisse (historique, détail des
caisses, réimpression des tickets Z) reste réservé aux administrateurs.

### Blocage

- **Caisse en attente** : la caisse en cours contient au moins une opération (vente, paiement,
  dépense ou remboursement non supprimé) dont le jour est antérieur à aujourd'hui.
- Contrôle au démarrage (après connexion et choix de la boutique) et au changement de date pendant
  que l'application est ouverte.
- Un jour sans opération ne bloque pas. Les opérations antérieures à la mise en service ne bloquent
  pas.
- Pendant le blocage, seul l'écran « Clôture de caisse » (sur la caisse en attente) reste accessible,
  pour tous les rôles, avec la déconnexion.
- Une seule caisse peut être en attente (elle couvre tout depuis la dernière clôture, même sur
  plusieurs jours). **(choix Claude)** Il n'y a donc pas de clôtures en série à faire : une clôture
  après plusieurs jours d'oubli couvre toute la période.

### Écran « Clôture de caisse » **(choix Claude)**

La clôture étant ouverte à tous alors que l'écran Caisse est réservé aux administrateurs, elle a son
propre écran (remplace l'option A, bloc en bas de `CashierDetailPanel`). Route du shell accessible à
tous les rôles, entrée dans le menu latéral. Il affiche la caisse en cours puis le bloc de clôture :

- caisse en cours : « Depuis le <date heure> », encaissements par mode, dépenses, remboursements
  (avec leur part en espèces), nombre de ventes et de dépenses ;
- espèces attendues (lecture seule) ;
- espèces comptées (saisie, entier ≥ 0) ;
- écart = compté − attendu, mis à jour en direct, en rouge s'il est non nul ;
- si l'écart est non nul : motif (liste facultative) et commentaire (facultatif). Motifs : erreur de
  rendu de monnaie, vente non saisie, dépense non saisie, perte ou vol, autre ;
- bouton « Valider la clôture », avec confirmation (`showConfirmDialog`) car l'action est
  définitive. **(choix Claude)**
- après validation : confirmation, bouton « Imprimer le ticket Z », puis l'écran affiche la nouvelle
  caisse (vide).
- caisse en cours sans aucune opération : message « Aucune opération depuis la dernière clôture »,
  validation impossible (un ticket Z à zéro n'apporte rien). **(choix Claude)**

Avant de valider, l'utilisateur peut corriger (saisir une dépense oubliée, recompter) : l'attendu est
recalculé au rechargement. En cas de blocage du matin, il clôture directement ; une correction
oubliée se traduit par un écart justifié.

### Après la clôture

L'utilisateur indique qu'aucune vente n'est faite après la clôture. Aucune règle particulière : tout
ce qui est saisi après une clôture appartient à la caisse suivante ; si cela arrivait quand même,
cette caisse serait à clôturer le lendemain matin (blocage). Rien n'est bloqué le soir même.

### Ce que la validation enregistre

Un instantané, figé : numéro Z, boutique, début et fin de période (fin = instant de validation),
encaissements par mode de paiement, dépenses, remboursements, part espèces des dépenses et des
remboursements, nombre de ventes et de dépenses, espèces attendues, comptées, écart, motif,
commentaire, utilisateur (id et nom), date de validation.

Les opérations saisies ou supprimées ensuite ne modifient pas la clôture ni son ticket.

### Historique (option A retenue, choix Claude sur proposition)

L'écran Caisse liste :

1. la caisse en cours (« Caisse en cours depuis <date heure> », badge « Ouverte ») ;
2. les caisses clôturées, de la plus récente à la plus ancienne : « Z n°13 », période, badge
   « Juste » (vert) ou « Écart −1 500 » (rouge), net ;
3. sous un intertitre « Avant la mise en service » : les jours antérieurs, comme aujourd'hui.

Le panneau de détail d'une caisse clôturée affiche ses opérations, l'instantané de clôture et le
bouton « Imprimer le ticket Z ».

Filtre de dates : une caisse est retenue si sa fin (ou maintenant, pour la caisse en cours) tombe
dans la période. **(choix Claude)** Le récapitulatif (`CashierSummaryBar`) et l'export Excel portent
sur les lignes affichées.

### Ticket Z

- Format ticket 80 mm, généré avec `pdf`, imprimé avec `printing` (fenêtre d'impression Windows :
  imprimante de tickets, imprimante classique ou « Microsoft Print to PDF »), comme le ticket de vente
  (`SaleTicketService` : `PdfPageFormat.roll80`, police Sora chargée depuis `assets/fonts/`).
- Contenu (maquette validée) : « TICKET Z », numéro, boutique, période ; encaissements par mode et
  total ; dépenses et remboursements avec la part espèces ; net ; espèces attendues, comptées,
  écart, motif, commentaire ; nombre de ventes et de dépenses ; clôturé par, date et heure.
- Construit uniquement à partir de l'instantané : réimpression identique.

## Données

### Migration v19 (v20 si la synchronisation incrémentale passe avant)

- Table `cashier_closures` :
  `id TEXT PK`, `number INTEGER`, `shop_id TEXT`, `shop_name TEXT`, `period_start TEXT`,
  `period_end TEXT`, `payments_by_method TEXT` (JSON `{mode: montant}`), `expense INTEGER`,
  `refund INTEGER`, `cash_expense INTEGER`, `cash_refund INTEGER`, `sales_count INTEGER`,
  `expenses_count INTEGER`, `expected INTEGER`, `counted INTEGER`, `gap INTEGER`, `reason TEXT NULL`,
  `comment TEXT NULL`, `user_id TEXT`, `user_name TEXT`, `created_at TEXT`.
  Unicité `(shop_id, number)`.
- Instant de mise en service : enregistré à la migration. Emplacement libre (table clé/valeur ou
  ligne dédiée). **(choix laissé au développeur)**
- Dates en ISO 8601 local, comme le reste de la base (comparaisons texte de `_Period`).

### Calcul

Les évolutions des ventes (paiement en plusieurs modes, acompte d'un crédit, remise globale,
remboursement par mode) passent par `payments` et `expenses` : le calcul de la caisse les couvre sans
changement.

Le calcul d'une caisse réutilise la logique de `CashierLocalDatasource` (déjà paramétrée par
`from` inclus / `to` exclu) sur la période de la caisse au lieu d'un jour : on obtient un
`CashierEntry` agrégé, dont `cashBalance` donne l'attendu. Début de la caisse en cours = fin de la
dernière clôture, ou mise en service s'il n'y en a pas.

## Architecture (couches existantes)

Dans `features/cashier/`, selon l'architecture du projet :

- `cores/models/cashier_closure.dart` (modèle), motif en enum avec `label` (`AppTexts`).
- Datasource : lecture des clôtures, création (transaction : calcul du numéro suivant + insertion),
  caisse en cours, détection de caisse en attente.
- Repository : `Either<Failure, T>`, erreurs → `DatabaseFailure`.
- Use cases : `GetCashRegisters` (historique), `CloseCashRegister`, `GetPendingClosure`,
  `PrintTicketZ`.
- BLoC : extension de `CashierBloc` ou bloc dédié à la clôture **(choix laissé au développeur)** ;
  journalisation `ActivityAction.cashierClosed` (nouvelle action, libellé dans `AppTexts`).
- Écran « Clôture de caisse » : nouvelle entrée de `appDestinations` (`cores/router/app_destinations.dart`,
  `adminOnly: false`), route du shell.
- Blocage : vérifié via le routeur (`redirect`, comme `adminOnlyRedirect`) vers l'écran de clôture,
  plus un rafraîchissement au changement de date. Mécanisme précis **(choix laissé au
  développeur)**, mais il doit couvrir les deux cas (démarrage, minuit application ouverte).
- Textes dans `AppTexts`, couleurs dans `AppColors`.

## Tests attendus

- Datasource (SQLite réel) : agrégats sur une période, numérotation, caisse en cours après une
  clôture (une vente après clôture va dans la caisse suivante), détection de caisse en attente
  (jour sans opération, opérations avant mise en service, opérations d'hier).
- Repository : `DatabaseFailure`.
- BLoC : chargement, validation, échec.
- Écran : bloc de clôture (écart en direct, motif visible seulement si écart non nul), validation
  par un caissier, blocage (redirection vers l'écran de clôture quel que soit le rôle).
- Ticket Z : contenu généré à partir de l'instantané.

## Ce qui est laissé au développeur

Découpage précis en fichiers, emplacement de l'instant de mise en service, BLoC étendu ou dédié,
mécanisme exact de détection du changement de date, mise en page fine du ticket et du bloc.
