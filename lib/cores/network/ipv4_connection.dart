import 'dart:io';

/// Connexions forcées en IPv4. Sur un poste client dont l'IPv6 ne fonctionne pas, la connexion
/// s'ouvrait en IPv6 mais la réponse n'arrivait jamais (`receiveTimeout`, même à 60 s), alors
/// que `curl` aboutissait.
///
/// Pour `https`, la connexion sécurisée est ouverte ici avec [context] ; le certificat reste vérifié
/// avec le nom du serveur (l'adresse résolue garde son nom d'hôte).
Future<ConnectionTask<Socket>> Function(Uri, String?, int?) ipv4ConnectionFactory(SecurityContext context) =>
    (uri, proxyHost, proxyPort) async {
      // Proxy : connexion simple au proxy, le client HTTP établit lui-même le tunnel sécurisé.
      if (proxyHost != null) return Socket.startConnect(proxyHost, proxyPort!);

      final addresses = await InternetAddress.lookup(uri.host, type: InternetAddressType.IPv4);
      final Object host = addresses.isEmpty ? uri.host : addresses.first;
      return uri.isScheme('https')
          ? SecureSocket.startConnect(host, uri.port, context: context)
          : Socket.startConnect(host, uri.port);
    };
