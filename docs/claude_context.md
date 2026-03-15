# Mepov — Contexte pour les itérations futures

---

## Instructions pour l'IA

Tu travailles sur l'application Flutter Windows **Mepov**.
Respecte strictement les conventions ci-dessous — elles ont été établies après refactoring et **ne doivent pas être réintroduites dans leur ancienne forme**.

### ❌ Ne jamais faire
- Utiliser `BlocConsumer` — toujours `BlocListener` + `BlocBuilder` séparés
- Utiliser `Container` pour la couleur seule — utiliser `ColoredBox`
- Utiliser `Container` pour décoration + padding — utiliser `DecoratedBox` + `Padding` séparés
- Utiliser `withOpacity(...)` — utiliser `withValues(alpha: ...)`
- Recréer `FormHelpers.showSuccess/showError` — utiliser `NotificationMixin`
- Recréer `BaseFormActions` — passer `actions: [...]` directement à `BaseFormDialog`
- Stocker `isLoading` en champ de state — le dériver du state BLoC localement dans le builder
- Comparer `user.role == 'admin'` — utiliser `user.isAdmin`
- Remonter le `BlocListener` dans un sous-widget — toujours au niveau du `build()` principal
- Réimplémenter `getAll/getFirst/getLast/exists/count` dans les classes filles de `BaseRequest`
- Reproduire la logique loading/style dans `FormActionButton` — délègue à `ActionButton`
- Utiliser `switch` répétés pour les tailles/couleurs — utiliser des maps `const`
- Utiliser `try/catch` pour `firstWhere` — utiliser `firstOrNull`
- Utiliser `AlwaysStoppedAnimation<Color>` — le type est inféré, écrire `AlwaysStoppedAnimation(c)`
- Utiliser `roleController: TextEditingController` pour le rôle — utiliser `AppDropdownField<UserRole>`
- Stocker `_cashiers` en state local dans un screen — toujours lire depuis le state BLoC
- Utiliser `AppColors.gradientSecondary` — n'existe pas dans `AppColors`, utiliser `const Color(0xFF2E5C9A)` en attendant de le déplacer dans `AppColors`
- Utiliser `TextStyle(fontFamily: 'Sora', ...)` inline — utiliser `AppTextStyles.*` + `.copyWith()`

### ✅ Toujours faire
- Extraire les données du state **une seule fois** en haut du builder BLoC
- Utiliser `ContentSwitcher<T>` pour les états loading / error / empty / success
- Utiliser `NotificationMixin` pour les snackbars dans les `StatefulWidget`
- Utiliser `BaseFormState<T>` comme classe de base pour tous les State de formulaires
- Utiliser `ActionButton` avec `ActionButtonVariant` plutôt que des `FilledButton` custom
- Utiliser `AppSearchBar` comme base pour toute barre de recherche
- Utiliser `AnimatedOpacity` pour les boutons désactivés plutôt que `onPressed: null` seul
- Utiliser `MouseRegion` + `AnimatedContainer` pour le hover sur les cards
- Utiliser `AnimatedOpacity(opacity: 0)` pour les actions visibles uniquement au hover
- Utiliser `AnimatedSize` pour les panneaux collapsibles
- Utiliser `AnimatedDefaultTextStyle` pour animer la couleur des labels
- Utiliser `AnimatedSwitcher` pour les changements d'icône
- Passer `keyboardType: TextInputType.number` sur tous les champs numériques
- Utiliser `int.parse(value.toString())` pour caster les retours MySQL (`BigInt`)
- Utiliser `List.unmodifiable(_list)` dans les states BLoC émis
- Nommer les boutons d'action de façon explicite (`'Valider la vente'` > `'Vente'`)
- Utiliser `addPostFrameCallback` pour les `setState` appelés depuis un validator

---

## Stack
Flutter Windows · Feature-First + BLoC · Thème sombre
Dépendances : `flutter_bloc`, `font_awesome_flutter`, `get_it`, `equatable`, `mysql_utils`
Police : **Sora** + **JetBrainsMono** (montants) · Couleurs : `AppColors.*` · Espacements : `AppSpacing.*` · Radius : `AppRadius.*`

---

## Fichiers complétés

