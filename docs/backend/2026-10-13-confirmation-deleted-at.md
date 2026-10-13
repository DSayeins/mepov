# Confirmation — format des suppressions logiques (`deleted_at`)

**Date :** 2026-10-13
**Destinataire :** équipe backend (API Mepov)
**Émetteur :** équipe app (application de caisse)
**En réponse à :** `docs/2026-10-09-spec-api-postes.md`, section 7.2

## Format confirmé

Nous confirmons votre proposition, sans changement :

| Champ | Tables | Type | Valeur |
|---|---|---|---|
| `deleted_at` | `products`, `expenses`, `clients` | string ISO 8601, même format que `created_at` | `null` = ligne active |

Vous pouvez le développer. Merci aussi pour la correction du stock négatif (section 4.5) : sans elle, un
poste ayant envoyé un transfert au-delà de son stock restant aurait été bloqué à chaque synchronisation.

## Ce que fera l'application

- Supprimer un produit, une dépense ou un client renseigne `deleted_at` au lieu d'effacer la ligne. La
  ligne reste sur le poste, masquée des écrans de gestion et des totaux.
- Le payload de `POST /sync` contient toutes les lignes, y compris celles qui ont un `deleted_at`.
- Les lignes supprimées restent visibles dans l'historique : une vente ou un crédit d'un client supprimé
  affiche toujours son nom.
- Les lignes déjà effacées sur les postes avant cette version ne peuvent pas être renvoyées : nous
  comptons sur votre commande de nettoyage côté serveur (votre réponse 3).

Comme le serveur ignore les champs inconnus, l'application peut être déployée avant votre changement.
