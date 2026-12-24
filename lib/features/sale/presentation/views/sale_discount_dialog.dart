import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';

/// Saisie d'une remise en montant ou en pourcentage de [base] ; [onConfirm] reçoit toujours un montant,
/// plafonné à [base].
void showSaleDiscountDialog({
  required BuildContext context,
  required String title,
  required int base,
  required int current,
  required ValueChanged<int> onConfirm,
}) {
  showFormDialog<void>(
    context: context,
    builder: (_) => SaleDiscountDialog(title: title, base: base, current: current, onConfirm: onConfirm),
  );
}

class SaleDiscountDialog extends StatefulWidget {
  const SaleDiscountDialog({
    super.key,
    required this.title,
    required this.base,
    required this.current,
    required this.onConfirm,
  });

  final String title;
  final int base;
  final int current;
  final ValueChanged<int> onConfirm;

  @override
  State<SaleDiscountDialog> createState() => _SaleDiscountDialogState();
}

class _SaleDiscountDialogState extends State<SaleDiscountDialog> {
  late final _ctrl = TextEditingController(text: widget.current > 0 ? '${widget.current}' : '');
  bool _percent = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(_ctrl.text) ?? 0;

  /// Montant de la remise, plafonné à la base.
  int get _amount {
    final amount = _percent ? (widget.base * _value / 100).round() : _value;
    return amount > widget.base ? widget.base : amount;
  }

  void _setPercent(bool percent) {
    setState(() {
      _percent = percent;
      _ctrl.clear();
    });
  }

  void _confirm() {
    widget.onConfirm(_amount);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text(widget.title, style: AppTextStyles.h2),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text(AppTexts.currency)),
                ButtonSegment(value: true, label: Text(AppTexts.percent)),
              ],
              selected: {_percent},
              showSelectedIcon: false,
              onSelectionChanged: (s) => _setPercent(s.single),
            ),
            const SizedBox(height: 12),
            Semantics(
              label: widget.title,
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTextStyles.amount,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _confirm(),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: AppTextStyles.amount.copyWith(color: AppColors.textMuted),
                  suffixText: _percent ? AppTexts.percent : AppTexts.currency,
                  suffixStyle: AppTextStyles.bodySm,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                ),
              ),
            ),
            if (_percent && _ctrl.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                AppTexts.saleDiscountPercentOf('$_value', Convert.numberToDisplay(_amount)),
                style: AppTextStyles.bodySm,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        FilledButton(onPressed: _confirm, child: const Text(AppTexts.confirm)),
      ],
    );
  }
}