| Fichier | Résumé |
|---|---|
| `cores/config/request/base_request.dart` | Classe de base générique pour toutes les requêtes MySQL |
| `cores/models/user.dart` | `UserRole` enum, `isAdmin`, `isCaissier`, `user.state` inchangé |
| `cores/models/cart_data.dart` | `totalPrice` getter calculé |
| `cores/themes/app_theme.dart` | Design system complet — couleurs, espacements, radius, typographie, thème Material |
| `cores/widgets/base_screen_layout.dart` | Tous les composants UI réutilisables des screens |
| `cores/widgets/base_form_layout.dart` | Dialog, champs, boutons, `BaseFormState`, `NotificationMixin` importé |
| `cores/widgets/notification_mixin.dart` | Overlay animé, `NotificationService`, `NotificationBanner` |
| `features/products/view/product_screen.dart` | Screen produits |
| `features/products/view/components/product_search_form.dart` | Barre de recherche produits |
| `features/products/request/product_request.dart` | Requêtes MySQL produits |
| `features/sale/product/view/sale_product_screen.dart` | Screen sélection produit |
| `features/sale/product/view/components/sale_product_list_view.dart` | Liste produits vente avec statut stock |
| `features/sale/product/request/sale_product_request.dart` | Requêtes MySQL produits vente |
| `features/sale/cart/view/cart_screen.dart` | Panier — footer 3 boutons |
| `features/sale/cart/view/components/cart_list_view.dart` | Liste articles panier |
| `features/sale/cart/view/bloc/cart_bloc.dart` | Incrément quantité si produit existant |
| `features/sale/transaction/view/transaction_screen.dart` | Écran transaction |
| `features/movement/view/movement_screen.dart` | Mouvements de stock — liste inlinée |
| `features/movement/view/components/movement_action_form.dart` | Formulaire ajout mouvement |
| `features/credit/view/components/credit_payment_create_form.dart` | Formulaire paiement crédit |
| `features/cashier/view/cashier_screen.dart` | Screen caissiers — export menu, filtres animés |
| `features/user/views/components/user_edit_form.dart` | Formulaire édition utilisateur |

---

## Composants réutilisables

### `base_screen_layout.dart`
```dart
BaseScreenLayout(header: ScreenHeader(...), body: ...)

ScreenHeader(
  title:       'Titre',
  subtitle:    Text(...),       // Widget — peut être BlocBuilder
  icon:        FontAwesomeIcons.tag,
  actions:     [ActionButton(...)],
  breadcrumbs: [AppBreadcrumb(label: 'Accueil', onTap: () => ...), AppBreadcrumb(label: 'Produits')],
)

AppSearchBar(controller, hint, onChanged, onClear)

ContentSwitcher<T>(
  data:          items,
  isLoading:     state is MyLoading,
  error:         state is MyError ? state.message : null,
  emptyIcon:     FontAwesomeIcons.boxOpen,
  emptyMessage:  'Aucun élément',
  emptySubtitle: 'Sous-titre optionnel',
  emptyAction:   ActionButton(...),   // optionnel
  onRetry:       () => context.read<MyBloc>().add(MyInit()),
  onBuildSuccess: (items) => MyListView(items: items),
)

ActionButton(label, icon, onPressed, variant, size, isLoading)
// variants : primary | success | danger | outlined | warning
// sizes    : small | medium | large

InfoCard(title, value, icon, subtitle, color, onTap)
StatsCard(title, value, icon, isPositive, trendValue, color)
// ⚠️ isPositive: bool (anciennement trend: String)

AppBreadcrumb(label, icon, onTap)  // onTap null → item courant (non cliquable)
AppDivider(color, indent, endIndent)
AppGap(size)   // SizedBox vertical
AppHGap(size)  // SizedBox horizontal
AppStatusBadge(AppStatus.paid | partial | unpaid | alert)
AppKpiCard(label, value, icon, accentColor, subtitle)
```

