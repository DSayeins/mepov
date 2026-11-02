import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/client.dart';

void main() {
  Client client(String name) => Client(id: 'c1', name: name, createdAt: DateTime(2026));

  test("l'initiale est la première lettre du nom, en majuscule", () => expect(client(' awa').initial, 'A'));

  test('nom vide : « ? » au lieu de planter', () {
    expect(client('').initial, AppTexts.unknownInitial);
    expect(client('   ').initial, AppTexts.unknownInitial);
  });
}
