import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../test/helpers/v2_database_fixture.dart';

/// Génère une base au format de la version client (108bfbd, v2).
/// Usage : `dart run tool/create_v2_fixture.dart <chemin.db>`
Future<void> main(List<String> args) async {
  if (args.length != 1) {
    throw ArgumentError('Usage : dart run tool/create_v2_fixture.dart <chemin.db>');
  }
  sqfliteFfiInit();
  await createV2Database(args.single);
}
