# Feature: Auth (Authentification)

## 📋 Vue d'ensemble

La feature **`auth`** gère l'**authentification des utilisateurs** dans Mepov. Elle permet :
- La connexion avec nom d'utilisateur et mot de passe
- La gestion des sessions utilisateur
- La déconnexion
- La création de nouveaux utilisateurs (admin uniquement)

---

## 🏗️ Architecture

```
features/auth/
├── controller/
│   └── auth_controller.dart         # Logique métier : login, logout, session
└── view/
    ├── auth_screen.dart             # UI : formulaire de connexion
    └── bloc/
        ├── auth_bloc.dart           # State machine
        ├── auth_event.dart          # Événements
        └── auth_state.dart          # États
```

---

## 🔄 BLoC Pattern

### Events (`auth_event.dart`)

| Event | Description | Payload |
|-------|-------------|---------|
| `AuthInit` | Initialisation — vérifie session | Aucun |
| `AuthLogin` | Tentative de connexion | `credentials: Map<String, dynamic>` |
| `AuthLogout` | Déconnexion | `id: int?` |

### States (`auth_state.dart`)

| State | Description | Payload |
|-------|-------------|---------|
| `AuthInitial` | État initial | Aucun |
| `AuthLoading` | Chargement en cours | Aucun |
| `AuthProcess` | Traitement (login/logout) | Aucun |
| `AuthAuthenticated` | Utilisateur connecté | `user: User` |
| `AuthUnauthicated` | Aucune session (formulaire) | Aucun |
| `AuthFailure` | Échec avec erreur | `error: String` |

### Diagramme de flux

```
┌─────────────────────────────────────────────────────────┐
│                    AuthScreen                           │
└─────────────────────────────────────────────────────────┘
       │
       ├─► AuthInit ──► getSession()
       │                  │
       │                  ├─► Session trouvée ──► AuthAuthenticated ──► AppScreen
       │                  │
       │                  └─► Aucune session ──► AuthUnauthicated ──► Formulaire
       │
       ├─► AuthLogin(credentials)
       │       │
       │       ├─► AuthProcess
       │       │
       │       ├─► Login réussi ──► AuthAuthenticated ──► AppScreen
       │       │
       │       └─► Échec ──► AuthFailure ──► Snackbar
       │
       └─► AuthLogout(id)
               │
               ├─► AuthLoading
               │
               ├─► Logout réussi ──► AuthUnauthicated
               │
               └─► Échec ──► AuthFailure
```

---

## 🎯 Controller (`auth_controller.dart`)

### Méthodes publiques

#### 1. `getSession()`

**Rôle :** Récupère la session active si elle existe.

**Retour :** `User?` (null si aucune session valide)

**Logique :**
```dart
Future<User?> getSession() async {
  return await _userRequest.getSession();
}
```

---

#### 2. `login(credentials)`

**Rôle :** Authentifie l'utilisateur et crée une session.

**Paramètres :**
- `credentials: Map<String, dynamic>` avec `username` et `password`

