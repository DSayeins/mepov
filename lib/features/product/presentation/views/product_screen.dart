import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:uuid/uuid.dart';

part 'product_form_dialog.dart';
part 'product_table.dart';
part 'product_row.dart';

// ─────────────────────────────────────────────
//  PRODUCT SCREEN
// ─────────────────────────────────────────────

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  @override
  void initState() {
    super.initState();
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
      child: const _ProductView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW — gère la recherche et le cache produits
// ─────────────────────────────────────────────

class _ProductView extends StatefulWidget {
  const _ProductView();

  @override
  State<_ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<_ProductView> {
  String _searchQuery = '';
  List<Product> _products = [];

  void _onProductsUpdated(List<Product> products) {
    setState(() => _products = products);
  }

  @override
  Widget build(BuildContext context) {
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
          Expanded(
            child: _ProductContent(searchQuery: _searchQuery, onProductsUpdated: _onProductsUpdated),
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
