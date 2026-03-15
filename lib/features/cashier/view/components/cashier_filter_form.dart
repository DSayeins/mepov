import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER FILTER FORM — Modern Design
// ─────────────────────────────────────────────

class CashierFilterForm extends StatefulWidget {
  const CashierFilterForm({super.key});

  @override
  State<CashierFilterForm> createState() => _CashierFilterFormState();
}

class _CashierFilterFormState extends State<CashierFilterForm> {
  final _formKey = GlobalKey<FormState>();
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Row(
        children: [
          Expanded(child: _buildDateField(_startController, 'Début', Icons.calendar_today)),
          const SizedBox(width: AppSpacing.lg),
          Expanded(child: _buildDateField(_endController, 'Fin', Icons.calendar_month)),
          const SizedBox(width: AppSpacing.lg),
          _buildFilterButton(),
        ],
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller, String label, IconData icon) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(fontFamily: 'Sora', fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label == 'Début' ? AppTexts.cashierFilterStart : AppTexts.cashierFilterEnd,
        labelStyle: const TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 18),
        filled: true,
        fillColor: AppColors.bgElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      ),
      onTap: () async => await _pickDate(controller),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppTexts.emptyField;
        }
        return null;
      },
    );
  }

  Widget _buildFilterButton() {
    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: _applyFilter,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        icon: const Icon(FontAwesomeIcons.filter, size: 14),
        label: const Text(AppTexts.cashierFilterApply),
      ),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accent,
              surface: AppColors.bgSurface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      controller.text = Convert.dateToString(date);
    }
  }

  void _applyFilter() {
    if (_formKey.currentState!.validate()) {
      final start = Convert.stringToDate(_startController.text, format: 'y/MM/dd');
      final end = Convert.stringToDate(_endController.text, format: 'y/MM/dd');

      context.read<CashierBloc>().add(CashierFilter(start: start, end: end));
    }
  }
}
