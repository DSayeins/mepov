# Movement Feature — Documentation Complète

## 📋 Vue d'ensemble

La feature **Movement** gère les **mouvements de stock** (entrées et sorties) des produits dans Mepov.

**Cas d'usage :**
- Transfert de produits entre lieux (boutique, magasin, etc.)
- Ajustement de stock (stockage/déstockage)
- Historique des mouvements par produit
- Export des mouvements vers Excel

---

## 🏗️ Architecture

```
features/movement/
├── controller/
│   └── movement_controller.dart     # Logique métier + validation
└── view/
    ├── movement_screen.dart         # Écran principal
    ├── bloc/
    │   ├── movement_bloc.dart       # State machine
    │   ├── movement_event.dart      # Événements
    │   └── movement_state.dart      # États
    └── components/
        ├── movement_action_form.dart    # Formulaire d'ajout
        └── movement_list_view.dart      # Liste des mouvements
```

---

## 🔄 BLoC Pattern

### Events (`movement_event.dart`)

| Event | Payload | Description |
|-------|---------|-------------|
| `MovementInit` | `productId: int` | Initialisation |
| `MovementLoad` | `productId: int` | Chargement |
| `MovementCreate` | `movement: Movement` | Création |
| `MovementDelete` | `id: int` | Suppression |
| `MovementExport` | `product, movements` | Export Excel |
| `MovementRefresh` | `productId: int` | Rafraîchissement |

### States (`movement_state.dart`)

| State | Payload | Description |
|-------|---------|-------------|
| `MovementInitial` | - | État initial |
| `MovementLoading` | - | Chargement |
| `MovementLoaded` | `movements, product` | Données chargées |
| `MovementProcessing` | - | Traitement en cours |
| `MovementCreated` | - | Mouvement créé |
| `MovementDeleted` | - | Mouvement supprimé |
| `MovementExporting` | - | Export en cours |
| `MovementExported` | - | Export réussi |
| `MovementError` | `message: String` | Erreur |

### Diagramme de flux

```
┌─────────────────────────────────────────────────────────┐
│  MovementInit(productId)                                │
│  └─► MovementLoading                                    │
│      ├─► _controller.getByProduct()                     │
│      └─► _controller.getProduct()                       │
│          └─► MovementLoaded(movements, product)         │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│  MovementCreate(movement)                               │
│  └─► MovementProcessing                                 │
│      ├─► _controller.add()                              │
│      └─► _loadData() (auto-refresh)                     │
│          └─► MovementCreated                            │
│              └─► MovementLoaded(newData)                │
└─────────────────────────────────────────────────────────┘
```

---

## 🎯 Controller (`movement_controller.dart`)

### Méthodes publiques

```dart
// CRUD
Future<List<Movement>> getByProduct(int productId)
Future<Movement?> getById(int id)
Future<Product?> getProduct(int productId)
Future<void> add(Movement movement)
Future<void> remove(Movement movement)
Future<void> delete(int id)

// Statistiques
Future<int> getTotalEntries(int productId)
Future<int> getTotalExits(int productId)
Future<Map<String, List<Movement>>> getMovementsByType(int productId)

// Export
Future<String> exportExcel({product, movements})
```

### Validation

```dart
// Dans add()
if (movement.type == 'sortie' && movement.quantity > product.quantity) {
  throw CustomException(message: 'Quantité insuffisante en stock');
}

// Ajustement automatique du stock
final newQuantity = movement.type == 'entrée'
    ? product.quantity + movement.quantity
    : product.quantity - movement.quantity;
```

---

## 🖥️ UI (`movement_screen.dart`)

### Structure

```
┌─────────────────────────────────────────────────────────────┐
│  🛢️ Mouvements de stock   [➕ Ajouter] [📄 Exporter]       │
│  15 mouvements                                              │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────┐   │
│  │  🏷️ Produit    📦 Quantité    💲 Prix              │   │
│  │  Nom           50           150 000 F              │   │
│  └─────────────────────────────────────────────────────┘   │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  [➡️] ENTRÉE                [50 000 F]              │   │
│  │      stockage                                        │   │
│  │  📍 De: magasin  →  📍 À: boutique  📅 7 Mar        │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Widgets utilisés

```dart
// Layout de base
BaseScreenLayout(
  header: ScreenHeader(...),
  body: Column(...),
)

// Info cards
InfoCard(
  title: 'Produit',
  value: product.name,
  icon: FontAwesomeIcons.tag,
)

// Switch d'états
ContentSwitcher<Movement>(
  data: movements,
  isLoading: isLoading,
  error: error,
  emptyMessage: 'Aucun mouvement',
  onBuildSuccess: (data) => MovementListView(...),
  onRetry: () => refresh(),
)
```

---

## 📝 MovementActionForm

### Champs du formulaire

| Champ | Type | Validation |
|-------|------|------------|
| Type | Dropdown | 'entrée' ou 'sortie' |
| Quantité | Nombre | > 0, ≤ stock (si sortie) |
| Origine | Texte | ≠ 'boutique' si entrée |
| Destination | Texte | ≠ 'boutique' si sortie |

### Logique métier

```dart
// Type sélectionné → Origine/Destination auto-remplies
if (type == 'entrée') {
  destination = 'boutique';
  origin = '';
} else {
  origin = 'boutique';
  destination = '';
}

