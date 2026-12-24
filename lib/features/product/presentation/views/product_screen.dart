import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_date_filter_bar.dart';
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_filter_chip.dart';
import 'package:mepov/cores/widgets/app_pressable.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/widgets/app_stat_card.dart';
import 'package:mepov/cores/widgets/app_list_tile.dart';
import 'package:mepov/cores/widgets/app_stats_panel.dart';
import 'package:mepov/cores/widgets/app_tab_button.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:mepov/features/product/domain/models/stock_value.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_stats_bloc.dart';
import 'package:uuid/uuid.dart';

part 'product_form_dialog.dart';
part 'product_table.dart';
part 'product_row.dart';
part 'product_stats.dart';

// ─────────────────────────────────────────────
//  PRODUCT SCREEN
// ─────────────────────────────────────────────

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, this.lowStockOnly = false});

  /// Liste ouverte filtrée sur le stock faible (lien du tableau de bord).
  final bool lowStockOnly;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> with SectionMemoryMixin {
  bool get _showStats => recall('products.stats', false);
  set _showStats(bool value) => remember('products.stats', value);

  // Lien du tableau de bord : appliqué à l'ouverture seulement, pas au retour des statistiques.
  late bool _openLowStock = widget.lowStockOnly;

  @override
  void initState() {
    super.initState();
    if (widget.lowStockOnly) _showStats = false;
    context.read<ProductBloc>().add(const LoadProductsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        } else if (state is ProductExported) {
          context.showSnackBar(AppTexts.exportSuccess, type: SnackBarType.success);
        }
      },
      child: Column(
        children: [
          _buildToggleBar(),
          const Divider(height: 1),
          Expanded(
            child: _showStats && sl<UserService>().isAdmin
                ? const _ProductStatsView()
                : _ProductView(lowStockOnly: _openLowStock),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleBar() {
    final isAdmin = sl<UserService>().isAdmin;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      color: AppColors.bgSurface,
      child: Row(
        children: [
          AppTabButton(
            label: AppTexts.productTabList,
            icon: Icons.inventory_2_outlined,
            active: !_showStats,
            onTap: () => setState(() => _showStats = false),
          ),
          if (isAdmin) ...[
            const SizedBox(width: AppSpacing.xs),
            AppTabButton(
              label: AppTexts.productTabStats,
              icon: Icons.bar_chart_rounded,
              active: _showStats,
              onTap: () => setState(() {
                _showStats = true;
                _openLowStock = false;
              }),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW — gère la recherche et le cache produits
// ─────────────────────────────────────────────

class _ProductView extends StatefulWidget {
  const _ProductView({required this.lowStockOnly});

  /// Ouvre la liste en stock faible, quels que soient les réglages conservés.
  final bool lowStockOnly;

  @override
  State<_ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<_ProductView> with SectionMemoryMixin {
  String get _searchQuery => recall('products.query', '');
  set _searchQuery(String value) => remember('products.query', value);
  bool get _lowStockOnly => recall('products.lowStock', false);
  set _lowStockOnly(bool value) => remember('products.lowStock', value);
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    if (!widget.lowStockOnly) return;
    _searchQuery = '';
    _lowStockOnly = true;
  }

  void _onProductsUpdated(List<Product> products) {
    setState(() => _products = products);
  }

  @override
  Widget build(BuildContext context) {
    final lowStockCount = _products.where((p) => p.isLowStock).length;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductHeader(
            searchQuery: _searchQuery,
            products: _products,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
          ),
          const SizedBox(height: AppSpacing.md),
          // Filtre actif : toujours affiché, pour pouvoir le retirer quand plus rien n'est en alerte.
          if (lowStockCount > 0 || _lowStockOnly)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _ProductFilterChip(
                label: AppTexts.productStatsLowStock,
                count: lowStockCount,
                active: _lowStockOnly,
                color: AppColors.warning,
                onTap: () => setState(() => _lowStockOnly = !_lowStockOnly),
              ),
            ),
          Expanded(
            child: _ProductContent(
              searchQuery: _searchQuery,
              lowStockOnly: _lowStockOnly,
              onProductsUpdated: _onProductsUpdated,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.searchQuery, required this.products, required this.onSearchChanged});

  final String searchQuery;
  final List<Product> products;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.productTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Builder(
              builder: (_) {
                final total = products.length;
                final visible = searchQuery.isEmpty
                    ? total
                    : products.where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase())).length;
                final label = searchQuery.isEmpty
                    ? '$total article${total != 1 ? 's' : ''}'
                    : '$visible sur $total article${total != 1 ? 's' : ''}';
                return Text(label, style: AppTextStyles.bodySm);
              },
            ),
          ],
        ),
        const Spacer(),
        AppSearchField(query: searchQuery, onChanged: onSearchChanged),
        const SizedBox(width: AppSpacing.sm),
        AppRefreshButton(onTap: () => context.read<ProductBloc>().add(const LoadProductsRequested())),
        const SizedBox(width: AppSpacing.sm),
        BlocBuilder<ProductBloc, ProductState>(
          buildWhen: (_, s) =>
              s is ProductLoaded || s is ProductExporting || s is ProductExported || s is ProductInitial,
          builder: (context, state) {
            final isExporting = state is ProductExporting;
            return OutlinedButton.icon(
              onPressed: (!isExporting && products.isNotEmpty)
                  ? () => context.read<ProductBloc>().add(ExportProductsRequested(products))
                  : null,
              icon: isExporting
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.5))
                  : const Icon(Icons.download_rounded, size: 16),
              label: const Text(AppTexts.export),
            );
          },
        ),
        const SizedBox(width: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => _ProductFormDialog.show(context),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppTexts.add),
        ),
      ],
    );
  }
}
