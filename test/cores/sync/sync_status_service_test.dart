import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';

void main() {
  late SyncStatusService status;

  setUp(() => status = SyncStatusService());

  const rejected = SyncTransferRejected(productName: 'Savon', toShop: 'Boutique B', reason: 'Introuvable');

  test('une synchronisation réussie efface un problème de synchronisation', () {
    status.report(const SyncNoShop());
    status.clear();
    expect(status.issue.value, isNull);
  });

  test('un transfert refusé reste affiché après une synchronisation réussie, jusqu\'à lecture', () {
    status.report(rejected);

    status.clear();
    expect(status.issue.value, rejected);

    status.dismiss();
    expect(status.issue.value, isNull);
  });
}
