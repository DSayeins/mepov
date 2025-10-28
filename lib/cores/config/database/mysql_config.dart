import 'package:mysql_client/mysql_client.dart';

class MysqlConfig {
  Future<MySQLConnection> init() async {
    final con = await MySQLConnection.createConnection(
      host: "127.0.0.1",
      port: 3306,
      userName: "root",
      password: "Medicodelab@2021",
      databaseName: "mepov",
      secure: false,
    );

    await con.connect();

    return con;
  }
}
