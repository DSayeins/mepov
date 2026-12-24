import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';

/// Envoi de la clôture : montant compté, motif et commentaire (nuls si l'écart est nul).
typedef ClosureSubmitCallback = void Function({required int counted, ClosureReason? reason, String? comment});

// ─────────────────────────────────────────────
//  CLOSURE FORM
// ─────────────────────────────────────────────

/// Saisie des espèces comptées, écart en direct avec [expected], motif et commentaire si l'écart est non nul.
class ClosureForm extends StatefulWidget {
  const ClosureForm({super.key, required this.expected, required this.onSubmit, this.submitting = false});

  /// Espèces attendues dans le tiroir.
  final int expected;
  final ClosureSubmitCallback onSubmit;

  /// Vrai pendant l'enregistrement : la validation est désactivée.
  final bool submitting;

  @override
  State<ClosureForm> createState() => _ClosureFormState();
}

class _ClosureFormState extends State<ClosureForm> {
  final _countedCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  ClosureReason? _reason;

  @override
  void initState() {
    super.initState();
    _countedCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _countedCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  int? get _counted => int.tryParse(_countedCtrl.text.replaceAll(RegExp(r'\D'), ''));

  /// Demande confirmation (action définitive) puis envoie la clôture.
  void _confirm() {
    final counted = _counted;
    if (counted == null || widget.submitting) return;
    final hasGap = counted != widget.expected;
    final comment = _commentCtrl.text.trim();
    showConfirmDialog(
      context: context,
      title: AppTexts.closureSubmit,
      message: AppTexts.closureConfirmMessage,
      onConfirm: () => widget.onSubmit(
        counted: counted,
        reason: hasGap ? _reason : null,
        comment: hasGap && comment.isNotEmpty ? comment : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final counted = _counted;
    final gap = counted == null ? null : counted - widget.expected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          key: const Key('closure-counted'),
          controller: _countedCtrl,
          label: AppTexts.closureCounted,
          hint: AppTexts.closureCountedHint,
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          enabled: !widget.submitting,
          autofocus: true,
          onSubmitted: (_) => _confirm(),
        ),
        if (gap != null) ...[const SizedBox(height: AppSpacing.md), _GapRow(gap: gap)],
        if (gap != null && gap != 0) ...[
          const SizedBox(height: AppSpacing.lg),
          _buildReason(),
          const SizedBox(height: AppSpacing.lg),
          AppFormField(
            key: const Key('closure-comment'),
            controller: _commentCtrl,
            label: AppTexts.closureComment,
            hint: AppTexts.closureCommentHint,
            enabled: !widget.submitting,
            maxLines: 2,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: counted == null || widget.submitting ? null : _confirm,
            icon: widget.submitting
                ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.lock_outline_rounded, size: 18),
            label: const Text(AppTexts.closureSubmit),
          ),
        ),
      ],
    );
  }

  /// Motif facultatif : « Aucun motif » remet la valeur à nul.
  Widget _buildReason() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.closureReason, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: AppTexts.closureReason,
          child: DropdownButtonFormField<ClosureReason?>(
            key: const Key('closure-reason'),
            initialValue: _reason,
            isExpanded: true,
            items: [
              DropdownMenuItem<ClosureReason?>(child: Text(AppTexts.closureReasonHint, style: AppTextStyles.inputHint)),
              for (final reason in ClosureReason.values)
                DropdownMenuItem<ClosureReason?>(
                  value: reason,
                  child: Text(reason.label, style: AppTextStyles.input),
                ),
            ],
            onChanged: widget.submitting ? null : (reason) => setState(() => _reason = reason),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  GAP ROW
// ─────────────────────────────────────────────

/// Écart compté − attendu, signé ; rouge s'il est non nul.
class _GapRow extends StatelessWidget {
  const _GapRow({required this.gap});

  final int gap;

  @override
  Widget build(BuildContext context) {
    final color = gap == 0 ? AppColors.success : AppColors.danger;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gap == 0 ? AppColors.successSoft : AppColors.dangerSoft,
        borderRadius: AppRadius.small,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(AppTexts.closureGap, style: AppTextStyles.bodyMedium.copyWith(color: color)),
            ),
            Text(
              key: const Key('closure-gap'),
              Convert.signedNumberToDisplay(gap),
              style: AppTextStyles.amount.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
