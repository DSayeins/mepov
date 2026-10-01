import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/recipient/domain/models/recipient.dart';
import 'package:mepov/features/recipient/presentation/bloc/recipient_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_send_dialog.dart';

// ─────────────────────────────────────────────
//  TRANSFER SCREEN
// ─────────────────────────────────────────────

class TransferScreen extends StatelessWidget {
  const TransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TransferBloc>()..add(const LoadHistoryRequested())),
        BlocProvider(create: (_) => sl<RecipientBloc>()..add(const LoadRecipientsRequested())),
      ],
      child: BlocListener<TransferBloc, TransferState>(
        listenWhen: (_, s) => s is TransferFailure,
        listener: (context, state) {
          if (state is TransferFailure) {
            context.showSnackBar(state.message, type: SnackBarType.error);
          }
        },
        child: const _TransferTabs(),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TABS
// ─────────────────────────────────────────────

class _TransferTabs extends StatefulWidget {
  const _TransferTabs();

  @override
  State<_TransferTabs> createState() => _TransferTabsState();
}

enum _TransferTab { sent, received, recipients }

class _TransferTabsState extends State<_TransferTabs> {
  _TransferTab _tab = _TransferTab.sent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildToggleBar(context),
        const Divider(height: 1),
        Expanded(child: switch (_tab) {
          _TransferTab.sent       => const _TransferSentView(),
          _TransferTab.received   => const _TransferReceivedView(),
          _TransferTab.recipients => const _TransferRecipientsView(),
        }),
      ],
    );
  }

  Widget _buildToggleBar(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      color: AppColors.bgSurface,
      child: Row(
        children: [
          _TabButton(
            label: AppTexts.transferTabSent,
            icon: Icons.send_rounded,
            active: _tab == _TransferTab.sent,
            onTap: () {
              setState(() => _tab = _TransferTab.sent);
              context.read<TransferBloc>().add(const LoadHistoryRequested());
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          _TabButton(
            label: AppTexts.transferTabReceived,
            icon: Icons.move_to_inbox_outlined,
            active: _tab == _TransferTab.received,
            onTap: () {
              setState(() => _tab = _TransferTab.received);
              context.read<TransferBloc>().add(const LoadPendingRequested());
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          _TabButton(
            label: AppTexts.recipientTitle,
            icon: Icons.store_outlined,
            active: _tab == _TransferTab.recipients,
            onTap: () => setState(() => _tab = _TransferTab.recipients),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TAB BUTTON
// ─────────────────────────────────────────────

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.icon, required this.active, required this.onTap});

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: active ? AppColors.accent : AppColors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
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

// ─────────────────────────────────────────────
//  SENT VIEW
// ─────────────────────────────────────────────

class _TransferSentView extends StatelessWidget {
  const _TransferSentView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransferBloc, TransferState>(
      builder: (context, state) {
        final items = state is HistoryLoaded ? state.transfers : <Transfer>[];
        final isLoading = state is TransferLoading || state is TransferInitial;

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(AppTexts.transferTabSent, style: AppTextStyles.h1),
                  const Spacer(),
                  AppRefreshButton(onTap: () => context.read<TransferBloc>().add(const LoadHistoryRequested())),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: () => TransferSendDialog.show(
                      context,
                      onSent: () => context.read<TransferBloc>().add(const LoadHistoryRequested()),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: const Text(AppTexts.transferSend),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: _TransferTable(
                  items: items,
                  isLoading: isLoading,
                  emptyTitle: AppTexts.transferEmptyHistory,
                  showFromShop: false,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  RECEIVED VIEW
// ─────────────────────────────────────────────

class _TransferReceivedView extends StatelessWidget {
  const _TransferReceivedView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransferBloc, TransferState>(
      builder: (context, state) {
        final items = state is PendingLoaded ? state.transfers : <Transfer>[];
        final isLoading = state is TransferLoading || state is TransferInitial;

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(AppTexts.transferTabReceived, style: AppTextStyles.h1),
                  const Spacer(),
                  AppRefreshButton(onTap: () => context.read<TransferBloc>().add(const LoadPendingRequested())),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: _TransferTable(
                  items: items,
                  isLoading: isLoading,
                  emptyTitle: AppTexts.transferEmptyReceived,
                  showFromShop: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  TRANSFER LIST
// ─────────────────────────────────────────────

class _TransferTable extends StatelessWidget {
  const _TransferTable({
    required this.items,
    required this.isLoading,
    required this.emptyTitle,
    required this.showFromShop,
  });

  final List<Transfer> items;
  final bool isLoading;
  final String emptyTitle;
  final bool showFromShop;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_horiz_rounded, size: 48, color: AppColors.textMuted.withValues(alpha: 0.4)),
            const SizedBox(height: AppSpacing.md),
            Text(emptyTitle, style: AppTextStyles.h3),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ListView.separated(
          itemCount: items.length,
          separatorBuilder: (context, i) => const Divider(height: 1, color: AppColors.border),
          itemBuilder: (_, i) => _TransferRow(transfer: items[i], showFromShop: showFromShop),
        ),
      ),
    );
  }
}

class _TransferRow extends StatelessWidget {
  const _TransferRow({required this.transfer, required this.showFromShop});

  final Transfer transfer;
  final bool showFromShop;

  @override
  Widget build(BuildContext context) {
    final isAcknowledged = transfer.status == 'acknowledged';
    final statusColor  = isAcknowledged ? AppColors.success : AppColors.warning;
    final statusIcon   = isAcknowledged ? Icons.check_rounded : Icons.schedule_rounded;
    final shop         = showFromShop ? transfer.fromShop : transfer.toShop;
    final directionIcon = showFromShop ? Icons.south_west_rounded : Icons.north_east_rounded;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(statusIcon, size: 18, color: statusColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transfer.productName,
                  style: AppTextStyles.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(directionIcon, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        shop,
                        style: AppTextStyles.caption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.bgElevated,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '×${transfer.quantity}',
                  style: AppTextStyles.captionMedium,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd/MM/yy HH:mm').format(transfer.createdAt),
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 90,
            child: Align(
              alignment: Alignment.centerRight,
              child: _StatusBadge(status: transfer.status),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  RECIPIENTS VIEW
// ─────────────────────────────────────────────

class _TransferRecipientsView extends StatelessWidget {
  const _TransferRecipientsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(AppTexts.recipientTitle, style: AppTextStyles.h1),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showAddDialog(context),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text(AppTexts.recipientAdd),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(child: _RecipientList()),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final bloc = context.read<RecipientBloc>();
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => BlocProvider.value(
        value: bloc,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
          child: SizedBox(
            width: 380,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTexts.recipientAdd, style: AppTextStyles.h2),
                    const SizedBox(height: AppSpacing.xl),
                    AppFormField(
                      controller: ctrl,
                      label: AppTexts.recipientNameLabel,
                      hint: AppTexts.recipientNameHint,
                      autofocus: true,
                      validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(),
                          child: const Text(AppTexts.cancel),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            bloc.add(CreateRecipientRequested(ctrl.text.trim()));
                            Navigator.of(dialogCtx).pop();
                          },
                          child: const Text(AppTexts.add),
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

class _RecipientList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipientBloc, RecipientState>(
      builder: (context, state) {
        if (state is RecipientLoading || state is RecipientInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        final recipients = state is RecipientLoaded ? state.recipients : <Recipient>[];

        if (recipients.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.store_outlined, size: 48, color: AppColors.textMuted.withValues(alpha: 0.4)),
                const SizedBox(height: AppSpacing.md),
                Text(AppTexts.recipientEmpty, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.xs),
                Text(AppTexts.recipientEmptySubtitle, style: AppTextStyles.bodySm),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: ListView.separated(
              itemCount: recipients.length,
              separatorBuilder: (_, i) => const Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, i) => _RecipientRow(recipient: recipients[i]),
            ),
          ),
        );
      },
    );
  }
}

class _RecipientRow extends StatelessWidget {
  const _RecipientRow({required this.recipient});

  final Recipient recipient;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.store_outlined, size: 18, color: AppColors.textSecondary),
      title: Text(recipient.name, style: AppTextStyles.bodyMedium),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline_rounded, size: 18),
        color: AppColors.danger,
        tooltip: AppTexts.delete,
        onPressed: () => showConfirmDialog(
          context: context,
          title: AppTexts.delete,
          message: AppTexts.recipientDeleteConfirm,
          confirmLabel: AppTexts.delete,
          isDanger: true,
          onConfirm: () => context.read<RecipientBloc>().add(DeleteRecipientRequested(recipient.id)),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STATUS BADGE
// ─────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isAcknowledged = status == 'acknowledged';
    final color = isAcknowledged ? AppColors.success : AppColors.warning;
    final label = isAcknowledged ? AppTexts.transferStatusAcknowledged : AppTexts.transferStatusPending;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
