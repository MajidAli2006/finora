/// Every path in one place so deep links, tests and navigation adapters
/// agree on the shape of a URL.
abstract final class AppRoutes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const register = '/register';

  static const home = '/home';
  static const homeTransactions = '/home/transactions';
  static const homeNotifications = '/home/notifications';
  static const homeSettings = '/home/settings';
  static const homeFeatureFlags = '/home/settings/flags';

  static const accounts = '/accounts';
  static const insights = '/insights';
  static const goals = '/goals';

  static String transaction(String id) => '/home/transactions/$id';

  static String account(String id) => '/accounts/$id';

  static String accountTransactions(String id) => '/accounts/$id/transactions';

  static String goal(String id) => '/goals/$id';

  /// Paths reachable without a session.
  static const Set<String> public = {welcome, signIn, register};

  static bool isPublic(String location) =>
      public.any((p) => location == p || location.startsWith('$p/'));
}
