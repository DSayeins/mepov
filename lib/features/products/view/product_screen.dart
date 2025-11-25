import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/products/view/components/product_create_form.dart';
import 'package:mepov/features/products/view/components/product_list_item.dart';
import 'package:mepov/features/products/view/components/product_search_form.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.user});

  final User user;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<Product> products = [];

  final pageKey = PageStorageKey("product-list");

  User get user => widget.user;

  @override
  void initState() {
    context.read<ProductBloc>().add(ProductInit());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Background(
            child: Row(
              children: [
                const LargeTitle(text: "Liste des produits"),
                Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog(context: context, builder: (context) => const ProductCreateForm());
                      },
                      label: Text('Ajouter'),
                      icon: Icon(Icons.add),
                    ),
                    Width(),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<ProductBloc>().add(ProductExportExcel(products));
                      },
                      label: Text('Export excel'),
                      icon: Icon(FontAwesomeIcons.fileExcel),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Height(),
          Expanded(
            child: Background(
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
                            builder: (context) => ErrorDialog(content: state.message),
                          );
                        } else if (state is ProductDeleteSuccess) {
                          ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.productDeleted));
                        } else if (state is ProductExportSuccess) {
                          ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.exportSuccess));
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
                                  return ProductListItem(user: user, product: product, index: index);
                                },
                              );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
