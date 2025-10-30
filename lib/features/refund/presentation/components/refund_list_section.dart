import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/features/refund/presentation/bloc/refund_bloc.dart';

class RefundListSection extends StatelessWidget {
  const RefundListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.simpleCurrency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return Expanded(
      child: BlocConsumer<RefundBloc, RefundState>(
        builder: (context, state) {
          List<Refund> refunds = [];

          if (state is RefundProvideList) {
            refunds = state.refunds;
          }

          if (state is RefundSearchState) {
            refunds = state.refund;
          }

          return refunds.isEmpty
              ? Center(
                  child: Text(AppText.noDataFound),
                )
              : ListView.builder(
                  itemBuilder: (context, index) {
                    final refund = refunds[index];

                    return Container(
                      margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                      decoration: const BoxDecoration(
                        border: Border.fromBorderSide(BorderSide(width: 2)),
                      ),
                      child: ListTile(
                        title: Text(
                          "Article:",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(refund.description),
                            Text("Quantité: "),
                            Text("Montant: ${formatter.format(refund.amount)}"),
                            Text(
                                "Date: ${DateFormat("yy-MM-dd HH:mm:ss").format(refund.date)}")
                          ],
                        ),
                      ),
                    );
                  },
                  itemCount: refunds.length,
                );
        },
        listener: (context, state) {},
      ),
    );
  }
}
