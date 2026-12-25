part of 'expense_screen.dart';

class _ExpenseFormDialog extends StatefulWidget {
  const _ExpenseFormDialog({this.expense});

  final Expense? expense;

  static void show(BuildContext context, {Expense? expense}) {
    showFormDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<ExpenseBloc>()),
          BlocProvider.value(value: context.read<ExpenseCategoryBloc>()),
        ],
        child: _ExpenseFormDialog(expense: expense),
      ),
    );
  }

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _amount;
  final _categoryFocus = FocusNode();
  ExpenseCategory? _selectedCategory;
  late PaymentMethod _method = widget.expense?.paymentMethod ?? PaymentMethod.cash;

  bool get _isEdit => widget.expense != null;

  static String _formatAmount(int amount) {
    final digits = '$amount';
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  void initState() {
    super.initState();
    _description = TextEditingController(text: widget.expense?.description);
    _amount = TextEditingController(text: widget.expense != null ? _formatAmount(widget.expense!.amount) : null);
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _categoryFocus.dispose();
    super.dispose();
  }

  int _parseAmount() {
    final digits = _amount.text.replaceAll(RegExp(r'\D'), '');
    return int.tryParse(digits) ?? 0;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final expense = Expense(
      id: Uuid().v4(),
      amount: _parseAmount(),
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
      category: _selectedCategory!.name,
      createdAt: DateTime.now(),
      paymentMethod: _method,
    );

    if (_isEdit) {
      context.read<ExpenseBloc>().add(
        UpdateExpenseRequested(
          widget.expense!.copyWith(
            description: expense.description,
            category: expense.category,
            amount: expense.amount,
            paymentMethod: expense.paymentMethod,
          ),
        ),
      );
      Navigator.of(context).pop();
    } else {
      context.read<ExpenseBloc>().add(CreateExpenseRequested(expense));

      _description.clear();
      _amount.clear();
      // Saisie en série : prêt pour la dépense suivante (la catégorie choisie est gardée).
      _categoryFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 460,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isEdit ? AppTexts.expenseEdit : AppTexts.expenseNew, style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.xxl),
                _CategoryDropdown(
                  initialCategoryName: widget.expense?.category,
                  focusNode: _categoryFocus,
                  onChanged: (c) => setState(() => _selectedCategory = c),
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  controller: _description,
                  label: AppTexts.expenseDescription,
                  hint: 'Ex : Achat fournitures',
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  controller: _amount,
                  label: AppTexts.expenseAmount,
                  hint: 'Ex : 5 000',
                  keyboardType: TextInputType.number,
                  inputFormatters: [CurrencyInputFormatter()],
                  validator: (v) => _parseAmount() <= 0 ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.md),
                _PaymentMethodDropdown(value: _method, onChanged: (m) => setState(() => _method = m)),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: _selectedCategory != null ? _submit : null,
                      child: Text(_isEdit ? AppTexts.save : AppTexts.add),
                    ),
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
//  CATEGORY DROPDOWN
// ─────────────────────────────────────────────

class _CategoryDropdown extends StatefulWidget {
  const _CategoryDropdown({required this.onChanged, required this.focusNode, this.initialCategoryName});

  final String? initialCategoryName;
  final ValueChanged<ExpenseCategory?> onChanged;
  final FocusNode focusNode;

  @override
  State<_CategoryDropdown> createState() => _CategoryDropdownState();
}

class _CategoryDropdownState extends State<_CategoryDropdown> {
  ExpenseCategory? _value;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
      builder: (context, state) {
        final categories = state is ExpenseCategoryLoaded ? state.categories : <ExpenseCategory>[];

        if (_value == null && widget.initialCategoryName != null) {
          _value = categories.where((c) => c.name == widget.initialCategoryName).firstOrNull;
          if (_value != null) WidgetsBinding.instance.addPostFrameCallback((_) => widget.onChanged(_value));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.expenseCategory, style: AppTextStyles.inputLabel),
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              label: AppTexts.expenseCategory,
              child: DropdownButtonFormField<ExpenseCategory>(
                initialValue: _value,
                autofocus: true,
                focusNode: widget.focusNode,
                hint: Text(AppTexts.expenseCategorySelectHint, style: AppTextStyles.inputHint),
                isExpanded: true,
                validator: (v) => v == null ? AppTexts.emptyField : null,
                items: categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name, style: AppTextStyles.input),
                      ),
                    )
                    .toList(),
                onChanged: (c) {
                  setState(() => _value = c);
                  widget.onChanged(c);
                },
                decoration: _dropdownDecoration(),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  PAYMENT METHOD DROPDOWN
// ─────────────────────────────────────────────

class _PaymentMethodDropdown extends StatelessWidget {
  const _PaymentMethodDropdown({required this.value, required this.onChanged});

  final PaymentMethod value;
  final ValueChanged<PaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.expensePaymentMethod, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: AppTexts.expensePaymentMethod,
          child: DropdownButtonFormField<PaymentMethod>(
            initialValue: value,
            isExpanded: true,
            items: PaymentMethod.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.label, style: AppTextStyles.input)))
                .toList(),
            onChanged: (m) {
              if (m != null) onChanged(m);
            },
            decoration: _dropdownDecoration(),
          ),
        ),
      ],
    );
  }
}

InputDecoration _dropdownDecoration() => InputDecoration(
  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
  border: OutlineInputBorder(
    borderRadius: AppRadius.small,
    borderSide: const BorderSide(color: AppColors.border),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: AppRadius.small,
    borderSide: const BorderSide(color: AppColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: AppRadius.small,
    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: AppRadius.small,
    borderSide: const BorderSide(color: AppColors.danger),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: AppRadius.small,
    borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
  ),
  filled: true,
  fillColor: AppColors.bgSurface,
);
