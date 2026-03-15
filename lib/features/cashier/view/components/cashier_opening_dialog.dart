import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER OPENING DIALOG
//  Saisie du fond de caisse en début de journée.
//  Non-dismissible : le responsable doit saisir
//  un montant (ou confirmer à 0) avant de continuer.
// ─────────────────────────────────────────────

class CashierOpeningDialog extends StatefulWidget {
  const CashierOpeningDialog({super.key, required this.cashier, required this.onConfirmed});

  final Cashier cashier;
  final VoidCallback onConfirmed;

  @override
  State<CashierOpeningDialog> createState() => _CashierOpeningDialogState();
}

class _CashierOpeningDialogState extends State<CashierOpeningDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.tryParse(_controller.text.trim()) ?? 0;
    setState(() => _loading = true);
    context.read<CashierBloc>().add(
      CashierSetOpeningBalance(cashierId: widget.cashier.id, amount: amount),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CashierBloc, CashierState>(
      listener: (context, state) {
        if (state is CashierOpeningBalanceSet) {
          widget.onConfirmed();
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
          constraints: const BoxConstraints(maxWidth: 420),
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
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(AppSpacing.sm),
                            child: Icon(FontAwesomeIcons.cashRegister, size: 14, color: AppColors.accent),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Fond d\'ouverture', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15)),
                            Text(
                              'Caisse ${widget.cashier.number}',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Description ──────────────────
                    Text(
                      'Saisissez le montant en caisse à l\'ouverture de la journée.',
                      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // ── Champ montant ────────────────
                    TextFormField(
                      controller: _controller,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 22),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: AppTextStyles.bodyStrong.copyWith(
                          fontSize: 22,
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
                        if (v == null || v.trim().isEmpty) return 'Veuillez saisir un montant';
                        return null;
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // ── Bouton confirmer ─────────────
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _loading ? null : _submit,
                        icon: _loading
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(FontAwesomeIcons.check, size: 13),
                        label: Text(_loading ? 'Enregistrement...' : 'Confirmer le fond d\'ouverture'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                        ),
                      ),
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
