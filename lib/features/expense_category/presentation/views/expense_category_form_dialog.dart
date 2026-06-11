import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:uuid/uuid.dart';

class ExpenseCategoryFormDialog extends StatefulWidget {
  const ExpenseCategoryFormDialog({super.key, this.category});

  final ExpenseCategory? category;

  static void show(BuildContext context, {ExpenseCategory? category}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ExpenseCategoryBloc>(),
        child: ExpenseCategoryFormDialog(category: category),
      ),
    );
  }

  @override
  State<ExpenseCategoryFormDialog> createState() => _ExpenseCategoryFormDialogState();
}

class _ExpenseCategoryFormDialogState extends State<ExpenseCategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_isEdit) {
      context.read<ExpenseCategoryBloc>().add(
        UpdateExpenseCategoryRequested(
          widget.category!.copyWith(name: _name.text.trim()),
        ),
      );
    } else {
      context.read<ExpenseCategoryBloc>().add(
        CreateExpenseCategoryRequested(
          ExpenseCategory(
            id: Uuid().v4(),
            name: _name.text.trim(),
            createdAt: DateTime.now(),
          ),
        ),
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 400,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEdit ? AppTexts.expenseCategoryEdit : AppTexts.expenseCategoryNew,
                  style: AppTextStyles.h2,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppFormField(
                  controller: _name,
                  label: AppTexts.expenseCategoryName,
                  hint: 'Ex : Transport',
                  autofocus: true,
                  validator: (v) => v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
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
