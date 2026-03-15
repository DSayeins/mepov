import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/customer/view/components/customer_create_form.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION CREDIT FORM
//  Formulaire de vente à crédit
// ─────────────────────────────────────────────

class TransactionCreditForm extends StatefulWidget {
  const TransactionCreditForm({super.key, required this.amount});

  final int amount;

  @override
  State<TransactionCreditForm> createState() => _TransactionCreditFormState();
}

class _TransactionCreditFormState extends State<TransactionCreditForm>
    with NotificationMixin<TransactionCreditForm> {
  final _formKey = GlobalKey<FormState>();
  final _discountController = TextEditingController();
  final _netController = TextEditingController();

  Customer? _selectedCustomer;

  @override
  void initState() {
    super.initState();
    context.read<CustomerBloc>().add(const CustomerInit());
    _netController.text = Convert.intToCurrency(widget.amount);
  }

  @override
  void dispose() {
    _discountController.dispose();
    _netController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CustomerBloc, CustomerState>(
      listener: (context, state) {
        // Après création rapide → rechargement auto de la liste
        if (state is CustomerCreated) {
          context.read<CustomerBloc>().add(const CustomerInit());
        }
      },
      child: BaseFormLayout(
        title: 'Vente à crédit',
        subtitle: 'Finaliser la transaction',
        icon: FontAwesomeIcons.handHoldingDollar,
        width: 500,
        actions: [_buildSubmitButton()],
        child: _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCustomerField(),
          const SizedBox(height: AppSpacing.md),
          _buildBrutField(),
          const SizedBox(height: AppSpacing.md),
          _buildDiscountField(),
          const SizedBox(height: AppSpacing.md),
          _buildNetField(),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────
  //  CHAMP CLIENT
  // ───────────────────────────────────────────

  Widget _buildCustomerField() {
    return FormField<Customer>(
      validator: (_) =>
          _selectedCustomer == null ? AppText.emptyField : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _openCustomerPicker,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: field.hasError
                          ? AppColors.danger
                          : AppColors.border,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: AppSpacing.md),
                    child: Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: Icon(FontAwesomeIcons.user,
                                  size: 13, color: AppColors.accent),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _selectedCustomer == null
                              ? const Text(
                                  'Sélectionner un client…',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 13,
                                      color: AppColors.textMuted),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedCustomer!.fullname,
                                      style: const TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary),
                                    ),
                                    Text(
                                      _selectedCustomer!.phone,
                                      style: const TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 11,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                        ),
                        Icon(
                          FontAwesomeIcons.chevronDown,
                          size: 11,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 11,
                      color: AppColors.danger),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _openCustomerPicker() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (_) => _CustomerPickerDialog(selected: _selectedCustomer),
    );
    if (customer != null) {
      setState(() => _selectedCustomer = customer);
    }
  }

  // ───────────────────────────────────────────
  //  AUTRES CHAMPS
  // ───────────────────────────────────────────

  Widget _buildBrutField() {
    return TextFormField(
      initialValue: Convert.intToCurrency(widget.amount),
      decoration: const InputDecoration(
        labelText: 'Montant brut',
        prefixIcon: Icon(FontAwesomeIcons.sackDollar, size: 16),
        filled: true,
        fillColor: AppColors.bgElevated,
      ),
      readOnly: true,
      enabled: false,
    );
  }

  Widget _buildDiscountField() {
    return TextFormField(
      controller: _discountController,
      decoration: const InputDecoration(
        labelText: 'Réduction',
        prefixIcon: Icon(FontAwesomeIcons.percent, size: 16),
        hintText: '0 CFA',
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      validator: (value) {
        if (value == null || value.isEmpty) return AppText.emptyField;
        if (Convert.currencyToInt(value) > widget.amount) {
          return 'La réduction ne peut pas dépasser le montant brut';
        }
        return null;
      },
      onChanged: (value) {
        if (value.isNotEmpty) {
          final discount = Convert.currencyToInt(value);
          if (discount > widget.amount) {
            showError('La réduction ne peut pas dépasser le montant brut');
            _discountController.text = '0';
            _netController.text = Convert.intToCurrency(widget.amount);
            return;
          }
          final formatted = Convert.intToCurrency(discount);
          if (_discountController.text != formatted) {
            _discountController.value = TextEditingValue(
              text: formatted,
              selection:
                  TextSelection.collapsed(offset: formatted.length - 4),
            );
          }
          _netController.text =
              Convert.intToCurrency(widget.amount - discount);
        } else {
          _netController.text = Convert.intToCurrency(widget.amount);
        }
      },
    );
  }

  Widget _buildNetField() {
    return TextFormField(
      controller: _netController,
      decoration: const InputDecoration(
        labelText: 'Montant net à crédit',
        prefixIcon: Icon(FontAwesomeIcons.coins, size: 16),
        filled: true,
        fillColor: AppColors.bgElevated,
      ),
      readOnly: true,
      enabled: false,
    );
  }

  // ───────────────────────────────────────────
  //  BOUTON SUBMIT
  // ───────────────────────────────────────────

  Widget _buildSubmitButton() {
    return BlocConsumer<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleCompleted) {
          Navigator.pop(context);
          context.read<CartBloc>().add(const CartEmpty());
          context.read<SaleProductBloc>().add(const SaleProductInit());
          showSuccess('Crédit enregistré avec succès');
        } else if (state is SaleError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is SaleProcessing;
        return SizedBox(
          width: double.infinity,
          child: ActionButton(
            label: isLoading ? 'Enregistrement...' : 'Enregistrer le crédit',
            icon: FontAwesomeIcons.check,
            onPressed: () {
              if (isLoading) return;
              _submit();
            },
            variant: ActionButtonVariant.primary,
            isLoading: isLoading,
          ),
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCustomer == null) {
        showError('Veuillez sélectionner un client');
        return;
      }
      final net = Convert.currencyToInt(_netController.text);
      context.read<SaleBloc>().add(
            SaleCreditSale(
                net: net,
                customerId: _selectedCustomer!.id,
                transactionType: 'crédit'),
          );
    }
  }
}

