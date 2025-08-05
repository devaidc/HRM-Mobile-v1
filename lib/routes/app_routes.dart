import 'package:cico/presentation/pages/clock_page.dart';
import 'package:get/get.dart';
import '../presentation/pages/splash_page.dart';
import '../presentation/pages/login_page.dart';
import '../presentation/pages/history_page.dart';
import '../presentation/bindings/auth_binding.dart';
import '../presentation/bindings/clock_binding.dart';
import '../presentation/bindings/history_binding.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String clock = '/clock';
  static const String history = '/history';

  static final routes = [
    GetPage(
      name: splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: clock,
      page: () => const ClockPage(),
      binding: ClockBinding(),
    ),
    GetPage(
      name: history,
      page: () => const HistoryPage(),
      binding: HistoryBinding(),
    ),
  ];
} 