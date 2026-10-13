part of 'app_shell.dart';

class AppTopBar extends StatefulWidget {
  const AppTopBar({super.key});

  @override
  State<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends State<AppTopBar> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static List<String> _segmentsFor(String location) {
    // Routes statiques
    const exact = <String, List<String>>{
      AppRoutes.home: [AppTexts.navDashboard],
      AppRoutes.products: [AppTexts.navProducts],
      AppRoutes.sales: [AppTexts.navSales],
      AppRoutes.credits: [AppTexts.navCredits],
      AppRoutes.expenses: [AppTexts.navExpenses],
      AppRoutes.cashier: [AppTexts.navCashierHistory],
      AppRoutes.users: [AppTexts.navUsers],
    };
    if (exact.containsKey(location)) return exact[location]!;

    // Routes dynamiques
    if (RegExp(r'^/products/\d+/movements$').hasMatch(location)) {
      return [AppTexts.navProducts, AppTexts.movementTitle];
    }

    return [AppTexts.appName];
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final segments = _segmentsFor(location);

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
                  _ClockSection(now: _now),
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text('/', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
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
        borderRadius: BorderRadius.circular(6),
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
        borderRadius: BorderRadius.circular(6),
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
      child: _TopBarAction(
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
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
            ),
            SyncSuccess() => const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.success),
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
  const _TopBarAction({required this.onTap, required this.child, this.background = Colors.transparent});

  final VoidCallback onTap;
  final Widget child;
  final Color background;

  @override
  State<_TopBarAction> createState() => _TopBarActionState();
}

class _TopBarActionState extends State<_TopBarAction> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
          decoration: BoxDecoration(
            color: widget.background,
            borderRadius: BorderRadius.circular(6),
            // Bordure transparente hors focus : la taille ne change pas.
            border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _ClockSection extends StatelessWidget {
  const _ClockSection({required this.now});

  final DateTime now;

  static const _weekdays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  static const _months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];

  String get _time =>
      '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}:'
      '${now.second.toString().padLeft(2, '0')}';

  String get _date => '${_weekdays[now.weekday - 1]} ${now.day} ${_months[now.month - 1]} ${now.year}';

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          _time,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
            letterSpacing: 0.5,
            fontFeatures: [FontFeature.tabularFigures()],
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