// ─────────────────────────────────────────────
//  CUSTOMER PICKER DIALOG
// ─────────────────────────────────────────────

class _CustomerPickerDialog extends StatefulWidget {
  const _CustomerPickerDialog({this.selected});
  final Customer? selected;

  @override
  State<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<_CustomerPickerDialog> {
  final _searchController = TextEditingController();
  late final CustomerBloc _customerBloc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _customerBloc = context.read<CustomerBloc>();
  }

  @override
  void dispose() {
    _searchController.dispose();
    // Réinitialise la recherche à la fermeture (référence sauvegardée avant unmount)
    _customerBloc.add(const CustomerSearch(''));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: 480,
        height: 540,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                _buildSearch(),
                const Divider(height: 1, color: AppColors.border),
                Expanded(child: _buildList()),
                const Divider(height: 1, color: AppColors.border),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.lg, AppSpacing.md, AppSpacing.lg),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child:
                    Icon(FontAwesomeIcons.users, size: 13, color: AppColors.accent),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const Expanded(
            child: Text(
              'Choisir un client',
              style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(FontAwesomeIcons.xmark,
                size: 13, color: AppColors.textMuted),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.bgElevated,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm)),
              minimumSize: const Size(30, 30),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              const Icon(FontAwesomeIcons.magnifyingGlass,
                  size: 12, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher par nom ou téléphone…',
                    hintStyle: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        color: AppColors.textMuted),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (q) =>
                      context.read<CustomerBloc>().add(CustomerSearch(q)),
                ),
              ),
              if (_searchController.text.isNotEmpty)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      context
                          .read<CustomerBloc>()
                          .add(const CustomerSearch(''));
                      setState(() {});
                    },
                    child: const Icon(FontAwesomeIcons.xmark,
                        size: 11, color: AppColors.textMuted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return BlocBuilder<CustomerBloc, CustomerState>(
      builder: (context, state) {
        if (state is CustomerLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              strokeWidth: 2,
            ),
          );
        }

        final customers = state is CustomerLoaded ? state.customers : <Customer>[];

        if (customers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(FontAwesomeIcons.usersSlash,
                    size: 28, color: AppColors.textMuted),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _searchController.text.isEmpty
                      ? 'Aucun client enregistré'
                      : 'Aucun résultat',
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          itemCount: customers.length,
          separatorBuilder: (_, _) => const SizedBox(height: 2),
          itemBuilder: (_, i) {
            final c = customers[i];
            final isSelected = c.id == widget.selected?.id;
            return _CustomerItem(
              customer: c,
              isSelected: isSelected,
              onTap: () => Navigator.pop(context, c),
            );
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton.icon(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const CustomerCreateForm(),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accent,
              side: BorderSide(color: AppColors.accent.withValues(alpha: 0.4)),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.sm + 2),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              textStyle: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            icon: const Icon(FontAwesomeIcons.userPlus, size: 12),
            label: const Text('Nouveau client'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CUSTOMER ITEM
// ─────────────────────────────────────────────

class _CustomerItem extends StatefulWidget {
  const _CustomerItem({
    required this.customer,
    required this.isSelected,
    required this.onTap,
  });

  final Customer customer;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_CustomerItem> createState() => _CustomerItemState();
}

class _CustomerItemState extends State<_CustomerItem> {
  bool _hovered = false;

  String get _initials {
    final parts = widget.customer.fullname.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return widget.customer.fullname.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.isSelected;
    final bg = selected
        ? AppColors.accent.withValues(alpha: 0.08)
        : _hovered
            ? AppColors.bgHover
            : AppColors.bgSurface;
    final border = selected
        ? AppColors.accent.withValues(alpha: 0.3)
        : AppColors.border;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              // Avatar initiales
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: selected ? 0.2 : 0.1),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: Text(
                      _initials,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent
                            .withValues(alpha: selected ? 1.0 : 0.7),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),

              // Nom + téléphone
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.customer.fullname,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.accent
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      widget.customer.phone,
                      style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 11,
                          color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),

              if (selected)
                const Icon(FontAwesomeIcons.circleCheck,
                    size: 14, color: AppColors.accent),
            ],
          ),
        ),
      ),
    );
  }
}
