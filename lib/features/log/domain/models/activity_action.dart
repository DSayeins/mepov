import 'package:mepov/cores/helpers/app_texts.dart';

enum ActivityAction {
  login,
  logout,
  saleCreated,
  paymentCreated,
  productCreated,
  productUpdated,
  productDeleted,
  userCreated,
  userUpdated,
  userDeleted,
  backupCreated;

  String get label => switch (this) {
    ActivityAction.login          => AppTexts.logActionLogin,
    ActivityAction.logout         => AppTexts.logActionLogout,
    ActivityAction.saleCreated    => AppTexts.logActionSaleCreated,
    ActivityAction.paymentCreated => AppTexts.logActionPaymentCreated,
    ActivityAction.productCreated => AppTexts.logActionProductCreated,
    ActivityAction.productUpdated => AppTexts.logActionProductUpdated,
    ActivityAction.productDeleted => AppTexts.logActionProductDeleted,
    ActivityAction.userCreated    => AppTexts.logActionUserCreated,
    ActivityAction.userUpdated    => AppTexts.logActionUserUpdated,
    ActivityAction.userDeleted    => AppTexts.logActionUserDeleted,
    ActivityAction.backupCreated  => AppTexts.logActionBackupCreated,
  };

  String toDb() => name;

  static ActivityAction fromDb(String value) =>
      ActivityAction.values.firstWhere((e) => e.name == value);
}