// Validation quantité
if (type == 'sortie' && quantity > product.quantity) {
  return 'Quantité insuffisante (${product.quantity})';
}
```

### Lieux disponibles

```dart
final locations = [
  'boutique',
  'magasin',
  'falabi',
  'royal article',
];
```

---

## 📊 MovementListView

### Structure d'un item

```dart
_MovementListItem(
  movement: movement,
  canDelete: user.role == 'admin',
  onDelete: () => _showDeleteDialog(movement),
)
```

### Affichage

```
┌─────────────────────────────────────────────────────┐
│  [➡️] ENTRÉE                [50 000 F]    [🗑️]    │
│      stockage                                       │
│  📍 De: magasin  →  📍 À: boutique  📅 7 Mar       │
└─────────────────────────────────────────────────────┘
```

### Couleurs par type

| Type | Couleur | Icône |
|------|---------|-------|
| Entrée | Vert (`#34C984`) | `arrowRightToBracket` |
| Sortie | Rouge (`#EF4444`) | `arrowRightFromBracket` |

---

## 🔧 Helpers & Mixins

### NotificationMixin

```dart
class _MovementScreenState extends State<MovementScreen> 
    with NotificationMixin<MovementScreen> {
  
  // Utilisation
  showSuccess('Mouvement ajouté');
  showError(state.message);
}
```

### FormHelpers

```dart
// Dans MovementActionForm
FormHelpers.close(context);  // Ferme le dialog
```

---

## 📦 Dependencies

```yaml
dependencies:
  flutter_bloc: ^9.0.0
  font_awesome_flutter: ^10.7.0
  excel: ^4.0.6
```

---

## 🚀 Exemple d'utilisation

### Initialisation

```dart
// Dans initState
context.read<MovementBloc>().add(MovementInit(productId));

// Dans le widget
BlocBuilder<MovementBloc, MovementState>(
  builder: (context, state) {
    if (state is MovementLoading) return LoadingWidget();
    if (state is MovementLoaded) {
      return MovementScreen(
        product: state.product,
        movements: state.movements,
      );
    }
    if (state is MovementError) return ErrorWidget(state.message);
  },
)
```

### Création

```dart
final movement = Movement(
  id: 0,
  productId: productId,
  type: 'entrée',
  quantity: 50,
  origin: 'magasin',
  destination: 'boutique',
  description: 'stockage',
  date: DateTime.now(),
);

context.read<MovementBloc>().add(MovementCreate(movement));
// Auto-refresh après création
```

### Suppression

```dart
showDialog(
  context: context,
  builder: (ctx) => AlertDialog(
    title: Text('Confirmer'),
    content: Text('Supprimer ce mouvement ?'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Annuler')),
      FilledButton(
        onPressed: () {
          Navigator.pop(ctx);
          context.read<MovementBloc>().add(MovementDelete(id));
        },
        child: Text('Supprimer'),
      ),
    ],
  ),
);
```

### Export

```dart
final state = context.read<MovementBloc>().state;
if (state is MovementLoaded) {
  context.read<MovementBloc>().add(
    MovementExport(state.product, state.movements),
  );
}
```

---

## 📝 Modèle de données

### Movement

```dart
class Movement extends Equatable {
  final int id;
  final int productId;
  final String type;  // 'entrée' ou 'sortie'
  final int quantity;
  final String origin;
  final String destination;
  final String description;
  final DateTime date;
}
```

### Product

```dart
class Product extends Equatable {
  final int id;
  final String name;
  final String description;
  final String barcode;
  final int quantity;
  final int price;
  final int alert;
  final DateTime date;
}
```

---

## 🛠️ Points d'attention

### 1. Gestion du stock

- **Entrée** : `quantity = stock + movement.quantity`
- **Sortie** : `quantity = stock - movement.quantity`
- **Validation** : Vérifier stock suffisant avant sortie

### 2. Trace des annulations

```dart
// Dans remove()
final reverseMovement = movement.copyWith(
  date: DateTime.now(),
  quantity: -movement.quantity,
  description: 'Annulation: ${movement.description}',
);
await _movementRequest.store(reverseMovement.toMap());
```

### 3. Auto-refresh

Après chaque CRUD, recharger les données :

```dart
await _loadData(_product!.id, emit);
```

### 4. Product nullable

```dart
Product? _product;

if (_product == null) {
  emit(const MovementError('Produit introuvable'));
  return;
}
```

---

## 📊 Statistiques

### Totaux

```dart
final entries = await controller.getTotalEntries(productId);
final exits = await controller.getTotalExits(productId);
```

### Par type

```dart
final byType = await controller.getMovementsByType(productId);
// {'entries': [...], 'exits': [...]}
```

---

## 🎨 Thème

### Couleurs utilisées

| Élément | Couleur | Code |
|---------|---------|------|
| Background | `bgBase` | `#0F1117` |
| Surface | `bgSurface` | `#171B26` |
| Accent | `accent` | `#4F8EF7` |
| Success | `success` | `#34C984` |
| Danger | `danger` | `#EF4444` |
| Warning | `warning` | `#F59E0B` |

---

## ✅ Checklist pour itération future

- [ ] Mettre à jour `MovementBloc` (events/states)
- [ ] Mettre à jour `MovementController` (méthodes)
- [ ] Mettre à jour `MovementScreen` (listener/builder)
- [ ] Mettre à jour `MovementActionForm` (submit)
- [ ] Tester création/suppression
- [ ] Tester export Excel
- [ ] Tester validation stock
- [ ] Vérifier notifications

---

*Document créé le 7 mars 2026*
