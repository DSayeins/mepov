import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/features/sale/payment/domain/repository/payment_repo.dart';

class GetBestSellers {
  final PaymentRepo _repo;

  GetBestSellers(repo) : _repo = repo;

  Future<List<BestSeller>> call() async => await _repo.getBetSellers();
}
