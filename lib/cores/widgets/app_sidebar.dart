part of 'app_shell.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Container(
      width: 224,
      color: AppColors.bgSurface,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              children: [
                _buildSection(context, AppTexts.navSectionPrincipal, [
                  _NavItem(Icons.dashboard_outlined, AppTexts.navDashboard, AppRoutes.home),
                  _NavItem(Icons.inventory_2_outlined, AppTexts.navProducts, AppRoutes.products),
                  _NavItem(Icons.point_of_sale_outlined, AppTexts.navSales, AppRoutes.sales),
                ], location),
                _buildSection(context, AppTexts.navSectionFinances, [
                  _NavItem(Icons.credit_card_outlined, AppTexts.navCredits, AppRoutes.credits),
                  _NavItem(Icons.receipt_long_outlined, AppTexts.navExpenses, AppRoutes.expenses),
                  _NavItem(Icons.account_balance_wallet_outlined, AppTexts.navCashierHistory, AppRoutes.cashier),
                ], location),
                _buildSection(context, AppTexts.navSectionAdmin, [
                  _NavItem(Icons.people_outline_rounded, AppTexts.navUsers, AppRoutes.users),
                ], location),
              ],
            ),
          ),
          _buildLogout(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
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
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.5),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(AppTexts.appName, style: AppTextStyles.h3),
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
          child: Text(title.toUpperCase(), style: AppTextStyles.overline),
        ),
        ...items.map((item) => _buildNavTile(context, item, location)),
      ],
    );
  }

  Widget _buildNavTile(BuildContext context, _NavItem item, String location) {
    final isActive = location == item.route;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: () => context.go(item.route),
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: isActive ? AppColors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 17, color: isActive ? AppColors.accent : AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  item.label,
                  style: isActive
                      ? AppTextStyles.bodyMedium.copyWith(color: AppColors.accent, fontSize: 13)
                      : AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? AppColors.accent : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogout(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: InkWell(
        onTap: () => context.read<AuthBloc>().add(LogoutRequested()),
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              const Icon(Icons.logout_rounded, size: 17, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                AppTexts.navLogout,
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.label, this.route);

  final IconData icon;
  final String label;
  final String route;
}
