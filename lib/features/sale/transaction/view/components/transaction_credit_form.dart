import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';
import 'package:mepov/features/sale/transaction/view/bloc/transaction_bloc.dart';

class TransactionCreditForm extends StatefulWidget {
  const TransactionCreditForm({super.key, required this.amount});

  final int amount;

  @override
  State<TransactionCreditForm> createState() => _TransactionCreditFormState();
}

class _TransactionCreditFormState extends State<TransactionCreditForm> {
  final clientController = TextEditingController();
  final brutController = TextEditingController();
  final discountController = TextEditingController();
  final netController = TextEditingController();

  final formkey = GlobalKey<FormState>();

  List<Customer> customers = [];
  Customer? selectedCustomer;
  int get amount => widget.amount;
  bool process = false;

  @override
  void initState() {
    super.initState();

    context.read<TransactionBloc>().add(TransactionGetCustomers());
    brutController.text = Convert.intToCurrency(amount);
    netController.text = Convert.intToCurrency(amount);
  }

  @override
  void dispose() {
    super.dispose();

    clientController.dispose();
    brutController.dispose();
    discountController.dispose();
    netController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Crédit"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 900,
          height: 500,
          child: Form(
            key: formkey,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(border: Border.all()),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MediumTitle(text: "Liste des clients"),
                        Height(),
                        SizedBox(
                          child: TextFormField(
                            decoration:
                                customInputDecoration(label: "Recherche"),
                          ),
                        ),
                        Height(),
                        Expanded(
                          child:
                              BlocConsumer<TransactionBloc, TransactionState>(
                            listener: (context, state) {},
                            builder: (context, state) {
                              if (state is TransactionProvideCustomers) {
                                customers = state.customers;
                              }

                              return customers.isEmpty
                                  ? TextNoDataFound()
                                  : ListView.builder(
                                      itemCount: customers.length,
                                      itemBuilder: (context, index) {
                                        final customer = customers[index];

                                        return Container(
                                          padding: const EdgeInsets.all(12),
                                          margin: EdgeInsets.only(
                                              top: index > 0 ? 10 : 0),
                                          decoration: BoxDecoration(
                                              border: Border.all()),
                                          child: Row(
                                            children: [
                                              CustomCell(
                                                  title: "Nom complet",
                                                  value: customer.fullname),
                                              CustomCell(
                                                  title: "Phone",
                                                  value: customer.phone),
                                              IconButton(
                                                onPressed: customer ==
                                                        selectedCustomer
                                                    ? null
                                                    : () {
                                                        setState(() {
                                                          selectedCustomer =
                                                              customer;
                                                        });

                                                        clientController.text =
                                                            customer.fullname;
                                                      },
                                                icon: Icon(Icons.add),
                                              )
                                            ],
                                          ),
                                        );
                                      },
                                    );
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Width(),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(border: Border.all()),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: clientController,
                          decoration: customInputDecoration(label: "Client"),
                          readOnly: true,
                        ),
                        Spacer(),
                        TextFormField(
                          controller: brutController,
                          decoration:
                              customInputDecoration(label: "Montant brut"),
                          readOnly: true,
                        ),
                        Height(),
                        TextFormField(
                          controller: discountController,
                          decoration: customInputDecoration(label: "Réduction"),
                          onChanged: (value) {
                            if (value.isNotEmpty) {
                              final intValue = Convert.currencyToInt(value);

                              if (intValue > amount) {
                                discountController.text = "";
                                netController.text =
                                    Convert.intToCurrency(amount);

                                showDialog(
                                  context: context,
                                  builder: (ctx) => ErrorDialog(
                                      content:
                                          "Le montant de la remise est supérieur au montant de la vente."),
                                );

                                return;
                              }

                              final netValue = amount - intValue;

                              discountController.value = TextEditingValue(
                                text: Convert.intToCurrency(intValue),
                                selection: TextSelection.collapsed(
                                  offset:
                                      Convert.intToCurrency(intValue).length -
                                          4,
                                ),
                              );

                              netController.text =
                                  Convert.intToCurrency(netValue);
                            } else {
                              netController.text =
                                  Convert.intToCurrency(amount);
                            }
                          },
                        ),
                        Height(),
                        TextFormField(
                          controller: netController,
                          decoration:
                              customInputDecoration(label: "Montant net"),
                          readOnly: true,
                        ),
                        Height(),
                        BlocConsumer<SaleBloc, SaleState>(
                          listener: (context, state) {
                            if (state is SaleSuccess) {
                              discountController.clear();
                              context.read<CartBloc>().add(CartEmpty());
                              context
                                  .read<SaleProductBloc>()
                                  .add(SaleProductInit());
                              Navigator.pop(context);
                            } else if (state is SaleFail) {
                              showDialog(
                                  context: context,
                                  builder: (ctx) =>
                                      ErrorDialog(content: state.message));
                            }
                          },
                          builder: (context, state) {
                            if (state is SaleProcess) {
                              process = true;
                            }

                            if (state is SaleSuccess) {
                              process = false;
                            }

                            if (state is SaleFail) {
                              process = false;
                            }

                            return FilledButton.icon(
                              onPressed: () {
                                if (formkey.currentState!.validate() &&
                                    selectedCustomer != null) {
                                  final customerId = selectedCustomer!.id;
                                  final discount =
                                      Convert.toint(discountController.text);
                                  final net = Convert.toint(netController.text);
                                  final brut =
                                      Convert.toint(brutController.text);

                                  context.read<SaleBloc>().add(SaleStoreCredit({
                                        'customerId': customerId,
                                        'discount': discount,
                                        'net': net,
                                        'brut': brut,
                                        'paymentType': 'espèce',
                                        'transactionType': 'crédit',
                                      }));
                                } else if (selectedCustomer == null) {
                                  showDialog(
                                      context: context,
                                      builder: (ctx) => ErrorDialog(
                                          content:
                                              "Veuillez choisir un client"));
                                }
                              },
                              label: Text(AppText.save),
                            );
                          },
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
      ],
    );
  }
}
