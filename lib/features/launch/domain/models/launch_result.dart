sealed class LaunchResult {
  const LaunchResult();
}

/// Première utilisation : ni utilisateur ni serveur configurés.
final class LaunchFirstConfigResult extends LaunchResult {
  const LaunchFirstConfigResult();
}

final class LaunchAuthenticatedResult extends LaunchResult {
  const LaunchAuthenticatedResult();
}

final class LaunchUnauthenticatedResult extends LaunchResult {
  const LaunchUnauthenticatedResult();
}
