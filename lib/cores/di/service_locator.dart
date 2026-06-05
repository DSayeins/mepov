import 'package:get_it/get_it.dart';
import 'package:mepov/cores/di/modules/auth_module.dart';
import 'package:mepov/cores/di/modules/cart_module.dart';
import 'package:mepov/cores/di/modules/credit_module.dart';
import 'package:mepov/cores/di/modules/dashboard_module.dart';
import 'package:mepov/cores/di/modules/expense_module.dart';
import 'package:mepov/cores/di/modules/payment_module.dart';
import 'package:mepov/cores/di/modules/client_module.dart';
import 'package:mepov/cores/di/modules/core_module.dart';
import 'package:mepov/cores/di/modules/launch_module.dart';
import 'package:mepov/cores/di/modules/movement_module.dart';
import 'package:mepov/cores/di/modules/product_module.dart';
import 'package:mepov/cores/di/modules/sale_module.dart';
import 'package:mepov/cores/di/modules/server_module.dart';
import 'package:mepov/cores/di/modules/shop_module.dart';
import 'package:mepov/cores/services/local_database_service.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  final db = await LocalDatabaseService.db;

  registerCore(sl);
  registerAuth(sl);
  registerLaunch(sl, db);
  registerServer(sl, db);
  registerShop(sl, db);
  registerProduct(sl, db);
  registerMovement(sl, db);
  registerCart(sl);
  registerSale(sl, db);
  registerClient(sl, db);
  registerCredit(sl, db);
  registerPayment(sl);
  registerDashboard(sl);
  registerExpense(sl, db);
}
