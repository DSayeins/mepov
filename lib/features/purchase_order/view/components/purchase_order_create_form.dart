import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/purchase_order.dart';
import 'package:mepov/cores/models/purchase_order_item.dart';
import 'package:mepov/cores/models/supplier.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/supplier_request.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/purchase_order/view/bloc/purchase_order_bloc.dart';

// ─────────────────────────────────────────────
//  PURCHASE ORDER CREATE FORM
// ─────────────────────────────────────────────

class PurchaseOrderCreateForm extends StatefulWidget {
  const PurchaseOrderCreateForm({super.key});

  @override
  State<PurchaseOrderCreateForm> createState() => _PurchaseOrderCreateFormState();
}

class _PurchaseOrderCreateFormState extends State<PurchaseOrderCreateForm>
    with NotificationMixin<PurchaseOrderCreateForm> {
  List<Supplier> _suppliers = [];
  List<Product> _products = [];
  Supplier? _selectedSupplier;
  final _notesController = TextEditingController();
  final _items = <_OrderItemEntry>[];

  @override
  void initState() {
    super.initState();
    _load();
    HardwareKeyboard.instance.addHandler(_handleKeyPress);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyPress);
    _notesController.dispose();
    super.dispose();
  }

  bool _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.pop(context);
      return true;
    }
    return false;
  }

  Future<void> _load() async {
    final suppliers = await SupplierRequest().getAll(order: 'name ASC');
    final products = await ProductRequest().getAll(order: 'name ASC');
    if (mounted) setState(() { _suppliers = suppliers; _products = products; });
  }

  void _addItem() {
    if (_products.isEmpty) return;
    setState(() => _items.add(_OrderItemEntry(product: _products.first)));
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  int get _total => _items.fold<int>(0, (sum, e) => sum + e.totalPrice);

  void _submit() {
    if (_selectedSupplier == null) { showError('Sélectionnez un fournisseur'); return; }
    if (_items.isEmpty) { showError('Ajoutez au moins un article'); return; }
    if (_items.any((e) => e.quantity <= 0)) { showError('Les quantités doivent être supérieures à 0'); return; }

    final order = PurchaseOrder(
      id: 0,
      supplierId: _selectedSupplier!.id,
      supplierName: _selectedSupplier!.name,
      date: DateTime.now(),
      status: PurchaseOrderStatus.pending,
      totalAmount: _total,
      notes: _notesController.text.trim(),
    );
    final items = _items.map((e) => PurchaseOrderItem(
      id: 0,
      purchaseOrderId: 0,
      productId: e.product.id,
      productName: e.product.name,
      quantity: e.quantity,
      unitPrice: e.unitPrice,
    )).toList();

    context.read<PurchaseOrderBloc>().add(PurchaseOrderCreate(order: order, items: items));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PurchaseOrderBloc, PurchaseOrderState>(
      listener: (context, state) {
        if (state is PurchaseOrderCreated) {
          showSuccess('Bon de commande créé');
          Navigator.pop(context);
        } else if (state is PurchaseOrderError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is PurchaseOrderProcessing;
        return BaseFormLayout(
          title: 'Nouveau bon de commande',
          icon: FontAwesomeIcons.fileLines,
          gradientColors: const [Color(0xFF6366F1), Color(0xFF4338CA)],
          width: 620,
          actions: [
            FormActionButton(
              label: isLoading ? 'Création...' : 'Créer le bon de commande',
              icon: FontAwesomeIcons.floppyDisk,
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Sélection fournisseur ────────────
              _SectionTitle('FOURNISSEUR'),
              const SizedBox(height: AppSpacing.sm),
              _suppliers.isEmpty
                  ? _InfoChip('Aucun fournisseur disponible — ajoutez-en un d\'abord')
                  : AppDropdownField<Supplier>(
                      label: 'Fournisseur',
                      icon: FontAwesomeIcons.truck,
                      value: _selectedSupplier,
                      hint: 'Sélectionner un fournisseur',
                      items: _suppliers
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedSupplier = v),
                    ),
              const SizedBox(height: AppSpacing.lg),

              // ── Articles ─────────────────────────
              Row(
                children: [
                  const Expanded(child: _SectionTitle('ARTICLES')),
                  ActionButton(
                    label: 'Ajouter un article',
                    icon: FontAwesomeIcons.plus,
                    size: ActionButtonSize.small,
                    variant: ActionButtonVariant.outlined,
                    onPressed: _products.isEmpty ? () {} : _addItem,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              if (_items.isEmpty)
                _InfoChip('Aucun article ajouté — cliquez sur "Ajouter un article"')
              else
                Column(
                  children: [
                    ..._items.asMap().entries.map((e) => _OrderItemRow(
                      entry: e.value,
                      products: _products,
                      onRemove: () => _removeItem(e.key),
                      onChanged: () => setState(() {}),
                    )),
                    const SizedBox(height: AppSpacing.sm),
                    _TotalRow(total: _total),
                  ],
                ),

              const SizedBox(height: AppSpacing.lg),

              // ── Notes ────────────────────────────
              AppFormField(
                label: 'Notes',
                hint: 'Remarques sur la commande...',
                icon: FontAwesomeIcons.noteSticky,
                controller: _notesController,
                maxLines: 2,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  ORDER ITEM ENTRY (mutable state holder)
// ─────────────────────────────────────────────

class _OrderItemEntry {
  _OrderItemEntry({required this.product}) : unitPrice = product.price;

  Product product;
  int quantity = 1;
  int unitPrice;

  int get totalPrice => quantity * unitPrice;
}

// ─────────────────────────────────────────────
//  ORDER ITEM ROW
// ─────────────────────────────────────────────

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({
    required this.entry,
    required this.products,
    required this.onRemove,
    required this.onChanged,
  });

  final _OrderItemEntry entry;
  final List<Product> products;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Produit
            Expanded(
              flex: 3,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Product>(
                  value: entry.product,
                  isExpanded: true,
                  dropdownColor: AppColors.bgSurface,
                  style: AppTextStyles.body,
                  items: products.map((p) => DropdownMenuItem(value: p, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (p) {
                    if (p != null) {
                      entry.product = p;
                      entry.unitPrice = p.price;
                      onChanged();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Quantité
            SizedBox(
              width: 60,
              child: _NumberInput(
                value: entry.quantity,
                min: 1,
                onChanged: (v) { entry.quantity = v; onChanged(); },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Prix unitaire
            SizedBox(
              width: 100,
              child: _CurrencyInput(
                value: entry.unitPrice,
                onChanged: (v) { entry.unitPrice = v; onChanged(); },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Total ligne
            SizedBox(
              width: 100,
              child: Text(
                Convert.intToCurrency(entry.totalPrice),
                style: AppTextStyles.bodyStrong.copyWith(color: AppColors.accent),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Supprimer
            IconButton(
              onPressed: onRemove,
              icon: const Icon(FontAwesomeIcons.xmark, size: 13, color: AppColors.danger),
              tooltip: 'Retirer',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TOTAL ROW
// ─────────────────────────────────────────────

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.total});
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('Total : ', style: AppTextStyles.bodyStrong),
          Text(Convert.intToCurrency(total), style: AppTextStyles.amountLarge.copyWith(color: AppColors.accent)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HELPERS
// ─────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Sora',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
    );
  }
}

class _NumberInput extends StatefulWidget {
  const _NumberInput({required this.value, required this.min, required this.onChanged});
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        filled: true,
        fillColor: AppColors.bgBase,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
      ),
      onChanged: (v) {
        final n = int.tryParse(v) ?? widget.min;
        widget.onChanged(n < widget.min ? widget.min : n);
      },
    );
  }
}

class _CurrencyInput extends StatefulWidget {
  const _CurrencyInput({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_CurrencyInput> createState() => _CurrencyInputState();
}

class _CurrencyInputState extends State<_CurrencyInput> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.right,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        suffixText: 'F',
        suffixStyle: AppTextStyles.bodySmall,
        filled: true,
        fillColor: AppColors.bgBase,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
      ),
      onChanged: (v) => widget.onChanged(int.tryParse(v) ?? 0),
    );
  }
}
