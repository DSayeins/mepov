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
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_list_tile.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_send_dialog.dart';

// ─────────────────────────────────────────────
//  TRANSFER SCREEN
// ─────────────────────────────────────────────

class TransferScreen extends StatelessWidget {
  const TransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Onglet conservé : charge la liste qu'il affiche.
    final showsReceived = SectionMemory.maybeOf(context)?[SectionMemory.transferTab] == _TransferTab.received;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<TransferBloc>()
            ..add(showsReceived ? const LoadPendingRequested() : const LoadHistoryRequested()),
        ),
        BlocProvider(create: (_) => sl<DestinationBloc>()..add(const LoadDestinationsRequested())),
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

enum _TransferTab { sent, received, shops }

class _TransferTabsState extends State<_TransferTabs> with SectionMemoryMixin {
  _TransferTab get _tab => recall(SectionMemory.transferTab, _TransferTab.sent);
  set _tab(_TransferTab value) => remember(SectionMemory.transferTab, value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildToggleBar(context),
        const Divider(height: 1),
        Expanded(child: switch (_tab) {
          _TransferTab.sent       => const _TransferSentView(),
          _TransferTab.received   => const _TransferReceivedView(),
          _TransferTab.shops      => const _TransferShopsView(),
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
            label: AppTexts.transferShopsTitle,
            icon: Icons.store_outlined,
            active: _tab == _TransferTab.shops,
            onTap: () => setState(() => _tab = _TransferTab.shops),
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
    return Semantics(
      // Lecteur d'écran : choix exclusif, annoncé comme bouton radio.
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: active,
      child: MouseRegion(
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
                  style: AppTextStyles.label.copyWith(fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? AppColors.accent : AppColors.textSecondary),
                ),
              ],
            ),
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
                  error: state is TransferFailure ? state.message : null,
                  onRetry: () => context.read<TransferBloc>().add(const LoadHistoryRequested()),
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
                  error: state is TransferFailure ? state.message : null,
                  onRetry: () => context.read<TransferBloc>().add(const LoadPendingRequested()),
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
    this.error,
    required this.onRetry,
    required this.emptyTitle,
    required this.showFromShop,
  });

  final List<Transfer> items;
  final bool isLoading;

  /// Message d'un échec de chargement, affiché à la place de la liste.
  final String? error;
  final VoidCallback onRetry;
  final String emptyTitle;
  final bool showFromShop;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
    }

    if (error case final message?) return AppErrorState(message: message, onRetry: onRetry);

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

    return AppListTile(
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
//  SHOPS VIEW
// ─────────────────────────────────────────────

/// Boutiques de destination, fournies par le serveur (lecture seule).
class _TransferShopsView extends StatelessWidget {
  const _TransferShopsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTexts.transferShopsTitle, style: AppTextStyles.h1),
                  const SizedBox(height: AppSpacing.xs),
                  Text(AppTexts.transferShopsSubtitle, style: AppTextStyles.bodySm),
                ],
              ),
              const Spacer(),
              AppRefreshButton(onTap: () => context.read<DestinationBloc>().add(const LoadDestinationsRequested())),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Expanded(child: _ShopList()),
        ],
      ),
    );
  }
}

class _ShopList extends StatelessWidget {
  const _ShopList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DestinationBloc, DestinationState>(
      builder: (context, state) {
        if (state is DestinationFailure) {
          return AppErrorState(
            message: state.message,
            onRetry: () => context.read<DestinationBloc>().add(const LoadDestinationsRequested()),
          );
        }
        return AppTable<Shop>(
          columns: [
            AppTableColumn(
              label: AppTexts.transferToShopLabel,
              flex: 1,
              cellBuilder: (s) => Row(
                children: [
                  const Icon(Icons.store_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(s.name, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          ],
          items: state is DestinationLoaded ? state.shops : const [],
          isLoading: state is DestinationInitial || state is DestinationLoading,
          emptyIcon: Icons.store_outlined,
          emptyTitle: AppTexts.transferShopsEmpty,
          emptySubtitle: AppTexts.transferShopsEmptySubtitle,
        );
      },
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
        style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
