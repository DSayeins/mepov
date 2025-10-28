import 'package:mepov/cores/config/database/mysql_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mysql_client/exception.dart';

class Request extends MysqlConfig {
  final String _table;

  Request(this._table);

  Future<List<Map<String, dynamic>>> getAll({
    List<String> tables = const [],
    List<String> columns = const [],
    String? conditions,
    String? orderBy,
    String? groupBy,
    int? limits,
    List<String>? innerJoins,
    Map<String, dynamic>? params,
  }) async {
    try {
      final con = await init();

      final columnsValue = columns.isNotEmpty ? columns.join(',') : '*';

      String query = 'select $columnsValue from $_table';

      if (tables.isNotEmpty) {
        query += ", ${tables.join(',')}";
      }

      if (innerJoins != null) {
        query += ' ${innerJoins.join(' ')}';
      }

      if (conditions != null) {
        query += ' where $conditions';
      }

      if (orderBy != null) {
        query += ' order by $orderBy';
      }

      if (limits != null) {
        query += ' limit $limits';
      }

      if (groupBy != null) {
        query += ' group by $groupBy';
      }

      final result = params == null
          ? await con.execute(query)
          : await con.execute(query, params);

      await con.close();
      final rows = result.rows;
      return rows.map<Map<String, dynamic>>((row) => row.assoc()).toList();
    } on MySQLException catch (e) {
      throw CustomException(message: e.message);
    }
  }

  Future<Map<String, dynamic>?> getOne({
    List<String> tables = const [],
    List<String> columns = const [],
    List<String>? innerJoins,
    String? conditions,
    String? orderBy,
    Map<String, dynamic>? params,
  }) async {
    try {
      final con = await init();

      final columnsValue = columns.isNotEmpty ? columns.join(',') : '*';

      String query = 'select $columnsValue from $_table';

      if (tables.isNotEmpty) {
        query += ", ${tables.join(',')}";
      }

      if (innerJoins != null) {
        query += ' ${innerJoins.join(' ')}';
      }

      if (conditions != null) {
        query += ' where $conditions';
      }

      if (orderBy != null) {
        query += ' order by $orderBy';
      }

      final result = params == null
          ? await con.execute(query)
          : await con.execute(query, params);

      await con.close();
      final rows = result.rows;

      if (rows.isEmpty) {
        return null;
      }

      return rows.first.assoc();
    } on MySQLException catch (e) {
      throw CustomException(message: e.message);
    }
  }

  Future<void> store({
    required List<String> columns,
    required Map<String, dynamic> params,
  }) async {
    try {
      final con = await init();

      final values = columns.join(', ');

      String query = 'insert into $_table set $values';

      await con.execute(query, params);

      await con.close();
    } on MySQLException catch (e) {
      throw CustomException(message: e.message);
    }
  }

  Future<void> update({
    required List<String> columns,
    required String condition,
    required Map<String, dynamic> params,
  }) async {
    try {
      final con = await init();

      final columnToString = columns.join(', ');

      String query = 'update $_table set $columnToString where $condition';

      await con.execute(query, params);

      await con.close();
    } on MySQLException catch (e) {
      throw CustomException(message: e.message);
    }
  }

  Future<void> delete({
    required String condition,
    required Map<String, dynamic> params,
  }) async {
    try {
      final con = await init();

      String query = 'delete from $_table where $condition';

      await con.execute(query, params);

      await con.close();
    } on MySQLException catch (e) {
      throw CustomException(message: e.message);
    }
  }
}
