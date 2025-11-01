import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock/presentation/bloc/stock_bloc.dart';
import 'package:mepov/features/stock/presentation/components/stock_list_item.dart';

class StockListView extends StatefulWidget {
  const StockListView({super.key});

  @override
  State<StockListView> createState() => _StockListViewState();
}

class _StockListViewState extends State<StockListView> {
  List<StockData> stocks = [];

  @override
  void initState() {
    context.read<StockBloc>().add(StockGetList());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const LargeTitle(text: "Liste des stocks"),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<StockBloc>().add(StockExportToExcel()),
                  label: Text("Exporter vers excel"),
                  icon: Icon(FontAwesomeIcons.fileExcel),
                )
              ],
            ),
            const Height(),
            Expanded(
              child: BlocConsumer<StockBloc, StockState>(
                builder: (context, state) {
                  if (state is StockLoad) {
                    return const CustomCircBar();
                  }

                  if (state is StockProvideData) {
                    stocks = state.stocks;
                  }

                  return stocks.isEmpty
                      ? Center(
                          child: Text(AppText.noDataFound),
                        )
                      : ListView.builder(
                          itemCount: stocks.length,
                          itemBuilder: (context, index) {
                            var stock = stocks[index];

                            return StockListItem(
                              stockData: stock,
                              index: index,
                            );
                          },
                        );
                },
                listener: (context, state) {
                  if (state is StockError) {
                    showDialog(
                      context: context,
                      builder: (context) => ErrorDialog(content: state.message),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
