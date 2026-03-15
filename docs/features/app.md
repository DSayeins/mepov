# Feature: App (Shell Principal)

## 📋 Vue d'ensemble

La feature **`app`** est le **shell principal** de l'application Mepov. Elle gère :
- La navigation principale entre les différentes sections
- La sidebar de navigation avec regroupement par sections
- La gestion des rôles utilisateur (admin vs caissier)
- L'initialisation de la session de caisse au démarrage

---

## 🏗️ Architecture

```
features/app/
├── controller/
│   └── app_controller.dart          # Logique métier : initialisation caisse
└── view/
    ├── app_screen.dart              # UI principale + Sidebar
    └── bloc/
        ├── app_bloc.dart            # State machine
        ├── app_event.dart           # Événements
        └── app_state.dart           # États
```

---

## 🔄 BLoC Pattern

### Events (`app_event.dart`)

| Event | Description | Payload |
|-------|-------------|---------|
| `AppInit` | Initialisation de l'app | Aucun |

### States (`app_state.dart`)

| State | Description | Payload |
|-------|-------------|---------|
| `AppInitial` | État initial | Aucun |
| `AppLoad` | Chargement en cours | Aucun |
| `AppSuccess` | Initialisation réussie | Aucun |
| `AppFail` | Échec initialisation | `message: String` |
| `AppProvideCashier` | Caisse fournie | `cashier: Cashier` |

### Diagramme de flux

```
┌─────────────┐
│  AppInit    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  AppLoad    │
└──────┬──────┘
       │
       ├───► setCashier() ───► AppSuccess
       │
       └─────────────────────► AppFail(message)
```

---

## 🎯 Controller (`app_controller.dart`)

### Méthode : `setCashier()`

**Rôle :** Initialiser une nouvelle session de caisse si nécessaire.

**Logique :**
1. Récupère la dernière session de caisse (`CashierRequest.getLast()`)
2. Compare la date de la dernière caisse avec la date actuelle
3. Si on est un nouveau jour :
   - Incrémente le numéro de caisse (ex: `C-001` → `C-002`)
   - Crée une nouvelle session avec des valeurs à zéro

**Exemple de numéro de caisse :**
```dart
"C-001" → "C-002" → "C-003"
```

**Code :**
```dart
Future<void> setCashier() async {
  Cashier cashier = await CashierRequest.getLast();

  final cashierDate = Convert.dateTimeToDate(cashier.date);
  final nowDate = Convert.dateTimeToDate(DateTime.now());

  if (nowDate.isAfter(cashierDate)) {
    var numberTab = cashier.number.split('-');
    var number = Convert.toint(numberTab[1]);
    var newNumber = "${numberTab[0]}-${number + 1}";

    await CashierRequest.store(
      Cashier(id: 0, number: newNumber, date: nowDate, payment: 0, expense: 0, refund: 0, total: 0),
    );
  }
}
```

---

## 🖥️ UI (`app_screen.dart`)

### Structure principale

```dart
Row(
  children: [
    _Sidebar(),           // Navigation latérale (220px)
    Expanded(             // Contenu principal
      child: IndexedStack(
        children: [pages...]
      )
    ),
  ],
)
```

### Navigation Rail

**8 destinations regroupées par section :**

| # | Section | Destination | Icon | Accès |
|---|---------|-------------|------|-------|
| 0 | **Principal** | Tableau de bord | `Icons.dashboard_outlined` | Tous |
| 1 | **Principal** | Articles | `FontAwesomeIcons.boxesPacking` | Tous |
| 2 | **Principal** | Vente | `FontAwesomeIcons.shop` | Tous |
| 3 | **Principal** | Crédit | `FontAwesomeIcons.creditCard` | Tous |
| 4 | **Finances** | Dépense | `Icons.money_outlined` | Tous |
| 5 | **Finances** | Historique de caisse | `FontAwesomeIcons.clockRotateLeft` | Tous |
| 6 | **Admin** | Utilisateurs | `FontAwesomeIcons.person` | Admin uniquement |
| 7 | **Session** | Déconnexion | `Icons.logout` | Tous |

### Pages associées

```dart
_pages = [
  DashboardScreen(),                    // 0
  ProductScreen(),                      // 1
  SaleScreen(),                         // 2
  CreditScreen(),                       // 3
  ExpenseScreen(),                      // 4
  isAdmin ? CashierScreen() : NotAuthorized(),  // 5
  isAdmin ? UserScreen() : NotAuthorized(),     // 6
  SizedBox.shrink(),                    // 7 (déconnexion via dialog)
];
```

### Contrôle d'accès

**Admin :**
```dart
bool get _isAdmin => _user?.role == 'admin';
```

**Pages protégées :**
- `CashierScreen` → Admin seulement
- `UserScreen` → Admin seulement

