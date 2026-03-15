import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/customer/view/components/customer_create_form.dart';
import 'package:mepov/features/customer/view/components/customer_list_view.dart';

// ─────────────────────────────────────────────
//  CUSTOMER SCREEN — Modern Design
// ─────────────────────────────────────────────

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> with NotificationMixin<CustomerScreen> {
  bool _isSearching = false;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    context.read<CustomerBloc>().add(const CustomerInit());
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      header: ScreenHeader(
        title: 'Clients',
        subtitle: _buildSubtitle(),
        icon: FontAwesomeIcons.users,
        actions: [_buildViewToggle(), _buildAddButton()],
      ),
      body: Column(
        children: [
          AppSearchBar(
            onChanged: (query) {
              setState(() {
                _isSearching = query.isNotEmpty;
              });
              context.read<CustomerBloc>().add(CustomerSearch(query));
            },
            onClear: () {
              setState(() {
                _isSearching = false;
              });
              context.read<CustomerBloc>().add(const CustomerSearch(''));
            },
            hint: 'Rechercher un client...',
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return BlocBuilder<CustomerBloc, CustomerState>(
      builder: (context, state) {
        int count = 0;
        if (state is CustomerLoaded) {
          count = state.customers.length;
        }
        return Text(
          '$count client${count > 1 ? 's' : ''}',
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        );
      },
    );
  }

  Widget _buildViewToggle() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ToggleBtn(
              icon: FontAwesomeIcons.tableCellsLarge,
              active: _isGridView,
              onTap: () => setState(() => _isGridView = true),
            ),
            _ToggleBtn(
              icon: FontAwesomeIcons.list,
              active: !_isGridView,
              onTap: () => setState(() => _isGridView = false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return ActionButton(
      label: 'Ajouter',
      icon: FontAwesomeIcons.plus,
      onPressed: () {
        showDialog(
          context: context,
          builder: (ctx) => const CustomerCreateForm(),
        );
      },
      size: ActionButtonSize.small,
    );
  }

  Widget _buildContent() {
    return BlocConsumer<CustomerBloc, CustomerState>(
      listenWhen: (_, current) =>
          current is CustomerError ||
          current is CustomerCreated ||
          current is CustomerUpdated ||
          current is CustomerDeleted,
      buildWhen: (_, current) =>
          current is CustomerLoading ||
          current is CustomerLoaded ||
          current is CustomerError,
      listener: (context, state) {
        if (state is CustomerError) {
          showError(state.message);
        } else if (state is CustomerCreated) {
          showSuccess(AppTexts.customerRegistered);
        } else if (state is CustomerUpdated) {
          showSuccess(AppTexts.customerUpdated);
        } else if (state is CustomerDeleted) {
          showSuccess(AppTexts.customerDeleted);
        }
      },
      builder: (context, state) {
        return ContentSwitcher<Customer>(
          data: state is CustomerLoaded ? state.customers : [],
          isLoading: state is CustomerLoading,
          error: state is CustomerError ? state.message : null,
          emptyMessage: _isSearching ? 'Aucun résultat' : AppTexts.noData,
          onBuildSuccess: (customers) => CustomerListView(customers: customers, isGrid: _isGridView),
          onRetry: () {
            context.read<CustomerBloc>().add(const CustomerRefresh());
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  TOGGLE BUTTON
// ─────────────────────────────────────────────

class _ToggleBtn extends StatelessWidget {
  const _ToggleBtn({required this.icon, required this.active, required this.onTap});
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 11, color: active ? Colors.white : AppColors.textMuted),
        ),
      ),
    );
  }
}
