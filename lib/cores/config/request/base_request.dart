import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';

// ─────────────────────────────────────────────
//  BASE REQUEST
//  Classe générique dont héritent toutes les
//  classes de requête à la base de données.
//
//  Usage :
//    class CashierRequest extends BaseRequest<Cashier> {
//      CashierRequest() : super(table: 'cashiers', fromMap: Cashier.fromMap);
//    }
// ─────────────────────────────────────────────

abstract class BaseRequest<T> {
  BaseRequest({required this.table, required this.fromMap});

  /// Nom de la table en base de données.
  final String table;

  /// Fonction de désérialisation : `Map → T`.
  final T Function(Map<String, dynamic>) fromMap;

  // ─────────────────────────────────────────────
  //  STORE
  // ─────────────────────────────────────────────

  /// Insère un enregistrement et retourne son id.
  Future<int> store(Map<String, dynamic> data) async {
    return run((db) async {
      final id = await db.insert(table: table, insertData: data);
      return int.parse(id.toString());
    });
  }

  /// Insère plusieurs enregistrements en une seule transaction.
  /// Retourne la liste des ids insérés.
  Future<List<int>> storeMany(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return [];
    return runTransaction((db) async {
      final ids = <int>[];
      for (final row in rows) {
        final id = await db.insert(table: table, insertData: row);
        ids.add(int.parse(id.toString()));
      }
      return ids;
    });
  }

  // ─────────────────────────────────────────────
  //  UPDATE
  // ─────────────────────────────────────────────

  /// Met à jour un enregistrement par son id.
  /// Retourne le nombre de lignes affectées.
  Future<int> update(int id, Map<String, dynamic> data) async {
    return run((db) async {
      final affected = await db.update(table: table, updateData: data, where: {'id': id});
      return affected != null ? int.parse(affected.toString()) : 0;
    });
  }

  /// Met à jour tous les enregistrements correspondant à [where].
  /// Retourne le nombre de lignes affectées.
  Future<int> updateWhere(Map<String, dynamic> where, Map<String, dynamic> data) async {
    return run((db) async {
      final affected = await db.update(table: table, updateData: data, where: where);
      return affected != null ? int.parse(affected.toString()) : 0;
    });
  }

  // ─────────────────────────────────────────────
  //  GET ONE
  // ─────────────────────────────────────────────

  /// Retourne un enregistrement par son id.
  /// Lance une [CustomException] si l'enregistrement n'existe pas.
  Future<T> getOne(int id) async {
    return run((db) async {
      final result = await db.getOne(table: table, where: {'id': id});
      if (result == null || (result is Map && result.isEmpty)) {
        throw CustomException(message: 'Enregistrement introuvable (id: $id) dans "$table"');
      }
      return fromMap(rowToMap(result));
    });
  }

  /// Retourne le premier enregistrement correspondant à [where].
  /// Retourne `null` si aucun résultat.
  Future<T?> getFirst({Map<String, dynamic>? where, String? order}) async {
    return run((db) async {
      final result = await db.getOne(
        table: table,
        where: where ?? {},
        order: order,
      );
      if (result == null || (result is Map && result.isEmpty)) return null;
      return fromMap(rowToMap(result));
    });
  }

  /// Retourne le dernier enregistrement inséré (ORDER BY id DESC).
  /// Retourne `null` si la table est vide.
  Future<T?> getLast() => getFirst(order: 'id DESC');

  // ─────────────────────────────────────────────
  //  GET ALL
  // ─────────────────────────────────────────────

  /// Retourne tous les enregistrements correspondant à [where].
  /// [order] : ex. `'created_at DESC'` — défaut `'id ASC'`.
  /// [limit] : nombre max de lignes retournées.
  Future<List<T>> getAll({Map<String, dynamic>? where, String? order, int? limit}) async {
    return run((db) async {
      final result = await db.getAll(table: table, where: where ?? {}, order: order ?? 'id ASC', limit: limit);
      return (result as List).map((row) => fromMap(rowToMap(row))).toList();
    });
  }

  // ─────────────────────────────────────────────
  //  EXISTS / COUNT
  // ─────────────────────────────────────────────

  /// Retourne `true` si un enregistrement avec cet id existe.
  Future<bool> exists(int id) async {
    return await count(where: {'id': id}) > 0;
  }

  /// Retourne le nombre d'enregistrements via SELECT COUNT(*).
  Future<int> count({Map<String, dynamic>? where}) async {
    return run((db) async {
      final hasWhere = where != null && where.isNotEmpty;
      final conditions = hasWhere ? where.entries.map((e) => '${e.key} = ?').join(' AND ') : null;
      final whereClause = conditions != null ? 'WHERE $conditions' : '';
      final params = hasWhere ? where.values.toList() : <dynamic>[];

      final result = await db.query(
        'SELECT COUNT(*) as total FROM $table $whereClause',
        whereValues: params,
      );
      final row = rowToMap((result.rows as List).first);
      return int.parse(row['total'].toString());
    });
  }

