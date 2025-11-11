import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/models/sale_product.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';
import 'package:mepov/features/sale/product/view/components/sale_product_list_view.dart';

class SaleProductScreen extends StatefulWidget {
  const SaleProductScreen({super.key});

  @override
  State<SaleProductScreen> createState() => _SaleProductScreenState();
}

class _SaleProductScreenState extends State<SaleProductScreen> {
  List<SaleProduct> products = [];
  final searchController = TextEditingController();

  @override
  void dispose() {
    super.dispose();

    searchController.dispose();
  }

  @override
  void initState() {
    super.initState();
    context.read<SaleProductBloc>().add(SaleProductInit());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LargeTitle(text: "Liste des produits"),
          Height(),
          SizedBox(
            child: TextFormField(
              controller: searchController,
              decoration: customInputDecoration(
                label: "Recherche",
                suffixIcon: IconButton(
                  onPressed: () {
                    context.read<SaleProductBloc>().add(SaleProductSearch(''));
                    searchController.text = '';
                  },
                  icon: Icon(Icons.cancel),
                ),
              ),
              onChanged: (value) {
                context.read<SaleProductBloc>().add(SaleProductSearch(value));
              },
            ),
          ),
          Height(value: 30),
          Expanded(
            child: BlocConsumer<SaleProductBloc, SaleProductState>(
              listener: (context, state) {
                if (state is SaleProductFail) {
                  showDialog(
                    context: context,
                    builder: (ctxt) => ErrorDialog(content: state.message),
                  );
                }
              },
              builder: (context, state) {
                if (state is SaleProductLoad) {
                  return CustomCircBar();
                }

                if (state is SaleProductProvideData) {
                  products = state.products;
                }

                return products.isEmpty
                    ? TextNoDataFound()
                    : SaleProductListView(products: products);
              },
            ),
          )
        ],
      ),
    );
  }
}
