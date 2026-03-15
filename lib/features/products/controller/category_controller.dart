import 'package:mepov/cores/models/category.dart';
import 'package:mepov/cores/request/category_request.dart';

class CategoryController {
  final _request = CategoryRequest();
  List<Category>? _cache;

  Future<List<Category>> getAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) return List.unmodifiable(_cache!);
    _cache = await _request.getAll(order: 'name ASC');
    return List.unmodifiable(_cache!);
  }

  Future<void> create(String name, int colorIndex) async {
    await _request.store({'name': name.trim(), 'colorIndex': colorIndex});
    _cache = null;
  }

  Future<void> update(Category category) async {
    await _request.update(category.id, category.toMap());
    _cache = null;
  }

  Future<void> delete(int id) async {
    await _request.delete(id);
    await _request.rawExecute('UPDATE products SET categoryId = 0 WHERE categoryId = $id');
    _cache = null;
  }
}
