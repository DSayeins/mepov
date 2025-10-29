import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/_shared/components/text_no_data_found.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_payment_list_item.dart';

class CashRegisterPaymentSection extends StatelessWidget {
  const CashRegisterPaymentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        border: Border.fromBorderSide(BorderSide()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Gains", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          Expanded(
            child: BlocBuilder<CashRegisterBloc, CashRegisterState>(
              builder: (context, state) {
                List<Payment> payments = [];

                if (state is CashRegisterGetSpendsAndPaymentState) {
                  payments = state.payments;
                }

                return payments.isEmpty
                    ? const TextNoDataFound()
                    : ListView.builder(
                        itemCount: payments.length,
                        itemBuilder: (context, index) {
                          var payment = payments[index];
                          return Container(
                            margin: EdgeInsets.only(top: index > 0 ? 20 : 0),
                            decoration: const BoxDecoration(
                              border:
                                  Border.fromBorderSide(BorderSide(width: 2)),
                            ),
                            child: CashRegisterPaymentListItem(
                              payment: payment,
                              index: index,
                            ),
                          );
                        },
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}
