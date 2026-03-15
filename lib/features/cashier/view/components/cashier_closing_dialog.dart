import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER CLOSING DIALOG
//  Clôture de caisse : affiche le solde théorique,
//  demande le comptage physique et affiche l'écart.
// ─────────────────────────────────────────────

class CashierClosingDialog extends StatefulWidget {
  const CashierClosingDialog({super.key, required this.cashier});

  final Cashier cashier;

  @override
  State<CashierClosingDialog> createState() => _CashierClosingDialogState();
}

class _CashierClosingDialogState extends State<CashierClosingDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  int _physicalCount = 0;

  Cashier get _cashier => widget.cashier;

  int get _gap => _physicalCount - _cashier.theoreticalBalance;
  bool get _hasInput => _controller.text.trim().isNotEmpty;

  void _onAmountChanged(String v) {
    setState(() => _physicalCount = int.tryParse(v) ?? 0);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    context.read<CashierBloc>().add(
      CashierCloseCashier(cashierId: _cashier.id, physicalCount: _physicalCount),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CashierBloc, CashierState>(
      listener: (context, state) {
        if (state is CashierClosed) {
          Navigator.pop(context);
        }
        if (state is CashierError) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.danger),
          );
        }
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── En-tête ──────────────────────
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.warningSoft,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(AppSpacing.sm),
                            child: Icon(FontAwesomeIcons.lock, size: 13, color: AppColors.warning),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Clôture de caisse', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15)),
                              Text(
                                'Caisse ${_cashier.number} — ${Convert.dateToString(_cashier.date)}',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _loading ? null : () => Navigator.pop(context),
                          icon: const Icon(FontAwesomeIcons.xmark, size: 13, color: AppColors.textMuted),
                          style: IconButton.styleFrom(minimumSize: const Size(32, 32)),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Solde théorique ──────────────
                    _BalanceSummary(cashier: _cashier),

                    const SizedBox(height: AppSpacing.lg),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Comptage physique ────────────
                    Text('Comptage physique', style: AppTextStyles.bodyStrong),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _controller,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 20),
                      textAlign: TextAlign.center,
                      onChanged: _onAmountChanged,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: AppTextStyles.bodyStrong.copyWith(
                          fontSize: 20,
                          color: AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: AppColors.bgBase,
                        suffixText: 'FCFA',
                        suffixStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.danger),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Veuillez saisir le montant compté';
                        return null;
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),

                    // ── Écart calculé ────────────────
                    if (_hasInput) ...[
                      const SizedBox(height: AppSpacing.md),
                      _GapDisplay(gap: _gap),
                    ],

                    const SizedBox(height: AppSpacing.xl),

                    // ── Actions ──────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _loading ? null : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                            ),
                            child: Text('Annuler', style: AppTextStyles.body),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: _loading ? null : _submit,
                            icon: _loading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(FontAwesomeIcons.lockOpen, size: 13),
                            label: Text(_loading ? 'Clôture en cours...' : 'Clôturer la caisse'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.warning,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BALANCE SUMMARY — récapitulatif théorique
// ─────────────────────────────────────────────

class _BalanceSummary extends StatelessWidget {
  const _BalanceSummary({required this.cashier});
  final Cashier cashier;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgBase,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            _Row(label: 'Fond d\'ouverture', amount: cashier.openingBalance, color: AppColors.textSecondary),
            _Row(label: '+ Encaissements', amount: cashier.payment, color: AppColors.success),
            _Row(label: '- Dépenses', amount: cashier.expense, color: AppColors.danger),
            _Row(label: '- Remboursements', amount: cashier.refund, color: AppColors.danger),
            const Divider(color: AppColors.border, height: 16),
            _Row(
              label: 'Solde théorique',
              amount: cashier.theoreticalBalance,
              color: AppColors.accent,
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.amount, required this.color, this.isBold = false});

  final String label;
  final int amount;
  final Color color;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? AppTextStyles.bodyStrong.copyWith(fontSize: 13, color: color)
        : AppTextStyles.body.copyWith(fontSize: 12, color: AppColors.textSecondary);
    final amountStyle = isBold
        ? AppTextStyles.bodyStrong.copyWith(fontSize: 13, color: color, fontFeatures: [const FontFeature.tabularFigures()])
        : AppTextStyles.body.copyWith(fontSize: 12, color: color, fontFeatures: [const FontFeature.tabularFigures()]);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(Convert.intToCurrency(amount), style: amountStyle),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  GAP DISPLAY — affiche l'écart
// ─────────────────────────────────────────────

class _GapDisplay extends StatelessWidget {
  const _GapDisplay({required this.gap});
  final int gap;

  @override
  Widget build(BuildContext context) {
    final isPositive = gap >= 0;
    final color = isPositive ? AppColors.success : AppColors.danger;
    final icon = isPositive ? FontAwesomeIcons.arrowTrendUp : FontAwesomeIcons.arrowTrendDown;
    final label = isPositive ? 'Excédent' : 'Déficit';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text('$label : ', style: AppTextStyles.body.copyWith(fontSize: 12, color: color)),
          Text(
            Convert.intToCurrency(gap.abs()),
            style: AppTextStyles.bodyStrong.copyWith(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }
}
