import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Part d'un règlement : un mode et son montant.
typedef SalePaymentPart = ({PaymentMethod method, int amount});

int _parseAmount(String text) => int.tryParse(text.replaceAll(RegExp(r'\D'), '')) ?? 0;

// ─────────────────────────────────────────────
//  PLUSIEURS MODES
// ─────────────────────────────────────────────

/// Répartition d'une vente sur plusieurs modes de paiement. La première ligne propose le total,
/// chaque ligne ajoutée le reste à répartir.
class SaleSplitPayment extends StatefulWidget {
  const SaleSplitPayment({super.key, required this.total, required this.onChanged});

  final int total;
  final ValueChanged<List<SalePaymentPart>> onChanged;

  @override
  State<SaleSplitPayment> createState() => _SaleSplitPaymentState();
}

class _SaleSplitPaymentState extends State<SaleSplitPayment> {
  final List<({PaymentMethod method, TextEditingController ctrl})> _lines = [];

  @override
  void initState() {
    super.initState();
    _lines.add((method: PaymentMethod.cash, ctrl: TextEditingController(text: Convert.numberToDisplay(widget.total))));
    WidgetsBinding.instance.addPostFrameCallback((_) => _notify());
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.ctrl.dispose();
    }
    super.dispose();
  }

  List<SalePaymentPart> get _parts => [for (final l in _lines) (method: l.method, amount: _parseAmount(l.ctrl.text))];

  int get _remaining => widget.total - _parts.fold<int>(0, (sum, p) => sum + p.amount);

  void _notify() {
    if (mounted) widget.onChanged(_parts);
  }

  void _add() {
    final used = _lines.map((l) => l.method).toSet();
    final method = PaymentMethod.values.firstWhere((m) => !used.contains(m), orElse: () => PaymentMethod.cash);
    final remaining = _remaining;
    setState(() {
      _lines.add((
        method: method,
        ctrl: TextEditingController(text: remaining > 0 ? Convert.numberToDisplay(remaining) : ''),
      ));
    });
    _notify();
  }

  void _remove(int index) {
    final line = _lines[index];
    setState(() => _lines.removeAt(index));
    line.ctrl.dispose();
    _notify();
  }

  void _setMethod(int index, PaymentMethod method) {
    setState(() => _lines[index] = (method: method, ctrl: _lines[index].ctrl));
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _remaining;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: SalePaymentLine(
              key: ObjectKey(_lines[i].ctrl),
              method: _lines[i].method,
              controller: _lines[i].ctrl,
              onMethodChanged: (m) => _setMethod(i, m),
              onAmountChanged: () {
                setState(() {});
                _notify();
              },
              onRemove: _lines.length > 1 ? () => _remove(i) : null,
            ),
          ),
        Row(
          children: [
            if (_lines.length < PaymentMethod.values.length)
              TextButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text(AppTexts.saleSplitAdd),
              ),
            const Spacer(),
            if (remaining != 0)
              Text(
                '${remaining > 0 ? AppTexts.saleSplitRemaining : AppTexts.saleSplitExcess} : '
                '${Convert.numberToDisplay(remaining.abs())}',
                style: AppTextStyles.bodySm.copyWith(color: remaining > 0 ? AppColors.warning : AppColors.danger),
              ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ACOMPTE
// ─────────────────────────────────────────────

/// Acompte facultatif versé à la création d'un crédit ; doit rester inférieur au [total].
/// Signale null tant qu'aucun montant n'est saisi.
class SaleDownPayment extends StatefulWidget {
  const SaleDownPayment({super.key, required this.total, required this.onChanged});

  final int total;
  final ValueChanged<SalePaymentPart?> onChanged;

  @override
  State<SaleDownPayment> createState() => _SaleDownPaymentState();
}

class _SaleDownPaymentState extends State<SaleDownPayment> {
  final _ctrl = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _notify() {
    final amount = _parseAmount(_ctrl.text);
    widget.onChanged(amount > 0 ? (method: _method, amount: amount) : null);
  }

  @override
  Widget build(BuildContext context) {
    final tooHigh = _parseAmount(_ctrl.text) >= widget.total && _ctrl.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppTexts.saleDownPayment, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        SalePaymentLine(
          method: _method,
          controller: _ctrl,
          onMethodChanged: (m) {
            setState(() => _method = m);
            _notify();
          },
          onAmountChanged: () {
            setState(() {});
            _notify();
          },
        ),
        if (tooHigh) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(AppTexts.saleDownPaymentTooHigh, style: AppTextStyles.bodySm.copyWith(color: AppColors.danger)),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  LIGNE MODE + MONTANT
// ─────────────────────────────────────────────

class SalePaymentLine extends StatelessWidget {
  const SalePaymentLine({
    super.key,
    required this.method,
    required this.controller,
    required this.onMethodChanged,
    required this.onAmountChanged,
    this.onRemove,
  });

  final PaymentMethod method;
  final TextEditingController controller;
  final ValueChanged<PaymentMethod> onMethodChanged;
  final VoidCallback onAmountChanged;
  final VoidCallback? onRemove;

  static OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: AppRadius.small,
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 38,
            child: Semantics(
              label: AppTexts.expensePaymentMethod,
              child: DropdownButtonFormField<PaymentMethod>(
                initialValue: method,
                isDense: true,
                // Remplace le style ambiant, police comprise.
              style: AppTextStyles.body.copyWith(fontFamily: AppTextStyles.fontFamily),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  enabledBorder: _border(AppColors.border),
                  focusedBorder: _border(AppColors.accent, 1.5),
                  filled: true,
                  fillColor: AppColors.bgSurface,
                ),
                items: [for (final m in PaymentMethod.values) DropdownMenuItem(value: m, child: Text(m.label))],
                onChanged: (m) {
                  if (m != null) onMethodChanged(m);
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 38,
            child: Semantics(
              // Champ vide : l'indication, identique, est déjà lue.
              label: controller.text.isEmpty ? null : AppTexts.saleAmount,
              child: TextField(
                controller: controller,
                onChanged: (_) => onAmountChanged(),
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                style: AppTextStyles.inputMono,
                decoration: InputDecoration(
                  hintText: AppTexts.saleAmount,
                  hintStyle: AppTextStyles.inputHint,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  enabledBorder: _border(AppColors.border),
                  focusedBorder: _border(AppColors.accent, 1.5),
                  filled: true,
                  fillColor: AppColors.bgSurface,
                ),
              ),
            ),
          ),
        ),
        if (onRemove != null)
          IconButton(
            onPressed: onRemove,
            tooltip: AppTexts.delete,
            icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.textMuted),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
