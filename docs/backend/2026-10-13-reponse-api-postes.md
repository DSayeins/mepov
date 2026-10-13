# Réponse à « API Mepov — changements pour l'application de caisse »

**Date :** 2026-10-13
**Destinataire :** équipe backend (API Mepov)
**Émetteur :** équipe app (application de caisse)
**En réponse à :** `docs/2026-10-09-spec-api-postes.md`

Merci pour le document et pour la mise en place du mode de paiement. Voici l'état côté application, nos
réponses à vos questions, et notre position sur la section 6.

## En bref

| Sujet | État côté app | Demande au backend |
|---|---|---|
| Transferts | `from_shop` et `shop` ne sont plus envoyés ; 422 géré | **Route `GET /api/shops`** pour passer à `to_shop_id` |
| 401 | Token supprimé, reconnexion demandée | Aucune |
| 429 à la connexion | Sans objet (connexion par token) | Aucune |
| Erreurs de synchronisation | `reference` (500) et champs (422) journalisés, 403 affiché | Aucune |
| Source des mouvements | Nouveau champ `movements[].source` | Voir `docs/backend/2026-10-13-sync-source-mouvements.md` |
| Section 6 | Un poste par boutique | **Cadrer les suppressions logiques** ; le reste peut attendre |

## 1. Vos demandes : ce qui est fait

- **Transferts.** L'application n'envoie plus `from_shop`, ni le paramètre `shop` sur
  `GET /transfers/pending` et `PATCH /transfers/{id}/acknowledge`. La destination part encore par son nom
  (`to_shop`), en attendant la route de la section 2 ci-dessous.
- **422 sur la destination.** À l'envoi direct, votre message est affiché tel quel. Pour un transfert mis
  en file hors ligne puis refusé à l'envoi, l'application le retire de la file, journalise votre message
  et le signale à l'utilisateur. Le stock n'est décompté qu'après un envoi accepté.
- **401.** Sur n'importe quelle route, sauf la connexion, l'application supprime le token et affiche
  « Connexion au serveur expirée » avec un accès direct à l'écran de reconnexion.
- **429.** Sans objet aujourd'hui : l'application ne se connecte pas par e-mail et mot de passe.
  L'utilisateur colle un token généré depuis l'interface web, et `POST /api/auth/login` n'est jamais
  appelé. Si une connexion par identifiants est ajoutée, le 429 sera géré à ce moment-là.
- **Erreurs de synchronisation.** La `reference` des 500 et les noms de champs des 422 sont écrits dans
  le journal réseau du poste. Le 403 « Aucune boutique associée à ce compte » est affiché à
  l'utilisateur. Nous vous transmettrons les références en cas d'échecs répétés.

À noter aussi : l'application vérifie désormais les certificats TLS. Un serveur en `https` doit donc
présenter un certificat valide, ce qui est votre cas d'après nous.

## 2. Réponses à vos questions

**Combien de postes travaillent en même temps sur une même boutique ?**
Un seul. Le stock écrasé par le dernier poste qui synchronise n'est donc pas un problème aujourd'hui.

**Le poste garde-t-il l'historique complet en local ?**
Oui, et nous souhaitons le garder : le poste doit rester autonome hors ligne (caisse, exports,
statistiques). Seul le journal d'activité local est purgé après 12 mois, et il n'est pas synchronisé.

**Comment la boutique de destination d'un transfert est-elle choisie ?**
Aujourd'hui, dans une liste de « destinataires » saisis à la main dans l'application, dont le nom doit
correspondre exactement à celui de la boutique côté serveur. C'est fragile (faute de frappe, boutique
renommée). Nous voulons choisir dans la liste des boutiques du serveur.

**Demande :** une route `GET /api/shops` qui renvoie, pour chaque boutique, au minimum `id` et `name`.
Questions :

1. La liste doit-elle exclure la boutique du compte ? (Sinon, l'application la filtrera.)
2. Faut-il la mettre en cache sur le poste, pour choisir une destination hors ligne ? Si oui, un
   transfert mis en file vers une boutique supprimée entre-temps sera refusé en 422, ce que l'application
   gère déjà.

## 3. Section 6 : notre position

### Suppressions logiques : d'accord pour cadrer

Avec un seul poste par boutique, c'est la limite qui nous gêne réellement : une ligne supprimée sur le
poste reste sur le serveur. Ce qui est supprimé aujourd'hui dans les tables synchronisées :

| Table | Suppression possible sur le poste |
|---|---|
| `products` | oui, seulement si le produit n'a aucun mouvement |
| `expenses` | oui, sauf les remboursements (liés à une vente) |
| `clients` | oui |
| `sales`, `sale_items`, `payments`, `movements` | non |

Proposition : un champ `deleted_at` (ISO 8601, `null` par défaut) sur ces trois tables, envoyé dans le
payload comme les autres champs ; la ligne reste sur le poste, masquée de l'interface. Questions :

1. Le serveur doit-il exclure ces lignes de l'interface web et des rapports, ou les supprimer réellement ?
2. Une ligne supprimée peut-elle être restaurée ? (Côté app : non, pas prévu.)
3. Pour les lignes déjà supprimées sur les postes avant ce changement, et donc encore présentes sur le
   serveur : faut-il un nettoyage côté serveur ?

### Stock calculé côté serveur : pas nécessaire pour l'instant

Avec un poste par boutique, il n'y a pas d'écrasement. Nous gardons le stock calculé sur le poste. Les
règles de stock de l'application sont décrites dans `docs/backend/2026-10-13-sync-source-mouvements.md`,
si le sujet revient (plusieurs caisses par boutique).

### Synchronisation incrémentale : pas maintenant

Le volume n'est pas un problème à ce jour. À reprendre si la durée des synchronisations augmente.

## Récapitulatif des demandes au backend

- [ ] `GET /api/shops` (`id`, `name`) et réponses aux deux questions de la section 2.
- [ ] Réponses aux trois questions sur les suppressions logiques, puis format définitif de `deleted_at`.
- [ ] `movements[].source` : voir `docs/backend/2026-10-13-sync-source-mouvements.md`.
