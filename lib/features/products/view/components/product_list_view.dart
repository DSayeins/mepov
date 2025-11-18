import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/products/view/components/product_list_item.dart';
import 'package:mepov/features/products/view/components/product_search_form.dart';

class ProductListView extends StatefulWidget {
  const ProductListView({super.key});

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  List<Product> products = [];

  final pageKey = PageStorageKey("product-list");

  @override
  void initState() {
    context.read<ProductBloc>().add(ProductInit());
    super.initState();
  }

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
            children: [
              ProductSearchForm(),
              const Height(value: 25),
              Expanded(
                child: BlocConsumer<ProductBloc, ProductState>(
                  listener: (context, state) {
                    if (state is ProductFail) {
                      showDialog(
                        context: context,
                        builder: (context) =>
                            ErrorDialog(content: state.message),
                      );
                    }

                    if (state is ProductDeleteSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        successSnackbar(message: AppText.productDeleted),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is ProductLoad) {
                      return const CustomCircBar();
                    }

                    if (state is ProductProvideData) {
                      products = state.products;
                    }

                    return products.isEmpty
                        ? TextNoDataFound()
                        : ListView.builder(
                            key: pageKey,
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              var product = products[index];
                              return ProductListItem(
                                product: product,
                                index: index,
                              );
                            },
                          );
                  },
                ),
              ),
            ],
          )),
    );
  }
}
