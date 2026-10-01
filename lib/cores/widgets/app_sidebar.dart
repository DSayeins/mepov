part of 'app_shell.dart';

const _kSidebarBg = Color(0xFF080C12);

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    final isAdmin = sl<UserService>().isAdmin;

    return Container(
      width: 224,
      color: _kSidebarBg,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SidebarDotPainter())),
          Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                  children: [
                    _buildSection(context, AppTexts.navSectionPrincipal, [
                      _NavItem(Icons.dashboard_outlined, AppTexts.navDashboard, AppRoutes.home),
                      _NavItem(Icons.inventory_2_outlined, AppTexts.navProducts, AppRoutes.products),
                      _NavItem(Icons.point_of_sale_outlined, AppTexts.navSales, AppRoutes.sales),
                      _NavItem(Icons.people_outline_rounded, AppTexts.navClients, AppRoutes.clients),
                      _NavItem(Icons.swap_horiz_rounded, AppTexts.navTransfers, AppRoutes.transfers),
                    ], location),
                    _buildSection(context, AppTexts.navSectionFinances, [
                      _NavItem(Icons.local_offer_outlined, AppTexts.navPromotions, AppRoutes.promotions),
                      _NavItem(Icons.credit_card_outlined, AppTexts.navCredits, AppRoutes.credits,
                          badge: context.watch<CreditCountCubit>().state),
                      _NavItem(Icons.receipt_long_outlined, AppTexts.navExpenses, AppRoutes.expenses),
                      if (isAdmin)
                        _NavItem(Icons.account_balance_wallet_outlined, AppTexts.navCashierHistory, AppRoutes.cashier),
                    ], location),
                    if (isAdmin)
                      _buildSection(context, AppTexts.navSectionAdmin, [
                        _NavItem(Icons.people_outline_rounded, AppTexts.navUsers, AppRoutes.users),
                        _NavItem(Icons.history_rounded, AppTexts.navLogs, AppRoutes.logs),
                        _NavItem(Icons.backup_outlined, AppTexts.navBackup, AppRoutes.backup),
                      ], location),
                  ],
                ),
              ),
              _buildLogout(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.accent, AppColors.gradientSecondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            alignment: Alignment.center,
            child: const Text(
              'M',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            AppTexts.appName.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<_NavItem> items, String location) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, AppSpacing.sm, AppSpacing.xs),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.25),
              letterSpacing: 1.5,
            ),
          ),
        ),
        ...items.map((item) => _NavTile(item: item, isActive: location == item.route)),
      ],
    );
  }

  Widget _buildLogout(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Column(
        children: [
          _NavTile(
            item: const _NavItem(Icons.dns_outlined, AppTexts.navServer, AppRoutes.serverConfig),
            isActive: location == AppRoutes.serverConfig,
          ),
          const SizedBox(height: 2),
          _LogoutTile(),
        ],
      ),
    );
  }
}

// ─── Nav Tile ─────────────────────────────────────────────────────────────────

class _NavTile extends StatefulWidget {
  const _NavTile({required this.item, required this.isActive});

  final _NavItem item;
  final bool isActive;

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.isActive;

    final Color bg;
    if (isActive) {
      bg = AppColors.accent.withValues(alpha: 0.15);
    } else if (_hovered) {
      bg = Colors.white.withValues(alpha: 0.07);
    } else {
      bg = Colors.transparent;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: () => context.go(widget.item.route),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 36,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: [
                Icon(
                  widget.item.icon,
                  size: 16,
                  color: isActive ? AppColors.accent : Colors.white.withValues(alpha: 0.45),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.item.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.55),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.item.badge != null && widget.item.badge! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      '${widget.item.badge}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  )
                else if (isActive)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.accent),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Logout Tile ──────────────────────────────────────────────────────────────

class _LogoutTile extends StatefulWidget {
  const _LogoutTile();

  @override
  State<_LogoutTile> createState() => _LogoutTileState();
}

class _LogoutTileState extends State<_LogoutTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          final authBloc = context.read<AuthBloc>();
          showConfirmDialog(
            context: context,
            title: AppTexts.authLogout,
            message: AppTexts.authLogoutConfirm,
            isDanger: true,
            onConfirm: () {
              sl<UserService>().clear();
              authBloc.add(const AuthLogoutRequested());
            },
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 36,
          decoration: BoxDecoration(
            color: _hovered ? AppColors.danger.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Icon(
                Icons.logout_rounded,
                size: 16,
                color: _hovered ? AppColors.danger : Colors.white.withValues(alpha: 0.35),
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 140),
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Sora',
                  color: _hovered ? AppColors.danger : Colors.white.withValues(alpha: 0.35),
                ),
                child: const Text(AppTexts.navLogout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Dot Painter ──────────────────────────────────────────────────────────────

class _SidebarDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.03);
    const spacing = 28.0;
    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NavItem {
  const _NavItem(this.icon, this.label, this.route, {this.badge});

  final IconData icon;
  final String label;
  final String route;
  final int? badge;
}
