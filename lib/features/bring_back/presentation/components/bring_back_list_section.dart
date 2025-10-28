import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/features/bring_back/presentation/bloc/bring_back_bloc.dart';

class BringBackListSection extends StatelessWidget {
  const BringBackListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.simpleCurrency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return Expanded(
      child: BlocConsumer<BringBackBloc, BringBackState>(
        builder: (context, state) {
          List<BringBack> bringBacks = [];

          if (state is BringBackFetchList) {
            bringBacks = state.bringBacks;
          }

          if (state is BringBackSearchState) {
            bringBacks = state.bringBacks;
          }

          return bringBacks.isEmpty
              ? Center(
                  child: Text(AppText.noDataFound),
                )
              : ListView.builder(
                  itemBuilder: (context, index) {
                    final bringBack = bringBacks[index];

                    return Container(
                      margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                      decoration: const BoxDecoration(
                        border: Border.fromBorderSide(BorderSide(width: 2)),
                      ),
                      child: ListTile(
                        title: Text(
                          "Article: ${bringBack.productName} (${bringBack.productDesc})",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bringBack.description),
                            Text("Quantité: ${bringBack.quantity}"),
                            Text("Montant: ${formatter.format(bringBack.amount)}"),
                            Text("Date: ${DateFormat("yy-MM-dd HH:mm:ss").format(bringBack.date)}")
                          ],
                        ),
                      ),
                    );
                  },
                  itemCount: bringBacks.length,
                );
        },
        listener: (context, state) {},
      ),
    );
  }
}
