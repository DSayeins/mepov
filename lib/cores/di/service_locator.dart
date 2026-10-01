import 'package:get_it/get_it.dart';
import 'package:mepov/cores/di/modules/backup_module.dart';
import 'package:mepov/cores/di/modules/cashier_module.dart';
import 'package:mepov/cores/di/modules/cart_module.dart';
import 'package:mepov/cores/di/modules/credit_module.dart';
import 'package:mepov/cores/di/modules/dashboard_module.dart';
import 'package:mepov/cores/di/modules/expense_category_module.dart';
import 'package:mepov/cores/di/modules/expense_module.dart';
import 'package:mepov/cores/di/modules/payment_module.dart';
import 'package:mepov/cores/di/modules/client_module.dart';
import 'package:mepov/cores/di/modules/auth_module.dart';
import 'package:mepov/cores/di/modules/core_module.dart';
import 'package:mepov/cores/di/modules/first_setup_module.dart';
import 'package:mepov/cores/di/modules/launch_module.dart';
import 'package:mepov/cores/di/modules/sync_module.dart';
import 'package:mepov/cores/di/modules/transfer_module.dart';
import 'package:mepov/cores/di/modules/log_module.dart';
import 'package:mepov/cores/di/modules/promotion_module.dart';
import 'package:mepov/cores/di/modules/recipient_module.dart';
import 'package:mepov/cores/di/modules/user_module.dart';
import 'package:mepov/cores/di/modules/movement_module.dart';
import 'package:mepov/cores/di/modules/product_module.dart';
import 'package:mepov/cores/di/modules/sale_module.dart';
import 'package:mepov/cores/di/modules/server_module.dart';
import 'package:mepov/cores/services/local_database_service.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  final db = await LocalDatabaseService.db;

  registerCore(sl, db: db);
  registerFirstSetup(sl, db);
  registerLaunch(sl, db);
  registerServer(sl, db);
  registerProduct(sl, db);
  registerMovement(sl, db);
  registerCart(sl);
  registerSale(sl, db);
  registerClient(sl, db);
  registerCredit(sl, db);
  registerPayment(sl, db);
  registerDashboard(sl, db);
  registerCashier(sl, db);
  registerExpense(sl, db);
  registerExpenseCategory(sl, db);
  registerSync(sl, db);
  registerTransfer(sl, db);
  registerUser(sl, db);
  registerRecipient(sl, db);
  registerLog(sl, db);
  registerPromotion(sl, db);
  registerBackup(sl, db);
  registerAuth(sl, db);
}
