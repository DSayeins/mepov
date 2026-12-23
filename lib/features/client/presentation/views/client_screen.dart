import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/client/presentation/views/client_form_dialog.dart';

part 'client_table.dart';

// ─────────────────────────────────────────────
//  CLIENT SCREEN
// ─────────────────────────────────────────────

class ClientScreen extends StatefulWidget {
  const ClientScreen({super.key});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ClientBloc>().add(const LoadClientsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientBloc, ClientState>(
      listener: (context, state) {
        if (state is ClientFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        } else if (state is ClientOperationSuccess) {
          context.read<ClientBloc>().add(const LoadClientsRequested());
        }
      },
      child: const _ClientView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _ClientView extends StatefulWidget {
  const _ClientView();

  @override
  State<_ClientView> createState() => _ClientViewState();
}

class _ClientViewState extends State<_ClientView> with SectionMemoryMixin {
  String get _searchQuery => recall('clients.query', '');
  set _searchQuery(String value) => remember('clients.query', value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ClientHeader(searchQuery: _searchQuery, onSearchChanged: (q) => setState(() => _searchQuery = q)),
          const SizedBox(height: AppSpacing.xl),
          Expanded(child: _ClientContent(searchQuery: _searchQuery)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _ClientHeader extends StatelessWidget {
  const _ClientHeader({required this.searchQuery, required this.onSearchChanged});

  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.clientTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<ClientBloc, ClientState>(
              buildWhen: (_, curr) => curr is ClientLoaded || curr is ClientLoading,
              builder: (context, state) {
                if (state is! ClientLoaded) return Text('—', style: AppTextStyles.bodySm);
                final total = state.clients.length;
                final visible = searchQuery.isEmpty
                    ? total
                    : state.clients
                          .where(
                            (c) =>
                                c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                                (c.phone?.contains(searchQuery) ?? false),
                          )
                          .length;
                final label = searchQuery.isEmpty
                    ? '$total client${total != 1 ? 's' : ''}'
                    : '$visible sur $total client${total != 1 ? 's' : ''}';
                return Text(label, style: AppTextStyles.bodySm);
              },
            ),
          ],
        ),
        const Spacer(),
        AppSearchField(query: searchQuery, onChanged: onSearchChanged),
        const SizedBox(width: AppSpacing.sm),
        AppRefreshButton(onTap: () => context.read<ClientBloc>().add(const LoadClientsRequested())),
        const SizedBox(width: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => ClientFormDialog.show(context),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppTexts.add),
        ),
      ],
    );
  }
}
