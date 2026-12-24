part of 'app_shell.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, this.now = DateTime.now});

  /// Heure de l'horloge (remplacée dans les tests).
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final segments = breadcrumbFor(GoRouterState.of(context).uri.path);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.06), offset: const Offset(0, 1), blurRadius: 4)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 2, color: AppColors.accent),
          SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Row(
                children: [
                  _Breadcrumb(segments: segments),
                  const Spacer(),
                  const _ShopBadge(),
                  const SizedBox(width: AppSpacing.sm),
                  const _UserBadge(),
                  const SizedBox(width: AppSpacing.lg),
                  const _SyncButton(),
                  const SizedBox(width: AppSpacing.lg),
                  _ClockSection(now: now),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.segments});

  final List<String> segments;

  @override
  Widget build(BuildContext context) {
    final all = [AppTexts.appName, ...segments];

    return Row(
      children: [
        for (int i = 0; i < all.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text('/', style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
            ),
          Text(
            all[i],
            style: i == all.length - 1
                ? AppTextStyles.bodyMedium
                : AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _ShopBadge extends StatelessWidget {
  const _ShopBadge();

  @override
  Widget build(BuildContext context) {
    final name = sl<ShopService>().shopName;
    if (name == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.storefront_outlined, size: 13, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.xs),
          Text(name, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _UserBadge extends StatelessWidget {
  const _UserBadge();

  String _roleLabel(UserRole role) => switch (role) {
    UserRole.admin => AppTexts.roleAdmin,
    UserRole.cashier => AppTexts.roleCashier,
    UserRole.manager => AppTexts.roleUser,
  };

  @override
  Widget build(BuildContext context) {
    final service = sl<UserService>();
    final name = service.name;
    final role = service.role;
    if (name == null || role == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person_outline_rounded, size: 13, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.xs),
          Text(name, style: AppTextStyles.caption),
          const SizedBox(width: AppSpacing.xs),
          Container(width: 1, height: 10, color: AppColors.border),
          const SizedBox(width: AppSpacing.xs),
          Text(_roleLabel(role), style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _SyncButton extends StatelessWidget {
  const _SyncButton();

  /// Connexion expirée : écran Serveurs. Transfert refusé : marqué lu, écran Transferts.
  /// Autre problème : nouvelle synchronisation.
  static void _onIssueTap(BuildContext context, SyncIssue issue) {
    switch (issue) {
      case SyncUnauthorized():
        context.go(AppRoutes.serverConfig);
      case SyncTransferRejected():
        sl<SyncStatusService>().dismiss();
        // Le transfert refusé est parmi les envoyés, onglet par défaut.
        SectionMemory.maybeOf(context)?.remove(SectionMemory.transferTab);
        context.go(AppRoutes.transfers);
      default:
        context.read<SyncBloc>().add(const SyncRequested());
    }
  }

  /// Problème en cours (synchronisation automatique ou manuelle, autre appel à l'API) : visible en
  /// permanence.
  Widget _buildIssue(BuildContext context, SyncIssue issue) {
    return Tooltip(
      message: issue.message,
      excludeFromSemantics: true,
      child: _TopBarAction(
        description: issue.message,
        onTap: () => _onIssueTap(context, issue),
        background: AppColors.dangerSoft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sync_problem_rounded, size: 14, color: AppColors.danger),
            const SizedBox(width: AppSpacing.xs),
            Text(
              issue is SyncTransferRejected ? AppTexts.syncTransferRejected : AppTexts.syncBlocked,
              style: AppTextStyles.caption.copyWith(color: AppColors.danger),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SyncIssue?>(
      valueListenable: sl<SyncStatusService>().issue,
      builder: (context, issue, _) => BlocBuilder<SyncBloc, SyncState>(
        builder: (context, state) {
          return switch (state) {
            SyncInProgress() => const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
                semanticsLabel: AppTexts.syncInProgress,
              ),
            ),
            SyncSuccess() => const Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: AppColors.success,
              semanticLabel: AppTexts.syncSuccess,
            ),
            SyncFailure(:final message) => Tooltip(
              message: message,
              child: const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.danger),
            ),
            _ when issue != null => _buildIssue(context, issue),
            _ => _TopBarAction(
              onTap: () => context.read<SyncBloc>().add(const SyncRequested()),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sync_rounded, size: 16, color: AppColors.textMuted),
                  const SizedBox(width: AppSpacing.xs),
                  Text(AppTexts.syncButton, style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
                ],
              ),
            ),
          };
        },
      ),
    );
  }
}

/// Action cliquable de la barre du haut, accessible au clavier : Tab pour le focus, Entrée ou Espace
/// pour déclencher, bordure accent au focus.
class _TopBarAction extends StatefulWidget {
  const _TopBarAction({
    required this.onTap,
    required this.child,
    this.background = Colors.transparent,
    this.description,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color background;

  /// Précision pour le lecteur d'écran (détail affiché en info-bulle).
  final String? description;

  @override
  State<_TopBarAction> createState() => _TopBarActionState();
}

class _TopBarActionState extends State<_TopBarAction> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      hint: widget.description,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
            decoration: BoxDecoration(
              color: widget.background,
              borderRadius: AppRadius.small,
              // Bordure transparente hors focus : la taille ne change pas.
              border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Horloge à la minute, sans mouvement permanent à l'écran ; seul widget redessiné à son changement (le
/// reste de la barre ne dépend que de la route).
class _ClockSection extends StatefulWidget {
  const _ClockSection({required this.now});

  final DateTime Function() now;

  @override
  State<_ClockSection> createState() => _ClockSectionState();
}

class _ClockSectionState extends State<_ClockSection> {
  late DateTime now = widget.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Vérifiée chaque seconde, pour rester juste après une veille ou un changement d'heure du poste.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Ne redessine que si la minute affichée (ou la date) a changé.
  void _tick() {
    final current = widget.now();
    if (DateUtils.isSameDay(current, now) && current.hour == now.hour && current.minute == now.minute) return;
    setState(() => now = current);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _time =>
      '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}';

  String get _date =>
      '${AppTexts.clockWeekdays[now.weekday - 1]} ${now.day} ${AppTexts.clockMonths[now.month - 1]} ${now.year}';

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          _time,
          style: AppTextStyles.amount.copyWith(
            fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Container(width: 1, height: 14, color: AppColors.border),
        const SizedBox(width: AppSpacing.md),
        Text(_date, style: AppTextStyles.caption),
      ],
    );
  }
}
