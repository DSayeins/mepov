import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/category.dart';

class CategoryRequest extends BaseRequest<Category> {
  CategoryRequest() : super(table: 'categories', fromMap: Category.fromMap);
}
