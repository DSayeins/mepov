import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mepov/features/cashier/presentation/bloc/closure_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/closure_form.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';

// ─────────────────────────────────────────────
//  CLOSURE SCREEN
// ─────────────────────────────────────────────

/// Clôture de caisse, ouverte à tous les rôles : fournit le bloc et charge la caisse en cours.
class ClosureScreen extends StatelessWidget {
  const ClosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ClosureBloc>()..add(const ClosureLoadRequested()),
      child: const ClosureView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

/// Contenu de l'écran, lu depuis le [ClosureBloc] fourni par un ancêtre.
class ClosureView extends StatefulWidget {
  const ClosureView({super.key});

  @override
  State<ClosureView> createState() => _ClosureViewState();
}

class _ClosureViewState extends State<ClosureView> {
  // Le bloc perd ses données sur ClosureFailure : l'écran garde ici la dernière caisse affichée
  // et la dernière clôture validée.
  CurrentRegister? _register;
  CashierClosure? _closure;
  bool _loading = true;
  bool _submitting = false;

  /// Comptage à l'aveugle : les montants de la caisse restent cachés jusqu'à sa validation.
  bool _countDone = false;

  /// Message d'un échec de chargement (affiché avec « Réessayer »).
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _apply(context.read<ClosureBloc>().state);
  }

  void _load() => context.read<ClosureBloc>().add(const ClosureLoadRequested());

  /// Met à jour l'état local selon l'état du bloc ; renvoie vrai si l'échec suit une validation.
  bool _apply(ClosureState state) {
    final wasSubmitting = _submitting;
    switch (state) {
      case ClosureInitial() || ClosureLoading():
        _loading = true;
        _countDone = false;
        _submitting = false;
        _loadError = null;
      case ClosureReady(:final register):
        _register = register;
        _countDone = false;
        _closure = null;
        _loading = false;
        _submitting = false;
      case ClosureSubmitting(:final register):
        _register = register;
        _loading = false;
        _submitting = true;
      case ClosureDone(:final closure):
        _closure = closure;
        _loading = false;
        _submitting = false;
      case ClosureFailure(:final message):
        _loading = false;
        _submitting = false;
        // Échec de chargement : rien à afficher sinon le message.
        if (_closure == null && !wasSubmitting) {
          _register = null;
          _loadError = message;
        }
    }
    return state is ClosureFailure && wasSubmitting;
  }

  void _onState(BuildContext context, ClosureState state) {
    final submitFailed = _apply(state);
    setState(() {});
    // Clôture validée : la garde est relue pour lever le blocage s'il n'y a plus de caisse en attente.
    if (state is ClosureDone) sl<ClosureGuard>().refresh();
    if (state is ClosureFailure) {
      context.showSnackBar(state.message, type: SnackBarType.error);
      // Échec de validation : la caisse est rechargée pour pouvoir réessayer. Un échec d'impression
      // garde la clôture affichée avec son bouton.
      if (submitFailed) _load();
    }
  }

  void _onCounted(int? counted) {
    setState(() => _countDone = counted != null);
    if (counted != null) context.read<ClosureBloc>().add(ClosureCounted(counted));
  }

  void _submit({required int counted, ClosureReason? reason, String? comment}) =>
      context.read<ClosureBloc>().add(ClosureSubmitted(counted: counted, reason: reason, comment: comment));

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClosureBloc, ClosureState>(
      listener: _onState,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.closureTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.lg),
            // Le routeur renvoie ici tant que la caisse de la veille n'est pas clôturée : on dit pourquoi.
            ListenableBuilder(
              listenable: sl<ClosureGuard>(),
              builder: (context, _) => sl<ClosureGuard>().pending
                  ? const Padding(padding: EdgeInsets.only(bottom: AppSpacing.lg), child: _PendingClosureBanner())
                  : const SizedBox.shrink(),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final closure = _closure;
    if (closure != null) {
      return _scrollable(
        _ClosureDonePanel(
          closure: closure,
          onPrint: () => context.read<ClosureBloc>().add(TicketZPrintRequested(closure)),
          onNext: _load,
        ),
      );
    }
    final error = _loadError;
    if (error != null) return _buildFailure(error);
    final register = _register;
    if (register == null || _loading) return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));

    return _scrollable(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RegisterSummary(register: register, showAmounts: _countDone),
          const SizedBox(height: AppSpacing.lg),
          if (register.isEmpty)
            _Card(
              child: Text(AppTexts.closureEmpty, style: AppTextStyles.bodySm, textAlign: TextAlign.center),
            )
          else
            _Card(
              child: ClosureForm(
                expected: register.entry.cashBalance,
                countDone: _countDone,
                onCounted: _onCounted,
                submitting: _submitting,
                onSubmit: _submit,
              ),
            ),
        ],
      ),
    );
  }

  Widget _scrollable(Widget child) {
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: child),
      ),
    );
  }

  /// Échec de chargement : relance le chargement.
  Widget _buildFailure(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _load, child: const Text(AppTexts.retry)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PENDING CLOSURE BANNER
// ─────────────────────────────────────────────

/// Caisse d'un jour précédent non clôturée : les autres écrans sont bloqués jusqu'à sa clôture.
class _PendingClosureBanner extends StatelessWidget {
  const _PendingClosureBanner();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: AppRadius.medium,
          border: Border.all(color: AppColors.warning),
        ),
        child: const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_clock_outlined, size: 20, color: AppColors.warning),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTexts.closurePendingTitle, style: AppTextStyles.bodyMedium),
                    SizedBox(height: AppSpacing.xs),
                    Text(AppTexts.closurePendingMessage, style: AppTextStyles.bodySm),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REGISTER SUMMARY
