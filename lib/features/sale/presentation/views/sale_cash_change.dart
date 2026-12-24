import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Montant reçu en espèces et monnaie à rendre sur [total]. Indicatif : rien n'est enregistré.
class SaleCashChange extends StatefulWidget {
  const SaleCashChange({super.key, required this.total});

  final int total;

  @override
  State<SaleCashChange> createState() => _SaleCashChangeState();
}

class _SaleCashChangeState extends State<SaleCashChange> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int? get _received => int.tryParse(_ctrl.text.replaceAll(RegExp(r'\D'), ''));

  @override
  Widget build(BuildContext context) {
    final received = _received;
    final difference = received == null ? null : received - widget.total;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 38,
            child: Semantics(
              // Champ vide : l'indication, identique, est déjà lue.
              label: _ctrl.text.isEmpty ? null : AppTexts.saleCashReceived,
              child: TextField(
                controller: _ctrl,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                style: AppTextStyles.inputMono,
                decoration: InputDecoration(
                  hintText: AppTexts.saleCashReceived,
                  hintStyle: AppTextStyles.inputHint,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
                    borderSide: const BorderSide(color: AppColors.success, width: 1.5),
                  ),
                  filled: true,
                  fillColor: AppColors.bgSurface,
                ),
              ),
            ),
          ),
        ),
        if (difference != null) ...[
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                difference >= 0 ? AppTexts.saleChangeDue : AppTexts.saleAmountMissing,
                style: AppTextStyles.inputLabel,
              ),
              Text(
                Convert.numberToDisplay(difference.abs()),
                style: AppTextStyles.amount.copyWith(
                  color: difference >= 0 ? AppColors.success : AppColors.danger,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
