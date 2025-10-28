import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/features/_bloc/best_seller/best_seller_bloc.dart';

class BestSellerSection extends StatelessWidget {
  const BestSellerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("10 meilleurs vente", style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Expanded(
                child: BlocConsumer<BestSellerBloc, BestSellerState>(
              builder: (context, state) {
                List<BestSeller> bestSellers = [];

                if (state is BestSellerDisplay) {
                  bestSellers = state.bestSellers;
                }

                return bestSellers.isEmpty
                    ? Center(child: Text(AppText.noDataFound))
                    : ListView.builder(
                        itemBuilder: (context, index) {
                          final bestSeller = bestSellers[index];
                          return Container(
                            margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                            decoration: const BoxDecoration(
                              border: Border.fromBorderSide(BorderSide(width: 2)),
                            ),
                            child: ListTile(
                              title: Text(
                                "${bestSeller.name} (${bestSeller.description})",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text("${bestSeller.quantity}"),
                            ),
                          );
                        },
                        itemCount: bestSellers.length,
                      );
              },
              listener: (context, state) {},
            )),
          ],
        ),
      ),
    );
  }
}