// ─────────────────────────────────────────────

/// Caisse en cours : période, encaissements par mode, dépenses et remboursements (part espèces),
/// nombres de ventes et de dépenses, espèces attendues. Sans [showAmounts], aucun montant : les détails
/// permettraient de recalculer les espèces attendues.
class _RegisterSummary extends StatelessWidget {
  const _RegisterSummary({required this.register, required this.showAmounts});

  final CurrentRegister register;
  final bool showAmounts;

  @override
  Widget build(BuildContext context) {
    final entry = register.entry;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppTexts.closureSince(Convert.dateTimeToDisplay(register.start)), style: AppTextStyles.h3),
          if (!register.isEmpty && !showAmounts) ...[
            const SizedBox(height: AppSpacing.md),
            const Text(AppTexts.closureBlind, style: AppTextStyles.bodySm),
          ],
          if (!register.isEmpty && showAmounts) ...[
            const SizedBox(height: AppSpacing.md),
            Text(AppTexts.closurePaymentsByMethod.toUpperCase(), style: AppTextStyles.overline),
            for (final method in PaymentMethod.values)
              if (entry.paymentsByMethod[method] case final amount?) _AmountRow(label: method.label, value: amount),
            _AmountRow(label: AppTexts.closurePaymentsTotal, value: entry.payment, emphasized: true),
            const Divider(height: AppSpacing.lg, color: AppColors.divider),
            _AmountRow(label: AppTexts.closureExpenses, value: entry.expense),
            _AmountRow(label: AppTexts.closureCashPart, value: entry.cashExpense, indented: true),
            _AmountRow(label: AppTexts.closureRefunds, value: entry.refund),
            _AmountRow(label: AppTexts.closureCashPart, value: entry.cashRefund, indented: true),
            const Divider(height: AppSpacing.lg, color: AppColors.divider),
            _AmountRow(label: AppTexts.closureSalesCount, value: entry.saleItems.length),
            _AmountRow(label: AppTexts.closureExpensesCount, value: entry.expenseItems.length),
            const Divider(height: AppSpacing.lg, color: AppColors.divider),
            _AmountRow(
              label: AppTexts.closureExpected,
              value: entry.cashBalance,
              emphasized: true,
              color: entry.cashBalance >= 0 ? AppColors.accent : AppColors.danger,
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DONE PANEL
// ─────────────────────────────────────────────

/// Clôture validée : confirmation, impression du ticket Z et passage à la caisse suivante.
class _ClosureDonePanel extends StatelessWidget {
  const _ClosureDonePanel({required this.closure, required this.onPrint, required this.onNext});

  final CashierClosure closure;
  final VoidCallback onPrint;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          const Icon(Icons.check_circle_outline_rounded, size: 48, color: AppColors.success),
          const SizedBox(height: AppSpacing.md),
          Text(AppTexts.closureDone(closure.number), style: AppTextStyles.h3, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                autofocus: true,
                onPressed: onPrint,
                icon: const Icon(Icons.print_outlined, size: 18),
                label: const Text(AppTexts.closurePrint),
              ),
              OutlinedButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text(AppTexts.closureNext),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHARED
// ─────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: child),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.emphasized = false,
    this.indented = false,
    this.color = AppColors.textPrimary,
  });

  final String label;
  final int value;
  final bool emphasized;
  final bool indented;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: indented ? AppSpacing.lg : 0, top: AppSpacing.xs, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: emphasized ? AppTextStyles.bodyMedium : AppTextStyles.bodySm)),
          Text(
            Convert.numberToDisplay(value),
            style: (emphasized ? AppTextStyles.amount : AppTextStyles.amountXs).copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
