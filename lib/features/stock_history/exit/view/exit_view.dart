import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/features/stock_history/exit/view/bloc/exit_bloc.dart';
import 'package:mepov/features/stock_history/exit/view/components/exit_list_view.dart';

class ExitView extends StatefulWidget {
  const ExitView({super.key, required this.stockId});

  final int stockId;

  @override
  State<ExitView> createState() => _ExitViewState();
}

class _ExitViewState extends State<ExitView> {
  List<Exit> exits = [];

  int get stockId => widget.stockId;

  @override
  void initState() {
    super.initState();
    context.read<ExitBloc>().add(ExitInit(stockId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExitBloc, ExitState>(
      listener: (context, state) {
        if (state is ExitSuccess) {
          ScaffoldMessenger.of(context)
              .showSnackBar(successSnackbar(message: AppText.exitDeleted));

          context.read<ExitBloc>().add(ExitInit(stockId));
        } else if (state is ExitFail) {
          showDialog(
            context: context,
            builder: (ctx) => ErrorDialog(content: state.message),
          );
        }
      },
      builder: (context, state) {
        if (state is ExitLoad) {
          return CustomCircBar();
        } else if (state is ExitProvideData) {
          exits = state.exits;
        }

        return exits.isEmpty ? TextNoDataFound() : ExitListView(exits: exits);
      },
    );
  }
}
