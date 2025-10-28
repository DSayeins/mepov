import 'package:mepov/cores/models/bring_back.dart';

abstract class BringBackRepo {
  Future<List<BringBack>> getAll();

  Future<void> store(BringBack bringBack);

  Future<void> update(BringBack bringBack);

  Future<BringBack> getById(int id);

  Future<void> delete(int id);
}
