part of 'app_shell.dart';

const _kSidebarBg = Color(0xFF080C12);

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    // Section active par préfixe : /products/…/movements allume « Articles ».
    final activeRoute = destinationOf(location)?.route;
    final isAdmin = sl<UserService>().isAdmin;
    final creditCount = context.watch<CreditCountCubit>().state;

    // Numéro du raccourci Ctrl+N (voir AppShell), d'après l'ordre affiché pour ce rôle.
    final shortcutIndex = visibleDestinations(isAdmin: isAdmin).map((d) => d.route).toList();

    _NavItem itemOf(AppDestination d) {
      final n = shortcutIndex.indexOf(d.route) + 1;
      return _NavItem(
        d.icon,
        d.label,
        d.route,
        badge: d.route == AppRoutes.credits ? creditCount : null,
        shortcut: n >= 1 && n <= 9 ? AppTexts.navShortcut(n) : null,
      );
    }

    List<_NavItem> itemsOf(NavSection section) => [
      for (final d in appDestinations)
        if (d.section == section && (!d.adminOnly || isAdmin)) itemOf(d),
    ];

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
                    for (final section in NavSection.values)
                      if (section.title != null && itemsOf(section).isNotEmpty)
                        _buildSection(section.title!, itemsOf(section), activeRoute),
                  ],
                ),
              ),
              _buildFooter(itemsOf(NavSection.footer), activeRoute),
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

  Widget _buildSection(String title, List<_NavItem> items, String? activeRoute) {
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
        ...items.map((item) => _NavTile(item: item, isActive: activeRoute == item.route)),
      ],
    );
  }

  /// Bas de la barre : destinations sans titre (Serveur), puis déconnexion.
  Widget _buildFooter(List<_NavItem> items, String? activeRoute) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Column(
        children: [
          for (final item in items) _NavTile(item: item, isActive: activeRoute == item.route),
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
  bool _focused = false;

  void _open() => context.go(widget.item.route);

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

    // Au clavier : Tab pour le focus, Entrée ou Espace pour ouvrir ; bordure accent au focus.
    final tile = Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _open())},
        child: GestureDetector(
          onTap: _open,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.md),
              // Bordure transparente hors focus : la taille ne change pas.
              border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
            ),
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

    final shortcut = widget.item.shortcut;
    return shortcut == null ? tile : Tooltip(message: shortcut, waitDuration: const Duration(milliseconds: 600), child: tile);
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
  bool _focused = false;

  void _confirmLogout() {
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
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _confirmLogout())},
      child: GestureDetector(
        onTap: _confirmLogout,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 36,
          decoration: BoxDecoration(
            color: _hovered ? AppColors.danger.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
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
  const _NavItem(this.icon, this.label, this.route, {this.badge, this.shortcut});

  final IconData icon;
  final String label;
  final String route;
  final int? badge;

  /// Raccourci clavier affiché en info-bulle (« Ctrl+3 »).
  final String? shortcut;
}
