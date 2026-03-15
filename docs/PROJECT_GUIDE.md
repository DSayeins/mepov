# Mepov — Guide de Développement et d'Itération

> **Version:** 1.1.0
> **Dernière mise à jour:** 9 mars 2026
> **Architecture:** Feature-First + BLoC Pattern
> **Plateforme:** Windows Desktop (Flutter)

---

## 📋 Table des Matières

1. [Vue d'ensemble](#vue-densemble)
2. [Architecture](#architecture)
3. [Structure du Projet](#structure-du-projet)
4. [Patterns Communs](#patterns-communs)
5. [Widgets Réutilisables](#widgets-réutilisables)
6. [Thème & Design System](#thème--design-system)
7. [Base de Données](#base-de-données)
8. [Dépendances](#dépendances)
9. [Guide d'Itération](#guide-ditération)
10. [Checklists](#checklists)

---

## 🎯 Vue d'ensemble

**Mepov** est un système de **Point de Vente (POS)** pour la gestion de boutique.

### Fonctionnalités principales

| Feature | Description | Statut |
|---------|-------------|--------|
| **Dashboard** | Tableau de bord avec KPIs | ✅ Modernisé |
| **Products** | Gestion des articles | ✅ Modernisé |
| **Sales** | Ventes et transactions | ✅ Modernisé |
| **Customers** | Gestion des clients | ✅ Modernisé |
| **Credits** | Crédits et recouvrements | ✅ Modernisé |
| **Expenses** | Dépenses de caisse | ✅ Modernisé |
| **Cashier** | Historique de caisse | ✅ Modernisé |
| **Movement** | Mouvements de stock | ✅ Modernisé |
| **Payment** | Paiements | ✅ Modernisé |
| **Transaction History** | Historique des transactions | ✅ Modernisé |
| **Users** | Gestion des utilisateurs | ⏳ À moderniser |
| **Auth** | Authentification | ✅ Modernisé |

### Rôles utilisateurs

| Rôle | Permissions |
|------|-------------|
| **Admin** | Accès complet + gestion utilisateurs |
| **Caissier** | Ventes, crédits, dépenses |

---

## 🏗️ Architecture

### Pattern: Feature-First + BLoC

```
lib/
├── main.dart                          # Point d'entrée + DI
├── cores/                             # Couche partagée
│   ├── widgets/                       # Widgets réutilisables
│   ├── themes/                        # Thèmes
│   ├── helpers/                       # Helpers
│   ├── models/                        # Modèles de données
│   ├── request/                       # Accès DB (BaseRequest)
│   └── constantes/                    # Constantes
└── features/                          # Features métier
    ├── feature_name/
    │   ├── controller/                # Logique métier
    │   └── view/
    │       ├── feature_screen.dart    # Écran principal
    │       ├── bloc/                  # BLoC (event/state)
    │       └── components/            # Widgets spécifiques
```

### Flux de données

```
┌─────────────────────────────────────────────────────────┐
│  UI (Screen/Component)                                  │
│  └─► Dispatch Event ──► Bloc                            │
│                          └─► Controller                 │
│                              └─► Request                │
│                                  └─► Database           │
│                              └─► Emit State             │
│  └─► Listen State ◄──────────────────────────────────── │
└─────────────────────────────────────────────────────────┘
```

---

## 📁 Structure du Projet

### Fichiers racine

```
mepov/
├── lib/                    # Code source
├── docs/                   # Documentation
│   ├── PROJECT_GUIDE.md    # Ce fichier
│   ├── dependency_injection.md
│   └── features/
│       ├── app.md
│       ├── auth.md
│       ├── movement.md
│       └── ...
├── pubspec.yaml            # Dépendances
└── README.md               # Description projet
```

### Exemple: Feature Movement

```
features/movement/
├── controller/
│   └── movement_controller.dart    # 10 méthodes + validation
└── view/
    ├── movement_screen.dart        # BaseScreenLayout
    ├── bloc/
    │   ├── movement_bloc.dart      # 6 events, 9 states
    │   ├── movement_event.dart
    │   └── movement_state.dart
    └── components/
        ├── movement_action_form.dart   # BaseFormDialog
        └── movement_list_view.dart     # ListView moderne
```

### Exemple: Feature Payment

```
features/payment/
├── controller/
│   └── payment_controller.dart     # 8 méthodes + validation
└── view/
    ├── payment_screen.dart         # BaseScreenLayout + InfoCard
    ├── bloc/
    │   ├── payment_bloc.dart       # 5 events, 8 states
    │   ├── payment_event.dart
    │   └── payment_state.dart
    └── components/
        ├── payment_create_form.dart    # BaseFormDialog
        └── payment_list_view.dart      # ListView moderne
```

---

## 🔁 Patterns Communs

### 1. BLoC Pattern

```dart
// ─────────────────────────────────────────────
//  BLOC
// ─────────────────────────────────────────────
class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final FeatureController _controller;
  
  // Cache local
  List<Item> _items = [];

  FeatureBloc(this._controller) : super(const FeatureInitial()) {
    on<FeatureInit>(_onInit);
    on<FeatureCreate>(_onCreate);
    on<FeatureDelete>(_onDelete);
    on<FeatureExport>(_onExport);
  }

  Future<void> _onInit(FeatureInit event, Emitter<FeatureState> emit) async {
    try {
      emit(const FeatureLoading());
      _items = await _controller.getAll();
      emit(FeatureLoaded(items: _items));
    } catch (e) {
      emit(FeatureError(_extractMessage(e)));
    }
  }

  String _extractMessage(dynamic exception) {
    if (exception is Exception) {
      return exception.toString().replaceFirst('Exception: ', '');
    }
    return 'Une erreur est survenue';
  }

  // Helpers
  List<Item> get items => _items;
  bool get hasData => _items.isNotEmpty;
}
```

### 2. Controller Pattern

```dart
// ─────────────────────────────────────────────
//  CONTROLLER
// ─────────────────────────────────────────────
class FeatureController {
  final _request = FeatureRequest();

  // CRUD
  Future<List<Item>> getAll() async => await _request.getAll();
  Future<Item?> getById(int id) async => await _request.getOne(id);
  Future<void> create(Item item) async {
    // Validation
    if (item.isValid) {
      await _request.store(item.toMap());
    }
  }
  Future<void> update(Item item) async => await _request.update(item.id, item.toMap());
  Future<void> delete(int id) async => await _request.delete(id);

  // Stats
  Future<int> getCount() async {
    final items = await getAll();
    return items.length;
  }
}
```

### 3. Request Pattern

```dart
// ─────────────────────────────────────────────
//  REQUEST (hérite de BaseRequest)
// ─────────────────────────────────────────────
class FeatureRequest extends BaseRequest<Item> {
  FeatureRequest() : super(table: 'features', fromMap: Item.fromMap);

  // Méthodes spécifiques
  Future<List<Item>> getByCategory(int categoryId) async {
    return run((db) async {
      final result = await db.getAll(
        table: table,
        where: {'categoryId': categoryId},
        order: 'name ASC',
      );
      return result.map((value) => Item.fromMap(value)).toList();
    });
  }
}
```

### 4. Screen Pattern

```dart
// ─────────────────────────────────────────────
//  SCREEN
// ─────────────────────────────────────────────
class FeatureScreen extends StatefulWidget {
  const FeatureScreen({super.key});

  @override
  State<FeatureScreen> createState() => _FeatureScreenState();
}

class _FeatureScreenState extends State<FeatureScreen> 
    with NotificationMixin<FeatureScreen> {
  
  @override
  void initState() {
    super.initState();
    context.read<FeatureBloc>().add(const FeatureInit());
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      header: ScreenHeader(
        title: 'Titre',
        subtitle: _buildSubtitle(),
        icon: FontAwesomeIcons.icon,
        actions: [_buildActionButton()],
      ),
      body: Column(
        children: [
          AppSearchBar(onChanged: _search),
          const SizedBox(height: AppSpacing.md),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return BlocConsumer<FeatureBloc, FeatureState>(
      listener: (context, state) {
        if (state is FeatureError) showError(state.message);
        if (state is FeatureCreated) showSuccess('Créé avec succès');
        if (state is FeatureDeleted) showSuccess('Supprimé avec succès');
      },
      builder: (context, state) {
        return ContentSwitcher<Item>(
          data: state is FeatureLoaded ? state.items : [],
          isLoading: state is FeatureLoading,
          error: state is FeatureError ? state.message : null,
          emptyMessage: AppTexts.noData,
          onBuildSuccess: (items) => FeatureListView(items: items),
          onRetry: () {
            context.read<FeatureBloc>().add(const FeatureInit());
          },
        );
      },
    );
  }
}
```

### 5. Form Dialog Pattern

```dart
// ─────────────────────────────────────────────
//  FORM DIALOG
// ─────────────────────────────────────────────
class FeatureCreateForm extends StatefulWidget {
  const FeatureCreateForm({super.key});

  @override
  State<FeatureCreateForm> createState() => _FeatureCreateFormState();
}

class _FeatureCreateFormState extends State<FeatureCreateForm> 
    with NotificationMixin<FeatureCreateForm> {
  
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormDialog(
      title: 'Nouveau',
      subtitle: 'Créer un élément',
      icon: FontAwesomeIcons.plus,
      width: 500,
      child: _buildForm(),
      actions: [_buildSubmitButton()],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          AppFormField(
            label: 'Nom',
            icon: FontAwesomeIcons.tag,
            controller: _controller,
            validator: (v) => v?.isEmpty ?? true ? AppTexts.emptyField : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<FeatureBloc, FeatureState>(
      listener: (context, state) {
        if (state is FeatureCreated) {
          FormHelpers.close(context);
          showSuccess('Créé avec succès');
        } else if (state is FeatureError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        _isLoading = state is FeatureProcessing;
        return FormActionButton(
          label: _isLoading ? 'Création...' : 'Créer',
          icon: FontAwesomeIcons.check,
          backgroundColor: AppColors.success,
          isLoading: _isLoading,
          onPressed: _submit,
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final item = Item(
        id: 0,
        name: _controller.text.trim(),
      );
      context.read<FeatureBloc>().add(FeatureCreate(item));
    }
  }
}
```

### 6. Delete Confirmation Dialog

```dart
// ─────────────────────────────────────────────
//  DIALOGUE DE CONFIRMATION
//  Composant réutilisable pour suppressions
// ─────────────────────────────────────────────

// Usage simple
final confirmed = await showDeleteConfirmation(
  context: context,
  title: 'Confirmer la suppression',
  message: 'Voulez-vous supprimer cet élément ?',
);

if (confirmed) {
  // Action de suppression
}

// Usage avec PaymentDeleteDialog
final confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => PaymentDeleteDialog(payment: payment),
);
```

---

## 🧩 Widgets Réutilisables

### BaseScreenLayout

```dart
BaseScreenLayout(
  header: ScreenHeader(
    title: 'Titre',
    subtitle: Text('Sous-titre'),
    icon: FontAwesomeIcons.icon,
    actions: [ActionButton(...)],
  ),
  body: Column(children: [...]),
  floatingActionButton: FloatingActionButton(...),
)
```

### BaseFormDialog

```dart
BaseFormDialog(
  title: 'Titre',
  subtitle: 'Sous-titre',
  icon: FontAwesomeIcons.icon,
  width: 500,
  child: Column(children: [...]),  // Contenu
  actions: [FormActionButton(...)],  // Boutons
)
```

### AppFormField

```dart
AppFormField(
  label: 'Label',
  icon: FontAwesomeIcons.icon,
  controller: _controller,
  hint: 'Hint',
  validator: (v) => ...,
  onChanged: (v) => ...,
  readOnly: false,
  enabled: true,
  inputFormatters: [...],
  prefix: Icon(...),
  suffix: Icon(...),
)
```

### AppDropdownField

```dart
AppDropdownField<T>(
  label: 'Label',
  icon: FontAwesomeIcons.icon,
  value: selectedValue,
  items: items.map((i) => DropdownMenuItem(...)).toList(),
  onChanged: (v) => ...,
  enabled: true,
  hint: 'Sélectionner',
)
```

### ContentSwitcher

```dart
ContentSwitcher<Item>(
  data: items,
  isLoading: isLoading,
  error: errorMessage,
  emptyMessage: 'Aucune donnée',
  onBuildSuccess: (data) => ListView(...),
  onRetry: () => refresh(),
)
```

### ActionButton

```dart
ActionButton(
  label: 'Action',
  icon: FontAwesomeIcons.icon,
  onPressed: () => ...,
  variant: ActionButtonVariant.primary,  // ou success, danger, outlined
  size: ActionButtonSize.medium,  // ou small, large
  isLoading: false,
)
```

### NotificationMixin

```dart
class _ScreenState extends State<Screen>
    with NotificationMixin<Screen> {

  void _onAction() {
    showSuccess('Succès !');
    showError('Erreur !');
    showInfo('Info');
    showWarning('Attention');
  }
}
```

### DeleteConfirmationDialog

```dart
// Dialogue générique
DeleteConfirmationDialog(
  title: 'Confirmer',
  message: 'Êtes-vous sûr ?',
  isDestructive: true,  // true = danger, false = warning
)

// Helper function
final confirmed = await showDeleteConfirmation(
  context: context,
  title: 'Confirmer',
  message: 'Message',
);

// Spécifique Payment
PaymentDeleteDialog(payment: payment)
```

---

## 🎨 Thème & Design System

### Couleurs (AppColors)

```dart
// Backgrounds
static const Color bgBase = Color(0xFF0F1117);
static const Color bgSurface = Color(0xFF171B26);
static const Color bgElevated = Color(0xFF1E2333);

// Accent
static const Color accent = Color(0xFF4F8EF7);

// Sémantiques
static const Color success = Color(0xFF34C984);
static const Color warning = Color(0xFFF59E0B);
static const Color danger = Color(0xFFEF4444);

// Textes
static const Color textPrimary = Color(0xFFEDF0F7);
static const Color textSecondary = Color(0xFF8892A4);
static const Color textMuted = Color(0xFF4D5568);

// Bordures
static const Color border = Color(0x0FFFFFFF);
```

### Espacements (AppSpacing)

```dart
static const double xs = 4;
static const double sm = 8;
static const double md = 12;
static const double lg = 16;
static const double xl = 20;
static const double xxl = 24;
```

### Border Radius (AppRadius)

```dart
static const double sm = 8;
static const double md = 12;
static const double lg = 16;
static const double xl = 24;
```

### Typographie

```dart
// Famille
fontFamily: 'Sora'

// Styles
TextStyle(
  fontFamily: 'Sora',
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: AppColors.textPrimary,
)
```

---

## 🗄️ Base de Données

### Tables principales

| Table | Description |
|-------|-------------|
| `products` | Articles |
| `customers` | Clients |
| `sales` | Ventes |
| `sale_items` | Items de vente |
| `payments` | Paiements |
| `credits` | Crédits |
| `cashiers` | Caisses |
| `expenses` | Dépenses |
| `movements` | Mouvements de stock |
| `transactions` | Historique des transactions |
| `refunds` | Retours |
| `users` | Utilisateurs |
| `sessions` | Sessions |

### BaseRequest

Toutes les requests héritent de `BaseRequest<T>` :

```dart
class FeatureRequest extends BaseRequest<Feature> {
  FeatureRequest() : super(table: 'features', fromMap: Feature.fromMap);
}
```

Méthodes disponibles :
- `getAll()`
- `getOne(id)`
- `getLast()`
- `store(data)`
- `update(id, data)`
- `delete(id)`

---

## 📦 Dépendances

```yaml
dependencies:
  flutter_bloc: ^9.0.0       # BLoC
  equatable: ^2.0.5          # Value equality
  font_awesome_flutter: ^10.7.0  # Icons
  excel: ^4.0.6              # Export Excel
  path_provider: ^2.1.5      # Chemins de fichiers
  bcrypt: ^1.1.3             # Hash mot de passe
  get_it: ^9.2.1             # Dependency Injection
```

---

## 🚀 Guide d'Itération

### Pour créer une nouvelle feature

1. **Créer la structure**
   ```bash
   features/nouvelle_feature/
   ├── controller/
   │   └── nouvelle_feature_controller.dart
   └── view/
       ├── nouvelle_feature_screen.dart
       ├── bloc/
       │   ├── nouvelle_feature_bloc.dart
       │   ├── nouvelle_feature_event.dart
       │   └── nouvelle_feature_state.dart
       └── components/
           ├── nouvelle_feature_create_form.dart
           └── nouvelle_feature_list_view.dart
   ```

2. **Créer le Model**
   ```dart
   // cores/models/nouvelle_feature.dart
   class NouvelleFeature extends Equatable {
     final int id;
     final String name;
     // ...
   }
   ```

3. **Créer le Request**
   ```dart
   // cores/request/nouvelle_feature_request.dart
   class NouvelleFeatureRequest extends BaseRequest<NouvelleFeature> {
     NouvelleFeatureRequest() : super(table: 'nouvelles_features', fromMap: NouvelleFeature.fromMap);
   }
   ```

4. **Créer le Controller**
   ```dart
   // features/nouvelle_feature/controller/nouvelle_feature_controller.dart
   class NouvelleFeatureController {
     final _request = NouvelleFeatureRequest();
     // Méthodes CRUD + stats
   }
   ```

5. **Créer le BLoC**
   ```dart
   // features/nouvelle_feature/view/bloc/nouvelle_feature_bloc.dart
   class NouvelleFeatureBloc extends Bloc<NouvelleFeatureEvent, NouvelleFeatureState> {
     // Events, States, Cache local
   }
   ```

6. **Créer l'Écran**
   ```dart
   // features/nouvelle_feature/view/nouvelle_feature_screen.dart
   class NouvelleFeatureScreen extends StatefulWidget {
     // BaseScreenLayout + ContentSwitcher
   }
   ```

7. **Créer le Formulaire**
   ```dart
   // features/nouvelle_feature/view/components/nouvelle_feature_create_form.dart
   class NouvelleFeatureCreateForm extends StatefulWidget {
     // BaseFormDialog + AppFormField
   }
   ```

8. **Créer la Liste**
   ```dart
   // features/nouvelle_feature/view/components/nouvelle_feature_list_view.dart
   class NouvelleFeatureListView extends StatelessWidget {
     // ListView.separated + cards modernes
   }
   ```

9. **Enregistrer dans main.dart**
   ```dart
   // lib/main.dart
   BlocProvider<NouvelleFeatureBloc>(
     create: (_) => NouvelleFeatureBloc(sl()),
   ),
   ```

10. **Ajouter la navigation**
    ```dart
    // features/app/view/app_screen.dart
    _NavDestination(
      icon: FontAwesomeIcons.icon,
      label: 'Nouvelle Feature',
      section: 'Section',
    ),
    ```

---

## ✅ Checklists

### Checklist: Création Feature

- [ ] Structure de dossiers créée
- [ ] Model créé avec Equatable
- [ ] Request créé (hérite de BaseRequest)
- [ ] Controller créé (instances privées)
- [ ] BLoC créé (events + states)
- [ ] Screen créé (BaseScreenLayout)
- [ ] Form créé (BaseFormDialog)
- [ ] ListView créé (cards modernes)
- [ ] BLoC enregistré dans main.dart
- [ ] Navigation ajoutée dans AppScreen
- [ ] Documentation créée dans docs/features/
- [ ] Tests de validation
- [ ] Tests de notification

### Checklist: Modernisation Feature

- [ ] Screen utilise BaseScreenLayout
- [ ] Header utilise ScreenHeader
- [ ] Search utilise AppSearchBar
- [ ] Content utilise ContentSwitcher
- [ ] Form utilise BaseFormDialog
- [ ] Champs utilisent AppFormField
- [ ] Dropdown utilise AppDropdownField
- [ ] Boutons utilisent ActionButton
- [ ] Notifications utilisent NotificationMixin
- [ ] BLoC a cache local
- [ ] BLoC a helpers (getters)
- [ ] Controller a instances privées
- [ ] Controller a validation
- [ ] States sont nommés correctement (Loading/Loaded/Error)
- [ ] Events sont nommés correctement (Create/Delete/Export)
- [ ] Documentation mise à jour

### Checklist: Pull Request

- [ ] Code analysé (`flutter analyze`)
- [ ] Aucune erreur
- [ ] Warnings `info` acceptables (withOpacity)
- [ ] Tests manuels effectués
- [ ] Documentation mise à jour
- [ ] Commit message clair
- [ ] Review demandée

---

## 📚 Documentation par Feature

| Feature | Documentation | Statut |
|---------|--------------|--------|
| App | `docs/features/app.md` | ✅ |
| Auth | `docs/features/auth.md` | ✅ |
| Movement | `docs/features/movement.md` | ✅ |
| Payment | `docs/features/payment.md` | ✅ |
| Transaction History | `docs/features/transaction_history.md` | ✅ |
| Customer | `docs/features/customer.md` | ⏳ |
| Product | `docs/features/product.md` | ⏳ |
| Sale | `docs/features/sale.md` | ⏳ |
| Credit | `docs/features/credit.md` | ⏳ |
| Dashboard | `docs/features/dashboard.md` | ⏳ |
| Cashier | `docs/features/cashier.md` | ⏳ |
| Expense | `docs/features/expense.md` | ⏳ |
| User | `docs/features/user.md` | ⏳ |

---

## 🛠️ Commandes Utiles

```bash
# Analyse du code
flutter analyze

# Correction automatique
dart fix --apply

# Build Windows
flutter build windows

# Run avec debug
flutter run -d windows

# Clean build
flutter clean && flutter pub get

# Test unitaire
flutter test
```

---

## 📞 Support & Questions

Pour toute question sur l'architecture ou les patterns :

1. Consulter ce document
2. Vérifier les features existantes (Movement, Customer, etc.)
3. Examiner les widgets dans `cores/widgets/`

---

*Document de référence pour le développement et l'itération sur Mepov*
*Dernière mise à jour : 9 mars 2026*
