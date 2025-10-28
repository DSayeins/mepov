import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/_shared/components/custom_circ_bar.dart';
import 'package:mepov/features/_shared/components/custom_error_handling_dialog.dart';
import 'package:mepov/features/_shared/components/excel_button.dart';
import 'package:mepov/features/_shared/components/height.dart';
import 'package:mepov/features/_shared/components/large_title.dart';
import 'package:mepov/features/stocks/presentation/bloc/stock_bloc.dart';
import 'package:mepov/features/stocks/presentation/components/stock_list_item.dart';

class StockList extends StatefulWidget {
  const StockList({super.key});

  @override
  State<StockList> createState() => _StockListState();
}

class _StockListState extends State<StockList> {
  List<Stock> stocks = [];

  @override
  void initState() {
    context.read<StockBloc>().add(StockFetchList());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const LargeTitle(text: "Liste des stocks"),
                ExcelButton(action: () {
                  context.read<StockBloc>().add(StockToExcelEvent());
                }),
              ],
            ),
            const Height(value: 10),
            Expanded(
              child: BlocConsumer<StockBloc, StockState>(
                builder: (context, state) {
                  if (state is StockLoad) {
                    return const CustomCircBar();
                  }

                  if (state is StockListData) {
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
                              stock: stock,
                              index: index,
                            );
                          },
                        );
                },
                listener: (context, state) {
                  if (state is StockError) {
                    showDialog(
                        context: context, builder: (context) => CustomErrorHandlingDialog(content: state.message));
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
