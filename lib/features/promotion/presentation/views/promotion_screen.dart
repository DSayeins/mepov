import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_list_tile.dart';
import 'package:mepov/cores/widgets/app_pressable.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/presentation/bloc/promotion_bloc.dart';

class PromotionScreen extends StatelessWidget {
  const PromotionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PromotionBloc>()..add(const LoadPromotionsRequested()),
      child: BlocListener<PromotionBloc, PromotionState>(
        listenWhen: (_, s) => s is PromotionFailure,
        listener: (context, state) {
          if (state is PromotionFailure) {
            context.showSnackBar(state.message, type: SnackBarType.error);
          }
        },
        child: const _PromotionContent(),
      ),
    );
  }
}

class _PromotionContent extends StatelessWidget {
  const _PromotionContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(AppTexts.promotionTitle, style: AppTextStyles.h1),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _PromotionFormDialog.show(context),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text(AppTexts.promotionAdd),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Expanded(child: _PromotionList()),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  LIST
// ─────────────────────────────────────────────

class _PromotionList extends StatefulWidget {
  @override
  State<_PromotionList> createState() => _PromotionListState();
}

class _PromotionListState extends State<_PromotionList> {
  // Dernière liste chargée : reste affichée si une création ou une suppression échoue.
  List<Promotion>? _lastPromotions;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PromotionBloc, PromotionState>(
      builder: (context, state) {
        if (state is PromotionLoading || state is PromotionInitial) {
          return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
        }

        if (state is PromotionLoaded) _lastPromotions = state.promotions;
        if (state is PromotionFailure && _lastPromotions == null) {
          return AppErrorState(
            message: state.message,
            onRetry: () => context.read<PromotionBloc>().add(const LoadPromotionsRequested()),
          );
        }

        final promotions = _lastPromotions ?? <Promotion>[];

        if (promotions.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_offer_outlined, size: 48, color: AppColors.textMuted.withValues(alpha: 0.4)),
                const SizedBox(height: AppSpacing.md),
                Text(AppTexts.promotionEmpty, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.xs),
                Text(AppTexts.promotionEmptySubtitle, style: AppTextStyles.bodySm),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: () => _PromotionFormDialog.show(context),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(AppTexts.promotionAdd),
                ),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: ListView.separated(
              itemCount: promotions.length,
              separatorBuilder: (context, i) => const Divider(height: 1, color: AppColors.border),
              itemBuilder: (_, i) => _PromotionRow(promotion: promotions[i]),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  ROW
// ─────────────────────────────────────────────

class _PromotionRow extends StatelessWidget {
  const _PromotionRow({required this.promotion});

  final Promotion promotion;

  String _buildProductLabel() {
    final names = promotion.productNames;
    if (names.isEmpty) return '—';
    if (names.length == 1) return names.first;
    if (names.length == 2) return '${names[0]}, ${names[1]}';
    return '${names[0]}, ${names[1]} +${names.length - 2}';
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor;
    final String statusLabel;
    final IconData statusIcon;

    if (promotion.isActive) {
      statusColor = AppColors.success;
      statusLabel = AppTexts.promotionStatusActive;
      statusIcon  = Icons.check_circle_outline_rounded;
    } else if (promotion.isUpcoming) {
      statusColor = AppColors.accent;
      statusLabel = AppTexts.promotionStatusUpcoming;
      statusIcon  = Icons.schedule_rounded;
    } else {
      statusColor = AppColors.textMuted;
      statusLabel = AppTexts.promotionStatusExpired;
      statusIcon  = Icons.cancel_outlined;
    }

    final discountLabel = promotion.type == DiscountType.percentage
        ? '−${promotion.value} %'
        : '−${promotion.value}';

    final fmt = DateFormat('dd/MM/yyyy');

    return AppListTile(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(statusIcon, size: 18, color: statusColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_buildProductLabel(), style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 11, color: AppColors.textMuted),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${fmt.format(promotion.startDate)} → ${fmt.format(promotion.endDate)}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(discountLabel, style: AppTextStyles.captionMedium.copyWith(color: AppColors.accent)),
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 90,
            child: Align(
              alignment: Alignment.centerRight,
              child: _StatusBadge(label: statusLabel, color: statusColor),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: AppColors.danger,
            tooltip: AppTexts.delete,
            onPressed: () => showConfirmDialog(
              context: context,
              title: AppTexts.delete,
              message: AppTexts.promotionDeleteConfirm,
              confirmLabel: AppTexts.delete,
              isDanger: true,
              onConfirm: () => context.read<PromotionBloc>().add(DeletePromotionRequested(promotion.id)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: color)),
    );
  }
}

// ─────────────────────────────────────────────
//  FORM DIALOG
// ─────────────────────────────────────────────

class _PromotionFormDialog extends StatefulWidget {
  const _PromotionFormDialog._();

  static void show(BuildContext context) {
    final promotionBloc = context.read<PromotionBloc>();
    final productBloc   = context.read<ProductBloc>();
    if (productBloc.state is! ProductLoaded) {
      productBloc.add(const LoadProductsRequested());
    }
    showFormDialog<void>(
      context: context,
      builder: (dialogCtx) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: promotionBloc),
          BlocProvider.value(value: productBloc),
        ],
        child: const _PromotionFormDialog._(),
      ),
    );
  }

  @override
  State<_PromotionFormDialog> createState() => _PromotionFormDialogState();
}

class _PromotionFormDialogState extends State<_PromotionFormDialog> {
  final _formKey   = GlobalKey<FormState>();
  final _valueCtrl = TextEditingController();

