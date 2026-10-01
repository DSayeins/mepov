import 'package:mepov/cores/helpers/app_texts.dart';

enum PaymentMethod {
  cash,
  card,
  nita,
  amana,
  wave;

  bool get isMobileMoney => this == nita || this == amana || this == wave;

  /// Libellé affiché.
  String get label => switch (this) {
    PaymentMethod.cash  => AppTexts.saleCash,
    PaymentMethod.card  => AppTexts.saleCard,
    PaymentMethod.nita  => AppTexts.saleNita,
    PaymentMethod.amana => AppTexts.saleAmana,
    PaymentMethod.wave  => AppTexts.saleWave,
  };

  static PaymentMethod fromDb(String value) => switch (value) {
    'cash'  => PaymentMethod.cash,
    'card'  => PaymentMethod.card,
    'nita'  => PaymentMethod.nita,
    'amana' => PaymentMethod.amana,
    'wave'  => PaymentMethod.wave,
    _       => throw ArgumentError('PaymentMethod inconnue : $value'),
  };

  String toDb() => switch (this) {
    PaymentMethod.cash  => 'cash',
    PaymentMethod.card  => 'card',
    PaymentMethod.nita  => 'nita',
    PaymentMethod.amana => 'amana',
    PaymentMethod.wave  => 'wave',
  };
}