  // ─────────────────────────────────────────────
  //  DELETE
  // ─────────────────────────────────────────────

  /// Supprime un enregistrement par son id.
  Future<int> delete(int id) async {
    return run((db) async {
      final affected = await db.delete(table: table, where: {'id': id});
      return affected != null ? int.parse(affected.toString()) : 0;
    });
  }

  /// Supprime tous les enregistrements correspondant à [where].
  Future<int> deleteWhere(Map<String, dynamic> where) async {
    return run((db) async {
      final affected = await db.delete(table: table, where: where);
      return affected != null ? int.parse(affected.toString()) : 0;
    });
  }

  // ─────────────────────────────────────────────
  //  QUERY BRUTE — même type T
  // ─────────────────────────────────────────────

  /// Exécute une requête SQL brute et retourne les lignes mappées en `T`.
  Future<List<T>> rawQuery(String sql, [List<dynamic>? params]) async {
    return run((db) async {
      final result = await db.query(sql, whereValues: params ?? []);
      return (result.rows as List).map((row) => fromMap(rowToMap(row))).toList();
    });
  }

  /// Exécute une requête SQL brute et retourne le premier résultat en `T`, ou `null`.
  Future<T?> rawQueryOne(String sql, [List<dynamic>? params]) async {
    return run((db) async {
      final result = await db.query(sql, whereValues: params ?? []);
      final rows = result.rows as List;
      if (rows.isEmpty) return null;
      return fromMap(rowToMap(rows.first));
    });
  }

  // ─────────────────────────────────────────────
  //  QUERY BRUTE — type R hétérogène
  // ─────────────────────────────────────────────

  /// Exécute une requête SQL brute et retourne les lignes mappées en `R`.
  Future<List<R>> rawQueryAs<R>(
    String sql,
    R Function(Map<String, dynamic>) mapper, [
    List<dynamic>? params,
  ]) async {
    return run((db) async {
      final result = await db.query(sql, whereValues: params ?? []);
      return (result.rows as List).map((row) => mapper(rowToMap(row))).toList();
    });
  }

  /// Exécute une requête SQL brute et retourne le premier résultat en `R`, ou `null`.
  Future<R?> rawQueryOneAs<R>(
    String sql,
    R Function(Map<String, dynamic>) mapper, [
    List<dynamic>? params,
  ]) async {
    return run((db) async {
      final result = await db.query(sql, whereValues: params ?? []);
      final rows = result.rows as List;
      if (rows.isEmpty) return null;
      return mapper(rowToMap(rows.first));
    });
  }

  /// Exécute une requête SQL brute sans retour de données (INSERT/UPDATE/DELETE).
  Future<void> rawExecute(String sql, [List<dynamic>? params]) async {
    await run((db) => db.query(sql, whereValues: params ?? []));
  }

  // ─────────────────────────────────────────────
  //  RUNNER INTERNE
  // ─────────────────────────────────────────────

  /// Exécute [callback] dans une connexion isolée.
  Future<R> run<R>(Future<R> Function(dynamic db) callback) async {
    final db = MysqlUtilsConfig.init();
    try {
      return await callback(db);
    } catch (e, stack) {
      throw CustomException.from(e, stack);
    } finally {
      await db.close();
    }
  }

  /// Exécute [callback] dans une transaction.
  /// Rollback automatique si une erreur survient.
  Future<R> runTransaction<R>(Future<R> Function(dynamic db) callback) async {
    final db = MysqlUtilsConfig.init();
    try {
      await db.startTrans();
      final result = await callback(db);
      await db.commit();
      return result;
    } catch (e, stack) {
      await db.rollback();
      throw CustomException.from(e, stack);
    } finally {
      await db.close();
    }
  }

  // ─────────────────────────────────────────────
  //  HELPERS — accessibles aux sous-classes
  // ─────────────────────────────────────────────

  /// Convertit une row brute (db.getAll / db.query) en `Map<String, dynamic>`.
  /// Les rows sont déjà des Maps (typedAssoc) dans mysql_utils 2.x.
  Map<String, dynamic> rowToMap(dynamic row) => Map<String, dynamic>.from(row as Map);

  /// Alias de [rowToMap] — conservé pour la lisibilité dans les sous-classes
  /// qui appellent db.query() directement.
  Map<String, dynamic> queryRowToMap(dynamic row) => Map<String, dynamic>.from(row as Map);
}
