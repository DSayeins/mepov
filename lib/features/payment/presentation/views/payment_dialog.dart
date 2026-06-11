import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:uuid/uuid.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/payment/presentation/bloc/payment_bloc.dart';

// ─────────────────────────────────────────────
//  SHOW HELPER
// ─────────────────────────────────────────────

void showPaymentDialog({required BuildContext context, required Client client, VoidCallback? onSuccess}) {
  showDialog(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => sl<PaymentBloc>(),
      child: _PaymentDialog(client: client, onSuccess: onSuccess),
    ),
  );
}

// ─────────────────────────────────────────────
//  PAYMENT DIALOG
// ─────────────────────────────────────────────

class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog({required this.client, this.onSuccess});

  final Client client;
  final VoidCallback? onSuccess;

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  PaymentMethod? _method;

  List<Sale> get _deferredSales =>
      (widget.client.sales ?? []).where((s) => s.isDeferred).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  int get _remaining => _deferredSales.fold<int>(0, (s, sale) => s + sale.remainingAmount);

  int _parseAmount() {
    final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
    return int.tryParse(digits) ?? 0;
  }

  /// Répartit [amount] sur les ventes différées (oldest first).
  List<Payment> _distribute(int amount, PaymentMethod method) {
    final payments = <Payment>[];
    var left = amount;
    final now = DateTime.now();
    for (final sale in _deferredSales) {
      if (left <= 0) break;
      final allocated = left < sale.remainingAmount ? left : sale.remainingAmount;

      payments.add(
        Payment(id: const Uuid().v4(), saleId: sale.id, amount: allocated, paymentMethod: method, createdAt: now),
      );
      left -= allocated;
    }
    return payments;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_method == null) return;
    final amount = _parseAmount();
    if (amount <= 0) return;
    final payments = _distribute(amount, _method!);
    context.read<PaymentBloc>().add(CreatePaymentsRequested(payments));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentCreated) {
          Navigator.of(context).pop();
          widget.onSuccess?.call();
          context.showSnackBar(AppTexts.creditPayment, type: SnackBarType.success);
        } else if (state is PaymentFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: SizedBox(
          width: 440,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitle(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSaleInfo(),
                  const SizedBox(height: AppSpacing.lg),
                  AppFormField(
                    controller: _controller,
                    label: AppTexts.creditPayment,
                    hint: AppTexts.creditPaymentHint,
                    keyboardType: TextInputType.number,
                    inputFormatters: [CurrencyInputFormatter()],
                    autofocus: true,
                    validator: (v) {
                      final amount = _parseAmount();
                      if (amount <= 0) return AppTexts.creditPaymentHint;
                      if (amount > _remaining) return AppTexts.creditPaymentExceed;
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(AppTexts.salePaymentMethod, style: AppTextStyles.inputLabel),
                  const SizedBox(height: AppSpacing.sm),
                  _PaymentMethodGrid(selected: _method, onChanged: (m) => setState(() => _method = m)),
                  const SizedBox(height: AppSpacing.xl),
                  _buildActions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Expanded(child: Text(AppTexts.creditPayment, style: AppTextStyles.h2)),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded, size: 18),
          color: AppColors.textMuted,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildSaleInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.client.name, style: AppTextStyles.bodyMedium),
                if (widget.client.phone != null) Text(widget.client.phone!, style: AppTextStyles.bodySm),
                Text(
                  '${_deferredSales.length} vente${_deferredSales.length > 1 ? "s" : ""} en attente',
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(AppTexts.creditRemain, style: AppTextStyles.bodySm),
              Text(Convert.numberToDisplay(_remaining), style: AppTextStyles.amount.copyWith(color: AppColors.warning)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        final loading = state is PaymentLoading;
        final canSubmit = _method != null && !loading;
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: loading ? null : () => Navigator.of(context).pop(), child: Text(AppTexts.cancel)),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: canSubmit ? _submit : null,
              child: loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(AppTexts.confirm),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  PAYMENT METHOD GRID
// ─────────────────────────────────────────────

class _PaymentMethodGrid extends StatelessWidget {
  const _PaymentMethodGrid({required this.selected, required this.onChanged});

  final PaymentMethod? selected;
  final ValueChanged<PaymentMethod> onChanged;

  static const _rows = [
    [
      (PaymentMethod.cash, AppTexts.saleCash, Icons.payments_outlined),
      (PaymentMethod.card, AppTexts.saleCard, Icons.credit_card_outlined),
    ],
    [
      (PaymentMethod.nita, AppTexts.saleNita, Icons.phone_android_rounded),
      (PaymentMethod.amana, AppTexts.saleAmana, Icons.phone_android_rounded),
    ],
    [(PaymentMethod.wave, AppTexts.saleWave, Icons.phone_android_rounded)],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: row.map((entry) {
              final (method, label, icon) = entry;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: _MethodButton(
                    method: method,
                    label: label,
                    icon: icon,
                    selected: selected == method,
                    onTap: () => onChanged(method),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────
//  METHOD BUTTON
// ─────────────────────────────────────────────

class _MethodButton extends StatefulWidget {
  const _MethodButton({
    required this.method,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_MethodButton> createState() => _MethodButtonState();
}

class _MethodButtonState extends State<_MethodButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 44,
          decoration: BoxDecoration(
            color: active
                ? AppColors.accentSoft
                : _hovered
                ? AppColors.bgHover
                : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: active ? AppColors.accent : AppColors.border, width: active ? 1.5 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 15, color: active ? AppColors.accent : AppColors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? AppColors.accent : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
