import 'package:mysql_utils/mysql_utils.dart';

class MysqlUtilsConfig {
  static MysqlUtils init() {
    return MysqlUtils(
      settings: MysqlUtilsSettings(
        host: '127.0.0.1',
        port: 3306,
        user: 'root',
        password: 'medicode@1996',
        db: 'mepov',
        secure: false,
      ),
    );
  }
}