Les utilisateurs non-admin voient un écran `NotAuthorized`.

---

## 🧩 Sidebar

### Design

```
┌─────────────────────┐
│  [M] Mepov          │ ← Logo
│  Point de vente     │
├─────────────────────┤
│ PRINCIPAL           │ ← Section label
│ ► Tableau de bord   │
│   Articles          │
│   Vente             │
│   Crédit            │
├─────────────────────┤
│ FINANCES            │
│   Dépense           │
│   Historique caisse │
├─────────────────────┤
│ ADMIN               │
│   Utilisateurs      │
├─────────────────────┤
│ SESSION             │
│   Déconnexion       │
├─────────────────────┤
│ [U] John Doe        │ ← User profile
│     Administrateur  │
└─────────────────────┘
```

### Composants internes

| Widget | Rôle |
|--------|------|
| `_buildLogo()` | Affiche le logo + nom de l'app |
| `_buildUser()` | Affiche le profil utilisateur (initiales, nom, rôle) |
| `_SectionLabel` | Label de section (PRINCIPAL, FINANCES, ADMIN) |
| `_NavItem` | Bouton de navigation avec état sélectionné |

### Style des items

**Sélectionné :**
- Couleur : `#4F8EF7` (bleu accent)
- Background : `#1A4F8EF7` (transparent)
- Border : `#384F8EF7`

**Non sélectionné :**
- Couleur : `#7C8699` (gris)
- Background : transparent

**Déconnexion :**
- Couleur : `#F75F5F` (rouge)
- Background : `#1FF75F5F`

---

## 🔐 Déconnexion

La déconnexion est gérée via un **dialog de confirmation** :

```dart
showDialog(
  context: context,
  builder: (ctx) => QuestionDialog(
    question: 'Voulez-vous vous déconnecter ?',
    action: () {
      context.read<AuthBloc>().add(AuthLogout(_user?.id));
      Navigator.pop(ctx);
    },
  ),
);
```

---

## 🎨 Thème

L'interface utilise le **Design System Mepov** (Dark Precision) :

| Élément | Couleur |
|---------|---------|
| Background sidebar | `#12161F` |
| Background contenu | `#0F1117` |
| Bordures | `#0FFFFFFF` (subtil) |
| Texte principal | `#EDF0F7` |
| Texte secondaire | `#8892A4` |
| Accent (sélection) | `#4F8EF7` |
| Danger (déconnexion) | `#F75F5F` |

---

## 📦 Dépendances

```dart
// BLoC
import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Modèles
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/user.dart';

// Composants
import 'package:mepov/cores/components/not_authorized.dart';
import 'package:mepov/cores/components/question_dialog.dart';

// Icons
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Features
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
```

---

## 🔄 Cycle de vie

```
1. main() → runApp()
       │
       ▼
2. LaunchScreen → AuthScreen
       │
       ▼
3. AuthScreen (login réussi)
       │
       ▼
4. AppScreen(user: User)
       │
       ├─► initState()
       │   └─► AppBloc.add(AppInit())
       │
       ├─► AppBloc._onInit()
       │   ├─► emit(AppLoad())
       │   ├─► AppController.setCashier()
       │   └─► emit(AppSuccess())
       │
       └─► BlocListener
           └─► DashboardBloc.add(DashboardInit())
```

---

## 🛠️ Points d'attention

### 1. Gestion de la caisse quotidienne
La caisse est automatiquement réinitialisée chaque jour. Le numéro est incrémenté pour garder un historique.

### 2. Rôle-based access control (RBAC)
Les écrans sensibles (Caisse, Utilisateurs) sont protégés par une vérification du rôle `admin`.

### 3. Navigation avec IndexedStack
Toutes les pages sont maintenues en mémoire, ce qui permet de conserver l'état lors de la navigation.

### 4. Refresh du Dashboard
Le dashboard est rafraîchi à chaque :
- Initialisation réussie de l'app
- Navigation vers l'accueil (index 0)

---

## 📝 Exemple d'utilisation

### Initialiser l'app
```dart
// Dans initState() de AppScreen
context.read<AppBloc>().add(AppInit());
```

### Écouter les changements d'état
```dart
BlocListener<AppBloc, AppState>(
  listener: (context, state) {
    if (state is AppSuccess) {
      // Initialisation réussie
      context.read<DashboardBloc>().add(DashboardInit());
    }
    if (state is AppFail) {
      // Afficher erreur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
  child: SizedBox.shrink(),
)
```

---

## 🔗 Liens avec autres features

| Feature | Interaction |
|---------|-------------|
| `auth` | Déconnexion via `AuthLogout` event |
| `dashboard` | Refresh automatique via `DashboardInit` |
| `cashier` | Initialisation session via `setCashier()` |
| `user` | Affichage rôle pour contrôle d'accès |

---

*Document créé le 7 mars 2026*
