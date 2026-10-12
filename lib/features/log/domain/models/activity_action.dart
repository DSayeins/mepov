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
  backupCreated,
  backupRestored,
  refundCreated,
  expenseCreated,
  expenseUpdated,
  expenseDeleted,
  clientCreated,
  clientUpdated,
  clientDeleted,
  movementCreated,
  movementUpdated,
  transferSent,
  promotionCreated,
  promotionDeleted,

  /// Valeur lue en base mais inconnue de cette version (ex. base restaurée depuis une version plus
  /// récente). Jamais écrite.
  unknown;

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
    ActivityAction.backupCreated    => AppTexts.logActionBackupCreated,
    ActivityAction.backupRestored   => AppTexts.logActionBackupRestored,
    ActivityAction.refundCreated    => AppTexts.logActionRefundCreated,
    ActivityAction.expenseCreated   => AppTexts.logActionExpenseCreated,
    ActivityAction.expenseUpdated   => AppTexts.logActionExpenseUpdated,
    ActivityAction.expenseDeleted   => AppTexts.logActionExpenseDeleted,
    ActivityAction.clientCreated    => AppTexts.logActionClientCreated,
    ActivityAction.clientUpdated    => AppTexts.logActionClientUpdated,
    ActivityAction.clientDeleted    => AppTexts.logActionClientDeleted,
    ActivityAction.movementCreated  => AppTexts.logActionMovementCreated,
    ActivityAction.movementUpdated  => AppTexts.logActionMovementUpdated,
    ActivityAction.transferSent     => AppTexts.logActionTransferSent,
    ActivityAction.promotionCreated => AppTexts.logActionPromotionCreated,
    ActivityAction.promotionDeleted => AppTexts.logActionPromotionDeleted,
    ActivityAction.unknown          => AppTexts.logActionUnknown,
  };

  String toDb() => name;

  static ActivityAction fromDb(String value) =>
      ActivityAction.values.firstWhere((e) => e.name == value, orElse: () => ActivityAction.unknown);
}
