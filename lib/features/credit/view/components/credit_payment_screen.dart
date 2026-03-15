import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/view/components/credit_payment_create_form.dart';

// ─────────────────────────────────────────────
//  CREDIT PAYMENT SCREEN
// ─────────────────────────────────────────────

class CreditPaymentScreen extends StatefulWidget {
  const CreditPaymentScreen({super.key, required this.credit});

  final CreditData credit;

  @override
  State<CreditPaymentScreen> createState() => _CreditPaymentScreenState();
}

class _CreditPaymentScreenState extends State<CreditPaymentScreen> with NotificationMixin<CreditPaymentScreen> {
  late CreditData _credit;
  List<Payment> _payments = [];

  @override
  void initState() {
    super.initState();
    _credit = widget.credit;
    context.read<CreditBloc>().add(CreditLoadPayments(_credit.id));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
      child: SizedBox(
        width: 960,
        height: 680,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgBase,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            child: BlocListener<CreditBloc, CreditState>(
              listener: (context, state) {
                if (state is CreditPaymentsLoaded) {
                  setState(() => _credit = state.credit);
                }
                if (state is CreditExported) showSuccess(AppTexts.exportSuccess);
                if (state is CreditPaymentAdded) {
                  showSuccess('Paiement ajouté avec succès');
                  context.read<CreditBloc>().add(CreditLoadPayments(_credit.id));
                }
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Left sidebar ───────────────────
                  _CreditSidebar(credit: _credit),
                  // ── Right panel ────────────────────
                  Expanded(
                    child: _PaymentsPanel(
                      credit: _credit,
                      payments: _payments,
                      onPaymentsUpdated: (p) => setState(() => _payments = p),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  LEFT SIDEBAR — informations du crédit
// ─────────────────────────────────────────────

class _CreditSidebar extends StatelessWidget {
  const _CreditSidebar({required this.credit});

  final CreditData credit;

  bool get _isSettled => credit.remain <= 0;

  Color get _statusColor => _isSettled ? AppColors.success : AppColors.danger;

  String get _initials {
    final parts = credit.fullname.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return credit.fullname.substring(0, credit.fullname.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 272,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(right: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header du sidebar ────────────────
            _buildSidebarHeader(context),

            // ── Corps ────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar + nom
                    _buildAvatar(),
                    const SizedBox(height: AppSpacing.lg),

                    // Infos contact
                    _buildContactRow(FontAwesomeIcons.phone, credit.phone),
                    const SizedBox(height: AppSpacing.md),
                    _buildContactRow(FontAwesomeIcons.calendar, _formatDate(credit.date)),
                    const SizedBox(height: AppSpacing.xl),

                    // Séparateur
                    _SectionLabel(label: 'Résumé financier'),
                    const SizedBox(height: AppSpacing.md),

                    // Métriques
                    _buildFinancialRow('Montant brut', Convert.intToCurrency(credit.brut)),
                    const SizedBox(height: AppSpacing.sm),
                    _buildFinancialRow(
                      'Réduction',
                      Convert.intToCurrency(credit.discount),
                      valueColor: credit.discount > 0 ? AppColors.warning : null,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildFinancialRow('Net', Convert.intToCurrency(credit.net), bold: true),
                    const SizedBox(height: AppSpacing.lg),

                    // Restant — carte proéminente
                    _buildRemainCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.md, AppSpacing.lg),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Center(child: Icon(FontAwesomeIcons.handHoldingDollar, size: 13, color: AppColors.accent)),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const Expanded(
            child: Text(
              'Détails du crédit',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(FontAwesomeIcons.xmark, size: 13, color: AppColors.textMuted),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.bgElevated,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
              minimumSize: const Size(30, 30),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Avatar
            DecoratedBox(
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: _statusColor.withValues(alpha: 0.4), width: 2),
              ),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Center(
                  child: Text(
                    _initials,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _statusColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Statut badge
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusPill(isSettled: _isSettled),
                  const SizedBox(height: 4),
                  Text(
                    'Crédit #${credit.id}',
                    style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          credit.fullname,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        SizedBox(width: 16, child: Icon(icon, size: 11, color: AppColors.textMuted)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontFamily: 'Sora', fontSize: 12, color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialRow(String label, String value, {Color? valueColor, bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontFamily: 'Sora', fontSize: 12, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 12,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? (bold ? AppColors.textPrimary : AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildRemainCard() {
    final color = _isSettled ? AppColors.success : AppColors.danger;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: Icon(
                    _isSettled ? FontAwesomeIcons.circleCheck : FontAwesomeIcons.triangleExclamation,
                    size: 15,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isSettled ? 'Soldé' : 'Restant dû',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: color.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  Convert.intToCurrency(credit.remain),
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: color,
                    height: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ─────────────────────────────────────────────
//  RIGHT PANEL — historique des paiements
// ─────────────────────────────────────────────

class _PaymentsPanel extends StatelessWidget {
  const _PaymentsPanel({required this.credit, required this.payments, required this.onPaymentsUpdated});

  final CreditData credit;
  final List<Payment> payments;
  final void Function(List<Payment>) onPaymentsUpdated;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.bgBase),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPanelHeader(context),
          const Divider(height: 1, color: AppColors.border),
          Expanded(child: _buildPaymentsList(context)),
        ],
      ),
    );
  }

  Widget _buildPanelHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg),
      child: Row(
        children: [
          // Titre + badge count
          Row(
            children: [
              const Text(
                'Historique des paiements',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (payments.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Text(
                      '${payments.length}',
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),

          // Boutons
          BlocBuilder<CreditBloc, CreditState>(
            builder: (context, state) {
              final currentCredit = state is CreditPaymentsLoaded ? state.credit : credit;
              final canAdd = currentCredit.remain > 0;

              return Row(
                children: [
                  // Export
                  _HeaderButton(
                    icon: FontAwesomeIcons.fileExcel,
                    label: 'Exporter',
                    onPressed: payments.isEmpty
                        ? null
                        : () => context.read<CreditBloc>().add(CreditExportPayments(currentCredit, payments)),
                  ),
                  const SizedBox(width: AppSpacing.sm),

                  // Ajouter
                  _HeaderButton(
                    icon: FontAwesomeIcons.plus,
                    label: 'Ajouter',
                    primary: true,
                    onPressed: canAdd
                        ? () => showDialog(
                            context: context,
                            builder: (_) => CreditPaymentCreateForm(credit: currentCredit),
                          )
                        : null,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsList(BuildContext context) {
    return BlocConsumer<CreditBloc, CreditState>(
      listenWhen: (_, s) => s is CreditPaymentsLoaded,
      listener: (context, state) {
        if (state is CreditPaymentsLoaded) {
          final sorted = [...state.payments]
            ..sort((a, b) {
              final cmp = b.date.compareTo(a.date);
              return cmp != 0 ? cmp : b.id.compareTo(a.id);
            });
          onPaymentsUpdated(sorted);
        }
      },
      builder: (context, state) {
        if (state is CreditPaymentsLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              strokeWidth: 2,
            ),
          );
        }

        if (payments.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.xl),
          itemCount: payments.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, index) => _PaymentListItem(payment: payments[index], number: payments.length - index),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const SizedBox(
              width: 64,
              height: 64,
              child: Center(child: Icon(FontAwesomeIcons.receipt, size: 24, color: AppColors.textMuted)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Aucun paiement enregistré',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Les paiements apparaîtront ici',
            style: TextStyle(fontFamily: 'Sora', fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PAYMENT LIST ITEM
// ─────────────────────────────────────────────

class _PaymentListItem extends StatelessWidget {
  const _PaymentListItem({required this.payment, required this.number});

  final Payment payment;
  final int number;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Accent bar
            ColoredBox(color: AppColors.success.withValues(alpha: 0.6), child: const SizedBox(width: 3)),

            // Content
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  border: Border(
                    top: BorderSide(color: AppColors.border),
                    right: BorderSide(color: AppColors.border),
                    bottom: BorderSide(color: AppColors.border),
                  ),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(AppRadius.md),
                    bottomRight: Radius.circular(AppRadius.md),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      // Numéro
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.bgElevated,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Center(
                            child: Text(
                              '$number',
                              style: const TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),

                      // Méthode
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.bgElevated,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(_methodIcon, size: 12, color: AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        payment.method,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const Spacer(),

                      // Date
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatDate(payment.date),
                            style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _relativeDate(payment.date),
                            style: const TextStyle(fontFamily: 'Sora', fontSize: 10, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.lg),

                      // Montant
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                          child: Text(
                            Convert.intToCurrency(payment.amount),
                            style: const TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData get _methodIcon {
    switch (payment.method.toLowerCase()) {
      case 'espèces':
      case 'espece':
      case 'cash':
        return FontAwesomeIcons.moneyBill;
      case 'mobile money':
      case 'mobile':
        return FontAwesomeIcons.mobileScreen;
      case 'virement':
        return FontAwesomeIcons.buildingColumns;
      case 'cheque':
      case 'chèque':
        return FontAwesomeIcons.penNib;
      default:
        return FontAwesomeIcons.creditCard;
    }
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _relativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    if (diff < 30) return 'Il y a $diff j';
    final months = (diff / 30).floor();
    return 'Il y a $months mois';
  }
}

// ─────────────────────────────────────────────
//  SHARED WIDGETS
// ─────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isSettled});
  final bool isSettled;

  @override
  Widget build(BuildContext context) {
    final color = isSettled ? AppColors.success : AppColors.danger;
    final label = isSettled ? 'SOLDÉ' : 'EN COURS';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.border, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.border, height: 1)),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.icon, required this.label, this.primary = false, this.onPressed});

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (primary) {
      return FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.bgElevated,
          disabledForegroundColor: AppColors.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm + 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: const TextStyle(fontFamily: 'Sora', fontSize: 13, fontWeight: FontWeight.w600),
        ),
        icon: Icon(icon, size: 12),
        label: Text(label),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        disabledForegroundColor: AppColors.textMuted,
        side: BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm + 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        textStyle: const TextStyle(fontFamily: 'Sora', fontSize: 13, fontWeight: FontWeight.w500),
      ),
      icon: Icon(icon, size: 12),
      label: Text(label),
    );
  }
}