**Retour :** `User` (l'utilisateur connecté)

**Logique :**
```dart
Future<User> login(Map<String, dynamic> credentials) async {
  final username = credentials['username'] as String;
  final password = credentials['password'] as String;

  // 1. Vérification credentials
  final result = await _userRequest.login(username, password);
  if (result == null) {
    throw CustomException(message: "Vos informations sont incorrectes.");
  }

  // 2. Création session (1 heure)
  final date = DateTime.now().add(const Duration(hours: 1));
  Session? session = await SessionRequest.getByUser(result.id);

  if (session == null) {
    session = Session(id: 0, userId: result.id, time: date);
    await SessionRequest.store(session);
  } else {
    await SessionRequest.update(session.copyWith(time: date));
  }

  return result;
}
```

---

#### 3. `logout(id)`

**Rôle :** Déconnecte l'utilisateur et supprime la session.

**Paramètres :**
- `id: int` — ID de l'utilisateur

**Logique :**
```dart
Future<void> logout(int id) async {
  final session = await SessionRequest.getByUser(id);
  if (session != null) {
    await SessionRequest.delete(session.id);
  }
}
```

---

#### 4. `store(user)` (Admin only)

**Rôle :** Crée un nouvel utilisateur.

**Paramètres :**
- `user: User` — Utilisateur à créer

**Logique :**
```dart
Future<void> store(User user) async {
  final isset = await _userRequest.getByUsername(user.username);
  if (isset != null) {
    throw CustomException(message: "Cet utilisateur existe deja.");
  }

  final password = Hash.make(user.password);
  final userMap = user.toMap();
  userMap['password'] = password;
  await _userRequest.store(userMap);
}
```

---

## 🖥️ UI (`auth_screen.dart`)

### Structure

```dart
Scaffold(
  backgroundColor: Color(0xFF0F1117),  // Dark background
  body: Center(
    child: Container(
      width: 400,
      height: 300,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0x0FFFFFFF)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Form(
        child: Column(
          - MediumTitle("Se connecter")
          - TextFormField (username)
          - TextFormField (password + visibility toggle)
          - FilledButton ("Connexion")
        ),
      ),
    ),
  ),
)
```

### Composants

| Élément | Type | Description |
|---------|------|-------------|
| Logo/Title | `MediumTitle` | "Se connecter" |
| Username | `TextFormField` | Nom d'utilisateur |
| Password | `TextFormField` | Mot de passe (obscureText + toggle) |
| Submit | `FilledButton` | Bouton de connexion |

### États du bouton

| État | Enabled | Text |
|------|---------|------|
| Normal | ✅ Oui | "Connexion" |
| Processing | ❌ Non | "Connexion" |

---

## 🔐 Gestion des sessions

### Session Model

```dart
class Session {
  final int id;
  final int userId;
  final DateTime time;  // Expiration (1 heure après création)
}
```

### Cycle de vie d'une session

```
┌──────────────┐
│   Login      │
│   réussi     │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Création    │
│  session     │
│  (T+1h)      │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Navigation  │
│  AppScreen   │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Vérification│
│  expiration  │
└──────┬───────┘
       │
       ├───► Session valide ──► Continue
       │
       └───► Session expirée ──► Logout ──► AuthScreen
```

---

## 🎨 Thème

L'interface utilise le **Design System Mepov** (Dark Precision) :

| Élément | Couleur |
|---------|---------|
| Background | `#0F1117` |
| Card background | Transparent avec border |
| Border | `#0FFFFFFF` (subtil) |
| Text primary | `#EDF0F7` |
| Input border | `#E2E8F0` |
| Button | `#4F8EF7` (accent) |

---

## 📦 Dépendances

```dart
// BLoC
import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Models
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/models/session.dart';

// Request
import 'package:mepov/cores/request/user_request.dart';
import 'package:mepov/cores/request/session_request.dart';

// Helpers
import 'package:mepov/cores/helpers/hash.dart';

// Components
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_snackbar.dart';
import 'package:mepov/cores/components/medium_title.dart';
```

---

## 🔄 Cycle de vie

```
┌─────────────────────────────────────────────────────────┐
│  LaunchScreen                                           │
│  └─► LaunchBloc.add(LaunchInit())                       │
│      └─► Session trouvée ?                              │
│          ├─► Oui ──► goTo(AppScreen)                    │
│          └─► Non ──► AuthScreen                         │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│  AuthScreen                                             │
│  └─► AuthBloc.add(AuthInit())                           │
│      └─► getSession()                                   │
│          ├─► Session trouvée ──► goTo(AppScreen)        │
│          └─► Aucune session ──► Afficher formulaire     │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│  Formulaire de connexion                                │
│  └─► Utilisateur saisit credentials                     │
│      └─► AuthBloc.add(AuthLogin(credentials))           │
│          ├─► Succès ──► goTo(AppScreen)                 │
│          └─► Échec ──► Snackbar                         │
└─────────────────────────────────────────────────────────┘
```

---

## 🛠️ Points d'attention

### 1. Sécurité des mots de passe

Les mots de passe sont hashés avec **BCrypt** :
```dart
final password = Hash.make(user.password);  // Store
BCrypt.checkpw(password, user.password);    // Login
```

### 2. Expiration des sessions

Les sessions expirent après **1 heure** :
```dart
final date = DateTime.now().add(const Duration(hours: 1));
```

### 3. Navigation avec arguments

L'utilisateur est passé en argument lors de la navigation :
```dart
context.goToAndClear(AppRoutes.app, arguments: state.user);
```

### 4. Clear des inputs

Après connexion/déconnexion, les champs sont vidés :
```dart
_usernameController.clear();
_passwordController.clear();
```

---

## 📝 Exemple d'utilisation

### Initialisation (LaunchScreen)

```dart
class _LaunchScreenState extends State<LaunchScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LaunchBloc>().add(LaunchInit());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LaunchBloc, LaunchState>(
      listener: (context, state) {
        if (state is LaunchSession) {
          context.goToAndClear(AppRoutes.app, arguments: state.user);
        }
        if (state is LaunchFailure) {
          // Afficher AuthScreen
        }
      },
      // ...
    );
  }
}
```

### Connexion (AuthScreen)

```dart
// Dans le bouton
onPressed: () {
  if (_formKey.currentState!.validate()) {
    context.read<AuthBloc>().add(
      AuthLogin({
        'username': _usernameController.text,
        'password': _passwordController.text,
      }),
    );
  }
}
```

### Déconnexion (AppScreen)

```dart
showDialog(
  context: context,
  builder: (ctx) => QuestionDialog(
    question: 'Voulez-vous vous déconnecter ?',
    action: () {
      context.read<AuthBloc>().add(AuthLogout(_user?.id));
      Navigator.pop(ctx);
      context.goToAndClear(AppRoutes.auth);
    },
  ),
);
```

---

## 🔗 Liens avec autres features

| Feature | Interaction |
|---------|-------------|
| `launch` | Vérifie session au démarrage |
| `app` | Reçoit l'utilisateur connecté |
| `user` | Création utilisateurs (admin) |
| `session` | Gestion des sessions (Request) |

---

## 🧪 Tests

### Tester la connexion

```dart
test('Login with valid credentials', () async {
  final controller = AuthController();
  
  final user = await controller.login({
    'username': 'admin',
    'password': 'admin@1234',
  });
  
  expect(user, isNotNull);
  expect(user.role, 'admin');
});
```

### Tester session expirée

```dart
test('getSession returns null for expired session', () async {
  final controller = AuthController();
  
  // Créer session expirée
  // ...
  
  final user = await controller.getSession();
  
  expect(user, isNull);
});
```

---

## 📚 Fichiers clés

| Fichier | Rôle |
|---------|------|
| `auth_screen.dart` | UI de connexion |
| `auth_bloc.dart` | State machine |
| `auth_controller.dart` | Logique métier |
| `user_request.dart` | Accès DB utilisateurs |
| `session_request.dart` | Accès DB sessions |

---

*Document créé le 7 mars 2026*
