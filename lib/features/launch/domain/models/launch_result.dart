sealed class LaunchResult {
  const LaunchResult();
}

final class LaunchNoServerResult extends LaunchResult {
  const LaunchNoServerResult();
}

final class LaunchAuthenticatedResult extends LaunchResult {
  const LaunchAuthenticatedResult();
}

final class LaunchUnauthenticatedResult extends LaunchResult {
  const LaunchUnauthenticatedResult();
}
