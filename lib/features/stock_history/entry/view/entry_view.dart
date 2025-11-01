import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/features/stock_history/entry/view/bloc/entry_bloc.dart';
import 'package:mepov/features/stock_history/entry/view/components/entry_list_view.dart';

class EntryView extends StatefulWidget {
  const EntryView({super.key, required this.stockId});
  final int stockId;

  @override
  State<EntryView> createState() => _EntryViewState();
}

class _EntryViewState extends State<EntryView> {
  int get stockId => widget.stockId;

  List<Entry> entries = [];

  @override
  void initState() {
    super.initState();
    context.read<EntryBloc>().add(EntryInit(stockId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EntryBloc, EntryState>(
      listener: (context, state) {
        if (state is EntrySuccess) {
          ScaffoldMessenger.of(context)
              .showSnackBar(successSnackbar(message: AppText.entryDeleted));

          context.read<EntryBloc>().add(EntryInit(stockId));
        }

        if (state is EntryFail) {
          showDialog(
            context: context,
            builder: (ctx) => ErrorDialog(content: state.message),
          );
        }
      },
      builder: (context, state) {
        if (state is EntryLoad) {
          return CustomCircBar();
        }

        if (state is EntryProvideData) {
          entries = state.entries;
        }

        return entries.isEmpty
            ? TextNoDataFound()
            : EntryListView(entries: entries);
      },
    );
  }
}