### `base_form_layout.dart`
```dart
BaseFormDialog(
  title:          'Titre',
  icon:           FontAwesomeIcons.plus,
  subtitle:       'Sous-titre',     // optionnel
  child:          Form(...),
  actions:        [FormActionButton(...)],
  width:          500,              // défaut
  gradientColors: [AppColors.accent, const Color(0xFF2E5C9A)],  // défaut
)

BaseFormHeader(title, icon, subtitle, gradientColors)

FormActionButton(
  label:         'Enregistrer',
  icon:          FontAwesomeIcons.check,
  onPressed:     _submit,
  variant:       ActionButtonVariant.success,   // prioritaire sur isDestructive
  isLoading:     state is MyProcessing,
  isDestructive: false,
)

AppFormField(
  label:           'Nom',
  icon:            FontAwesomeIcons.user,
  controller:      _ctrl,
  validator:       (v) => v!.isEmpty ? AppTexts.emptyField : null,
  onChanged:       (v) => ...,
  hint:            'Jean Dupont',
  readOnly:        false,
  enabled:         true,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  keyboardType:    TextInputType.number,
  prefix:          ...,
  suffix:          IconButton(...),
  autoFocus:       false,
  maxLines:        1,
  focusNode:       ...,
)

AppDropdownField<UserRole>(
  label:     'Rôle',
  icon:      FontAwesomeIcons.userShield,
  value:     _selectedRole,
  items:     UserRole.values.map((r) => DropdownMenuItem(value: r, child: Text(r.label))).toList(),
  onChanged: (v) => setState(() => _selectedRole = v ?? _selectedRole),
  enabled:   true,
  hint:      'Choisir...',
)
```

### `notification_mixin.dart`
```dart
// Dans un StatefulWidget — préférer BaseFormState pour les formulaires
class _MyState extends State<MyWidget> with NotificationMixin<MyWidget> {
  void example() {
    showSuccess('Enregistré avec succès');
    showError('Une erreur est survenue');
    showWarning('Attention');
    showInfo('3 résultats trouvés');
    closeNotification();
  }
}

// Dans un formulaire
class _MyFormState extends BaseFormState<MyForm> {
  // showSuccess/showError/showWarning/showInfo disponibles directement
}

// Sans State (service, BLoC callback)
NotificationService.showSuccess(context, 'message');
NotificationService.showError(context, 'message');
NotificationService.close();

// Banner inline dans une page
NotificationBanner(
  message: 'Stock critique',
  type:    NotificationType.warning,
  onClose: () => setState(() => _showBanner = false),
)
```

---

## Patterns établis

### BLoC dans les screens
```dart
// Toujours BlocListener + BlocBuilder séparés (jamais BlocConsumer)
BlocListener<MyBloc, MyState>(
  listener: (context, state) {
    if (state is MyError)   showError(state.message);
    if (state is MySuccess) showSuccess('OK');
  },
  child: BlocBuilder<MyBloc, MyState>(
    builder: (context, state) {
      // ── Extraire UNE SEULE FOIS en haut ──
      final items      = state is MyLoaded ? state.items : <MyModel>[];
      final isLoading  = state is MyLoading;
      final isExporting = state is MyExporting;

      return BaseScreenLayout(...);
    },
  ),
);
```

### Formulaires
```dart
// 1. State hérite de BaseFormState
class _MyFormState extends BaseFormState<MyForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<MyBloc, MyState>(
      listener: (context, state) {
        if (state is MySuccess) {
          Navigator.pop(context);
          showSuccess('Enregistré');
        } else if (state is MyError) {
          showError(state.message);
        }
      },
      child: BaseFormDialog(
        title:   'Mon formulaire',
        icon:    FontAwesomeIcons.plus,
        child:   _buildForm(),
        actions: [_buildSubmitButton()],
      ),
    );
  }

  // 2. Bouton dans BlocBuilder (jamais BlocConsumer)
  Widget _buildSubmitButton() {
    return BlocBuilder<MyBloc, MyState>(
      builder: (context, state) {
        final isLoading = state is MyProcessing;
        return FormActionButton(
          label:     isLoading ? 'Traitement...' : 'Enregistrer',
          icon:      FontAwesomeIcons.check,
          variant:   ActionButtonVariant.success,
          isLoading: isLoading,
          onPressed: _submit,
        );
      },
    );
  }

  // 3. submit court et direct
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<MyBloc>().add(MyCreate(...));
  }
}
```

