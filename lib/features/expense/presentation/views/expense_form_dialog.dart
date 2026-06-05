part of 'expense_screen.dart';

class _ExpenseFormDialog extends StatefulWidget {
  const _ExpenseFormDialog({this.expense});

  final Expense? expense;

  static void show(BuildContext context, {Expense? expense}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ExpenseBloc>(),
        child: _ExpenseFormDialog(expense: expense),
      ),
    );
  }

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  final _formKey     = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _amount;
  late final TextEditingController _date;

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
    _category    = TextEditingController(text: widget.expense?.category);
    _amount      = TextEditingController(
      text: widget.expense != null ? _formatAmount(widget.expense!.amount) : null,
    );
    _date = TextEditingController(
      text: widget.expense != null
          ? DateFormat('dd/MM/yyyy', 'fr_FR').format(widget.expense!.date)
          : DateFormat('dd/MM/yyyy', 'fr_FR').format(DateTime.now()),
    );
  }

  @override
  void dispose() {
    _description.dispose();
    _category.dispose();
    _amount.dispose();
    _date.dispose();
    super.dispose();
  }

  int _parseAmount() {
    final digits = _amount.text.replaceAll(RegExp(r'\D'), '');
    return int.tryParse(digits) ?? 0;
  }

  DateTime _parseDate() {
    try {
      final parts = _date.text.split('/');
      return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
    } catch (_) {
      return DateTime.now();
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final dto = ExpenseDto(
      id:          widget.expense?.id,
      amount:      _parseAmount(),
      description: _description.text.trim(),
      category:    _category.text.trim(),
      date:        _parseDate(),
    );

    if (_isEdit) {
      context.read<ExpenseBloc>().add(UpdateExpenseRequested(widget.expense!.id, dto));
    } else {
      context.read<ExpenseBloc>().add(CreateExpenseRequested(dto));
    }

    Navigator.of(context).pop();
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
                Text(
                  _isEdit ? AppTexts.expenseEdit : AppTexts.expenseNew,
                  style: AppTextStyles.h2,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppFormField(
                  controller: _description,
                  label: AppTexts.expenseDescription,
                  hint: 'Ex : Achat fournitures',
                  autofocus: true,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  controller: _category,
                  label: AppTexts.expenseCategory,
                  hint: 'Ex : Transport',
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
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
                AppFormField(
                  controller: _date,
                  label: AppTexts.expenseDate,
                  hint: 'jj/mm/aaaa',
                  keyboardType: TextInputType.number,
                  inputFormatters: [DateInputFormatter()],
                  validator: (v) =>
                      v == null || v.trim().length != 10 ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(AppTexts.cancel),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: _submit,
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