  List<Product> _selectedProducts = [];
  DiscountType  _type = DiscountType.percentage;
  DateTime?     _startDate;
  DateTime?     _endDate;

  @override
  void dispose() {
    _valueCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<PromotionBloc>().add(
      CreatePromotionRequested(
        productIds:   _selectedProducts.map((p) => p.id).toList(),
        productNames: _selectedProducts.map((p) => p.name).toList(),
        type:         _type,
        value:        int.parse(_valueCtrl.text.trim()),
        startDate:    _startDate!,
        endDate:      _endDate!,
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now    = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? (_startDate ?? now) : (_endDate ?? _startDate ?? now),
      firstDate:   now.subtract(const Duration(days: 365)),
      lastDate:    now.add(const Duration(days: 365 * 3)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(_startDate!)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy');

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: SizedBox(
        width: 440,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTexts.promotionAdd, style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.xl),

                // Produits
                Text(AppTexts.promotionProductLabel, style: AppTextStyles.inputLabel),
                const SizedBox(height: AppSpacing.xs),
                _ProductMultiSelectField(
                  selected: _selectedProducts,
                  onChanged: (products) => setState(() => _selectedProducts = products),
                ),
                const SizedBox(height: AppSpacing.md),

                // Type de remise
                Text(AppTexts.promotionTypeLabel, style: AppTextStyles.inputLabel),
                const SizedBox(height: AppSpacing.xs),
                SegmentedButton<DiscountType>(
                  segments: const [
                    ButtonSegment(value: DiscountType.percentage, label: Text(AppTexts.promotionTypePercentage)),
                    ButtonSegment(value: DiscountType.fixed,      label: Text(AppTexts.promotionTypeFixed)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                  style: ButtonStyle(
                    // Remplace le style ambiant, police comprise.
                    textStyle: WidgetStatePropertyAll(
                      AppTextStyles.bodySm.copyWith(fontFamily: AppTextStyles.fontFamily),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Valeur
                AppFormField(
                  controller: _valueCtrl,
                  label: AppTexts.promotionValueLabel,
                  hint: _type == DiscountType.percentage ? AppTexts.promotionValueHintPct : AppTexts.promotionValueHintFixed,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n <= 0) return AppTexts.emptyField;
                    if (_type == DiscountType.percentage && n > 100) return AppTexts.promotionPercentageMax;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Dates
                Row(
                  children: [
                    Expanded(child: _DateField(
                      label:     AppTexts.promotionStartDateLabel,
                      value:     _startDate != null ? fmt.format(_startDate!) : null,
                      onTap:     () => _pickDate(isStart: true),
                      validator: (_) => _startDate == null ? AppTexts.emptyField : null,
                    )),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: _DateField(
                      label:     AppTexts.promotionEndDateLabel,
                      value:     _endDate != null ? fmt.format(_endDate!) : null,
                      onTap:     () => _pickDate(isStart: false),
                      validator: (_) => _endDate == null ? AppTexts.emptyField : null,
                    )),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(AppTexts.cancel),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(onPressed: _submit, child: const Text(AppTexts.add)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MULTI-SELECT FIELD
// ─────────────────────────────────────────────

class _ProductMultiSelectField extends StatelessWidget {
  const _ProductMultiSelectField({required this.selected, required this.onChanged});

  final List<Product>              selected;
  final ValueChanged<List<Product>> onChanged;

  String get _displayText {
    if (selected.isEmpty) return '';
    if (selected.length == 1) return selected.first.name;
    return '${selected.length} produits sélectionnés';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        final products = state is ProductLoaded ? state.products : <Product>[];
        return FormField<List<Product>>(
          initialValue: selected,
          validator: (_) => selected.isEmpty ? AppTexts.emptyField : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPressable(
                autofocus: true,
                onTap: () async {
                  final result = await showDialog<List<Product>>(
                    context: context,
                    builder: (_) => _ProductMultiPickerDialog(
                      products: products,
                      selected: selected,
                    ),
                  );
                  if (result != null) {
                    onChanged(result);
                    field.didChange(result);
                  }
                },
                builder: (focused) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: AppRadius.small,
                    border: Border.all(
                      color: focused
                          ? AppColors.accent
                          : field.hasError
                          ? AppColors.danger
                          : AppColors.border,
                      width: field.hasError ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _displayText.isEmpty ? AppTexts.transferSelectProduct : _displayText,
                          style: _displayText.isEmpty
                              ? AppTextStyles.inputHint
                              : AppTextStyles.input,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.xs),
                  child: Text(field.errorText!, style: AppTextStyles.captionMedium.copyWith(color: AppColors.danger)),
                ),
              if (state is ProductFailure)
                AppFieldLoadError(
                  message: state.message,
                  onRetry: () => context.read<ProductBloc>().add(const LoadProductsRequested()),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  MULTI-SELECT PICKER DIALOG
// ─────────────────────────────────────────────

class _ProductMultiPickerDialog extends StatefulWidget {
  const _ProductMultiPickerDialog({required this.products, required this.selected});
  final List<Product> products;
  final List<Product> selected;
  @override
  State<_ProductMultiPickerDialog> createState() => _ProductMultiPickerDialogState();
}

class _ProductMultiPickerDialogState extends State<_ProductMultiPickerDialog> {
  late List<Product> _filtered;
  late Set<String>   _selectedIds;

  @override
  void initState() {
    super.initState();
    _filtered     = widget.products;
    _selectedIds  = widget.selected.map((p) => p.id).toSet();
  }

  void _onSearch(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.products
          : widget.products.where((p) => p.name.toLowerCase().contains(q)).toList();
    });
  }

  void _confirm() {
    final result = widget.products.where((p) => _selectedIds.contains(p.id)).toList();
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: SizedBox(
        width: 420,
        height: 500,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTexts.promotionProductLabel, style: AppTextStyles.h2),
                  const SizedBox(height: AppSpacing.md),
                  AppSearchField(width: null, autofocus: true, onChanged: _onSearch),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _filtered.isEmpty
                  ? Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)))
                  : ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final p       = _filtered[i];
                        final checked = _selectedIds.contains(p.id);
                        return CheckboxListTile(
                          value: checked,
                          activeColor: AppColors.accent,
                          title: Text(p.name, style: AppTextStyles.bodyMedium),
                          subtitle: Text(AppTexts.promotionProductStock(p.quantity), style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                          onChanged: (_) => setState(() {
                            if (checked) {
                              _selectedIds.remove(p.id);
                            } else {
                              _selectedIds.add(p.id);
                            }
                          }),
                        );
                      },
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_selectedIds.length} sélectionné(s)',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                  ),
                  Row(
                    children: [
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton(onPressed: _confirm, child: const Text(AppTexts.confirm)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DATE FIELD
// ─────────────────────────────────────────────

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onTap, this.validator});

  final String   label;
  final String?  value;
  final VoidCallback onTap;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: label,
          child: TextFormField(
            readOnly: true,
            controller: TextEditingController(text: value ?? ''),
            style: AppTextStyles.input,
            validator: validator,
            decoration: InputDecoration(
              hintText: 'jj/mm/aaaa',
              hintStyle: AppTextStyles.inputHint,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textMuted),
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              border: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
              errorBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.danger)),
              focusedErrorBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.danger, width: 1.5)),
              filled: true,
              fillColor: AppColors.bgSurface,
            ),
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}
