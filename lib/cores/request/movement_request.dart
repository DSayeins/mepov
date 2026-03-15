import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/movement.dart';

// ─────────────────────────────────────────────
//  MOVEMENT REQUEST
//  Gestion des mouvements de stock
// ─────────────────────────────────────────────

class MovementRequest extends BaseRequest<Movement> {
  MovementRequest() : super(table: 'movements', fromMap: Movement.fromMap);

  // ───────────────────────────────────────────
  //  GET ALL BY PRODUCT
  // ───────────────────────────────────────────

  Future<List<Movement>> getByProduct(int productId) {
    return getAll(where: {'productId': productId}, order: 'date DESC');
  }

  // ───────────────────────────────────────────
  //  DELETE BY PRODUCT
  // ───────────────────────────────────────────

  Future<void> deleteByProduct(int productId) async {
    await deleteWhere({'productId': productId});
  }
}
