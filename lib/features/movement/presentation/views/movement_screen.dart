import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';
import 'package:mepov/features/movement/presentation/bloc/movement_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:uuid/uuid.dart';

part 'movement_form_dialog.dart';
part 'movement_header.dart';
part 'movement_tile.dart';
part 'movement_list.dart';
part 'movement_type_style.dart';

// ─────────────────────────────────────────────
//  MOVEMENT SCREEN
// ─────────────────────────────────────────────

class MovementScreen extends StatelessWidget {
  const MovementScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MovementBloc>()..add(LoadMovementsRequested(productId)),
      child: _MovementView(productId: productId),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _MovementView extends StatefulWidget {
  const _MovementView({required this.productId});

  final String productId;

  @override
  State<_MovementView> createState() => _MovementViewState();
}

class _MovementViewState extends State<_MovementView> {
  /// Faux tant qu'aucune liste n'est chargée : l'échec est alors affiché au centre par la liste,
  /// la notification ferait doublon.
  bool _loadedOnce = false;

  String get productId => widget.productId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<MovementBloc, MovementState>(
          listener: (context, state) {
            if (state is MovementLoaded) {
              _loadedOnce = true;
            } else if (state is MovementFailure) {
              if (_loadedOnce) context.showSnackBar(state.message, type: SnackBarType.error);
            } else if (state is MovementExported) {
              context.showSnackBar(AppTexts.exportSuccess);
            }
          },
        ),
        // Après une création ou une modification réussie (Processing → Loading), le stock a changé :
        // les produits sont rechargés pour l'en-tête et la limite de sortie du formulaire.
        BlocListener<MovementBloc, MovementState>(
          listenWhen: (prev, curr) => prev is MovementProcessing && curr is MovementLoading,
          listener: (context, _) => context.read<ProductBloc>().add(const LoadProductsRequested()),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MovementHeader(productId: productId),
            const SizedBox(height: AppSpacing.xl),
            Expanded(child: _MovementList(productId: productId)),
          ],
        ),
      ),
    );
  }
}
