import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/_shared/components/add_button.dart';
import 'package:mepov/features/_shared/components/custom_circ_bar.dart';
import 'package:mepov/features/_shared/components/custom_error_handling_dialog.dart';
import 'package:mepov/features/_shared/components/excel_button.dart';
import 'package:mepov/features/_shared/components/height.dart';
import 'package:mepov/features/_shared/components/large_title.dart';
import 'package:mepov/features/products/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/products/presentation/components/product_add_screen.dart';
import 'package:mepov/features/products/presentation/components/product_list_item.dart';

class ProductList extends StatefulWidget {
  const ProductList({super.key});

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  List<Product> products = [];

  @override
  void initState() {
    context.read<ProductBloc>().add(ProductFetchAllEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LargeTitle(text: "Liste des produits"),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AddButton(
                        action: () {
                          showDialog(context: context, builder: (context) => const ProductAddScreen());
                        },
                      ),
                      ExcelButton(
                        action: () {},
                      ),
                    ],
                  )
                ],
              ),
              const Height(value: 10),
              Expanded(
                child: BlocConsumer<ProductBloc, ProductState>(
                  builder: (context, state) {
                    if (state is ProductListLoaded) {
                      return const CustomCircBar();
                    }

                    if (state is ProductDisplayList) {
                      products = state.products;
                    }

                    return products.isEmpty
                        ? Center(child: Text(AppText.noDataFound))
                        : ListView.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              var product = products[index];
                              return ProductListItem(
                                product: product,
                                index: index + 1,
                              );
                            },
                          );
                  },
                  listener: (context, state) {
                    if (state is ProductError) {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return CustomErrorHandlingDialog(
                            content: state.message,
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          )),
    );
  }
}
