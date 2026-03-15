import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/cores/widgets/delete_confirmation_dialog.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/payment/view/components/payment_create_form.dart';
import 'package:mepov/features/payment/view/components/payment_list_view.dart';

// ─────────────────────────────────────────────
//  PAYMENT SCREEN — Modern Design
// ─────────────────────────────────────────────

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.transaction});

  final TransactionHistory transaction;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with NotificationMixin<PaymentScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PaymentBloc>().add(PaymentInit(widget.transaction.id));
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      header: ScreenHeader(
        title: 'Paiements',
        subtitle: _buildSubtitle(),
        icon: FontAwesomeIcons.moneyBillTransfer,
        actions: [
          _buildAddButton(),
        ],
      ),
      body: Column(
        children: [
          _buildTransactionInfo(),
          const SizedBox(height: AppSpacing.md),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        int count = 0;
        if (state is PaymentLoaded) {
          count = state.payments.length;
        }
        return Text(
          '$count paiement${count > 1 ? 's' : ''}',
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        );
      },
    );
  }

  Widget _buildTransactionInfo() {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        TransactionHistory transaction = widget.transaction;
        if (state is PaymentLoaded) {
          transaction = state.transaction;
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Client',
                  value: transaction.fullname,
                  icon: FontAwesomeIcons.user,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  title: 'Type',
                  value: transaction.type,
                  icon: FontAwesomeIcons.tag,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  title: 'Net',
                  value: Convert.intToCurrency(transaction.net),
                  icon: FontAwesomeIcons.sackDollar,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  title: 'Restant',
                  value: Convert.intToCurrency(transaction.remain),
                  icon: FontAwesomeIcons.coins,
                  color: transaction.remain > 0 ? AppColors.warning : AppColors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  title: 'Statut',
                  value: _formatStatus(transaction.status),
                  icon: FontAwesomeIcons.circleCheck,
                  color: transaction.status == 'valider' ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAddButton() {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        int remain = 0;
        bool canAdd = false;

        if (state is PaymentLoaded) {
          remain = state.transaction.remain;
          canAdd = remain > 0 && state.transaction.status != 'valider';
        } else if (state is PaymentCalculUpdated) {
          remain = state.remain;
          canAdd = remain > 0;
        }

        return ActionButton(
          label: 'N. paiement',
          icon: FontAwesomeIcons.plus,
          onPressed: () {
            if (!canAdd) return;
            showDialog(
              context: context,
              builder: (ctx) => PaymentCreateForm(
                transactionId: widget.transaction.id,
                remain: remain,
              ),
            );
          },
          size: ActionButtonSize.small,
          variant: ActionButtonVariant.success,
        );
      },
    );
  }

  Widget _buildContent() {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentError) {
          showError(state.message);
        } else if (state is PaymentAdded) {
          showSuccess('Paiement ajouté avec succès');
        } else if (state is PaymentRemoved) {
          showSuccess('Paiement supprimé avec succès');
        } else if (state is PaymentValidated) {
          showSuccess('Transaction validée avec succès');
        }
      },
      builder: (context, state) {
        return ContentSwitcher<Payment>(
          data: state is PaymentLoaded ? state.payments : [],
          isLoading: state is PaymentLoading,
          error: state is PaymentError ? state.message : null,
          emptyMessage: AppTexts.noData,
          onBuildSuccess: (payments) => PaymentListView(
            payments: payments,
            onDelete: (payment) => _showDeleteDialog(payment),
          ),
          onRetry: () {
            context.read<PaymentBloc>().add(PaymentInit(widget.transaction.id));
          },
        );
      },
    );
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'valider':
        return 'Validée';
      case 'en_cours':
        return 'En cours';
      default:
        return status;
    }
  }

  void _showDeleteDialog(Payment payment) async {
    final confirmed = await showDeleteConfirmation(
      context: context,
      title: 'Confirmer la suppression',
      message: 'Voulez-vous supprimer ce paiement de ${Convert.intToCurrency(payment.amount)} ?',
    );

    if (confirmed && mounted) {
      context.read<PaymentBloc>().add(PaymentRemove(payment));
    }
  }
}
