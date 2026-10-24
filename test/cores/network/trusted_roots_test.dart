import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/network/trusted_roots.dart';

void main() {
  test('la racine embarquée est un certificat valide', () {
    final context = SecurityContext(withTrustedRoots: false);
    expect(() => context.setTrustedCertificatesBytes(utf8.encode(isrgRootX1Pem)), returnsNormally);
  });

  test('contexte de l\'application : racines du système + racine embarquée, sans erreur si déjà présente', () {
    expect(appSecurityContext, returnsNormally);
    expect(appSecurityContext, returnsNormally);
  });
}