### BaseRequest
```dart
class MyRequest extends BaseRequest<MyModel> {
  MyRequest() : super(table: 'my_table', fromMap: MyModel.fromMap);
  // Ne jamais réimplémenter getAll/getFirst/getLast/exists/count/store/update/delete
  // Ajouter uniquement les méthodes spécifiques au domaine
}
```

### Panneaux collapsibles
```dart
AnimatedSize(
  duration: const Duration(milliseconds: 200),
  curve:    Curves.easeInOut,
  child:    _showPanel ? const MyPanel() : const SizedBox.shrink(),
)
```

### Menu export
```dart
MenuAnchor(
  menuChildren: [
    MenuItemButton(
      leadingIcon: const Icon(FontAwesomeIcons.list, size: 14),
      onPressed:   hasData ? () => context.read<MyBloc>().add(MyExport(items)) : null,
      child:       const Text('Exporter la liste'),
    ),
  ],
  builder: (context, controller, _) => ActionButton(
    label:     isExporting ? 'Export...' : 'Exporter',
    icon:      FontAwesomeIcons.fileExcel,
    size:      ActionButtonSize.small,
    isLoading: isExporting,
    onPressed: () => controller.isOpen ? controller.close() : controller.open(),
  ),
)
```

### Mot de passe à l'édition
```dart
// null dans copyWith conserve la valeur actuelle
final updated = user.copyWith(
  name:     _nameController.text.trim(),
  password: password.isNotEmpty ? Hash.make(password) : null,
);
```

---

## Modèle User
```dart
user.isAdmin      // true si UserRole.admin
user.isCaissier   // true si UserRole.caissier
user.state        // bool — inchangé (ne pas renommer)
user.role         // UserRole enum

UserRole.admin.label    // 'admin'
UserRole.caissier.label // 'caissier'
UserRoleX.fromString('admin') // → UserRole.admin
```

## Règles visuelles des champs `AppFormField`

| État | Fond | Bordure | Largeur | Icône | Label | Glow |
|---|---|---|---|---|---|---|
| idle | `bgElevated` | `border` | 1 | `textMuted` | `textSecondary` | — |
| focused | `bgElevated` | `accent` | 2 | `accent` | `accent` | `accentGlow` |
| error | `dangerSoft` | `danger` | 1 | `danger` | `danger` | — |
| readOnly | `bgSurface` | `borderStrong` | 1 | `textMuted` + 🔒 | `textMuted` | — |
| disabled | `bgBase` | `border` | 1 | `textMuted` | `textMuted` | — |

- `AnimatedDefaultTextStyle` sur le label pour animer la couleur
- `AnimatedSwitcher` sur l'icône pour transition `icon ↔ lock`
- `AnimatedSize` sur le message d'erreur pour apparition douce
- `cursor` : color `accent`, height `16`, width `2`

---

## Fichiers restants à traiter

- `features/credit/view/credit_screen.dart`
- `features/credit/view/components/credit_list_view.dart`
- `features/dashboard/view/dashboard_screen.dart`
- `features/user/views/user_screen.dart`
- `features/user/views/components/user_create_form.dart`
- `features/sale/home/view/sale_screen.dart`
- `cores/components/question_dialog.dart` → remplacer par pattern `_DeleteDialog` inliné
- Login screen

---

## Points d'attention

1. **`AppColors.gradientSecondary`** n'existe pas — utiliser `const Color(0xFF2E5C9A)` ou ajouter `static const Color gradientSecondary = Color(0xFF2E5C9A)` dans `AppColors`
2. **`StatsCard`** : paramètre `trend: String?` remplacé par `isPositive: bool` — mettre à jour les usages (`trend: 'up'` → `isPositive: true`)
3. **`ActionButtonVariant.warning`** ajouté — synchronisé entre `base_screen_layout.dart` et `app_theme.dart`
4. **`BaseFormActions`** et **`FormHelpers`** marqués `@Deprecated` — compiler encore mais migrer vers `actions: [...]` + `NotificationMixin`
5. **`question_dialog.dart`** peut être remplacé par le pattern `_DeleteDialog` inliné dans chaque screen
6. **`NotificationMixin`** est dans `notification_mixin.dart` — ne pas le redéfinir dans `base_form_layout.dart`
7. **`BaseFormState<T>`** est dans `base_form_layout.dart` — à utiliser pour tous les nouveaux formulaires