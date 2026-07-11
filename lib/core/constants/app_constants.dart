/// App-wide constants: route paths and local storage keys.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String home = '/home';
  static const String categories = '/categories';
  static const String search = '/search';
  static const String productList = '/products';
  static const String productDetail = '/product/:id';
  static const String cart = '/cart';
  static const String account = '/account';
  static const String accountAddresses = '/account/addresses';
  static const String accountFavorites = '/account/favorites';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:id';
  static const String checkout = '/checkout';
  static const String checkoutAddress = '/checkout/address';
  static const String checkoutPayment = '/checkout/payment';
  static const String orderSuccess = '/order-success';
}

class PrefKeys {
  PrefKeys._();

  static const String onboardingSeen = 'onboarding_seen';
  static const String authToken = 'auth_token';
  static const String searchHistory = 'search_history';
  static const String cartItems = 'cart_items';
  static const String themeMode = 'theme_mode';
}
