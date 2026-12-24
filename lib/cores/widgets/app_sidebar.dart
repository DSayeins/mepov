part of 'app_shell.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  static const double width = 224;
  static const double collapsedWidth = 64;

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

    return ValueListenableBuilder<bool>(
      valueListenable: sl<SidebarSettings>().collapsed,
      builder: (_, collapsed, _) => _buildBar(itemsOf, activeRoute, collapsed),
    );
  }

  Widget _buildBar(List<_NavItem> Function(NavSection) itemsOf, String? activeRoute, bool collapsed) {
    return Container(
      width: collapsed ? collapsedWidth : width,
      color: AppColors.sidebarBg,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SidebarDotPainter())),
          Column(
            children: [
              _buildHeader(collapsed),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                  children: [
                    for (final section in NavSection.values)
                      if (section.title != null && itemsOf(section).isNotEmpty)
                        _buildSection(section, itemsOf(section), activeRoute, collapsed),
                  ],
                ),
              ),
              _buildFooter(itemsOf(NavSection.footer), activeRoute, collapsed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool collapsed) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.sidebarDivider)),
      ),
      child: Row(
        mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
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
            child: const Text(AppTexts.appInitial, style: AppTextStyles.navLogo),
          ),
          if (!collapsed) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(AppTexts.appName.toUpperCase(), style: AppTextStyles.navBrand),
          ],
        ],
      ),
    );
  }

  /// Réduite, la barre remplace les titres de section par un trait.
  Widget _buildSection(NavSection section, List<_NavItem> items, String? activeRoute, bool collapsed) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!collapsed)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, AppSpacing.sm, AppSpacing.xs),
            child: Text(section.title!.toUpperCase(), style: AppTextStyles.navSection),
          )
        else if (section != NavSection.values.first)
          const Divider(height: AppSpacing.lg, color: AppColors.sidebarDivider),
        ...items.map((item) => _NavTile(item: item, isActive: activeRoute == item.route, collapsed: collapsed)),
      ],
    );
  }

  /// Bas de la barre : réduire le menu, destinations sans titre (Serveur), puis déconnexion.
  Widget _buildFooter(List<_NavItem> items, String? activeRoute, bool collapsed) {
    return Container(
      padding: EdgeInsets.all(collapsed ? AppSpacing.sm : AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.sidebarDivider)),
      ),
      child: Column(
        children: [
          _FooterAction(
            icon: collapsed ? Icons.keyboard_double_arrow_right_rounded : Icons.keyboard_double_arrow_left_rounded,
            label: collapsed ? AppTexts.navExpand : AppTexts.navCollapse,
            hoverColor: AppColors.sidebarTextActive,
            hoverBackground: AppColors.sidebarHover,
            collapsed: collapsed,
            onTap: () => sl<SidebarSettings>().toggle(),
          ),
          const SizedBox(height: AppSpacing.xxs),
          for (final item in items) _NavTile(item: item, isActive: activeRoute == item.route, collapsed: collapsed),
          const SizedBox(height: AppSpacing.xxs),
          _LogoutTile(collapsed: collapsed),
        ],
      ),
    );
  }
}

// ─── Nav Tile ─────────────────────────────────────────────────────────────────

class _NavTile extends StatefulWidget {
  const _NavTile({required this.item, required this.isActive, required this.collapsed});

  final _NavItem item;
  final bool isActive;

  /// Icône seule ; libellé en info-bulle.
  final bool collapsed;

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
      bg = AppColors.sidebarHover;
    } else {
      bg = Colors.transparent;
    }

    // Au clavier : Tab pour le focus, Entrée ou Espace pour ouvrir ; bordure accent au focus.
    final tile = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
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
            child: widget.collapsed ? _buildIcon() : _buildLabelled(),
          ),
        ),
      ),
    );

    final item = widget.item;
    final message = switch (item.shortcut) {
      final shortcut? when widget.collapsed => AppTexts.navLabelWithShortcut(item.label, shortcut),
      null when widget.collapsed => item.label,
      final shortcut => shortcut,
    };
    // Lecteur d'écran : nom et section active ; l'info-bulle ne ferait que les répéter.
    final button = Semantics(container: true, button: true, selected: widget.isActive, child: tile);
    if (message == null) return button;
    // Réduite, l'info-bulle porte le nom : elle s'affiche sans attendre.
    return Tooltip(
      message: message,
      excludeFromSemantics: true,
      waitDuration: widget.collapsed ? Duration.zero : const Duration(milliseconds: 600),
      child: button,
    );
  }

  Widget _buildIcon() {
    final icon = Icon(
      widget.item.icon,
      size: 16,
      color: widget.isActive ? AppColors.accent : AppColors.sidebarIcon,
      semanticLabel: widget.collapsed ? widget.item.label : null,
    );
    if (!widget.collapsed) return icon;
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          if (_hasBadge) Positioned(left: 10, top: -8, child: _buildBadge()),
        ],
      ),
    );
  }

  bool get _hasBadge => (widget.item.badge ?? 0) > 0;

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(color: AppColors.warning, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text('${widget.item.badge}', style: AppTextStyles.navBadge),
    );
  }

  Widget _buildLabelled() {
    final isActive = widget.isActive;
    return Row(
      children: [
        _buildIcon(),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            widget.item.label,
            style: AppTextStyles.navItem.copyWith(
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.sidebarTextActive : AppColors.sidebarText,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (_hasBadge)
          _buildBadge()
        else if (isActive)
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.accent),
          ),
      ],
    );
  }
}

// ─── Actions du bas ───────────────────────────────────────────────────────────

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({required this.collapsed});

  final bool collapsed;

  void _confirmLogout(BuildContext context) {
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
    return _FooterAction(
      icon: Icons.logout_rounded,
      label: AppTexts.navLogout,
      hoverColor: AppColors.danger,
      hoverBackground: AppColors.danger.withValues(alpha: 0.12),
      collapsed: collapsed,
      onTap: () => _confirmLogout(context),
    );
  }
}

/// Action qui n'ouvre pas de section : réduire le menu, se déconnecter.
class _FooterAction extends StatefulWidget {
  const _FooterAction({
    required this.icon,
    required this.label,
    required this.hoverColor,
    required this.hoverBackground,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color hoverColor;
  final Color hoverBackground;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  State<_FooterAction> createState() => _FooterActionState();
}

class _FooterActionState extends State<_FooterAction> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? widget.hoverColor : AppColors.sidebarLogout;
    final icon = Icon(widget.icon, size: 16, color: color, semanticLabel: widget.collapsed ? widget.label : null);

    final tile = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 36,
          decoration: BoxDecoration(
            color: _hovered ? widget.hoverBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: widget.collapsed
              ? Center(child: icon)
              : Row(
                  children: [
                    icon,
                    const SizedBox(width: AppSpacing.sm),
                    // Remplace le style ambiant en entier : on part de lui pour garder la police du thème.
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 140),
                        style: DefaultTextStyle.of(context).style.merge(AppTextStyles.navItem.copyWith(color: color)),
                        child: Text(widget.label, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
    final button = Semantics(container: true, button: true, child: tile);
    return widget.collapsed ? Tooltip(message: widget.label, excludeFromSemantics: true, child: button) : button;
  }
}

// ─── Dot Painter ──────────────────────────────────────────────────────────────

class _SidebarDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.sidebarDots;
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
