import 'package:get/get.dart';
import '../views/auth/splash_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/home/main_screen.dart';
import '../views/news/news_list_screen.dart';
import '../views/detail/detail_screen.dart';
import '../bindings/auth_binding.dart';
import '../bindings/home_binding.dart';
import '../bindings/news_binding.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const main = '/main';
  static const newsList = '/news-list';
  static const detail = '/detail';

  static List<GetPage> get pages => [
        GetPage(
          name: splash,
          page: () => const SplashScreen(),
        ),
        GetPage(
          name: login,
          page: () => const LoginScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: register,
          page: () => const RegisterScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: main,
          page: () => const MainScreen(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: newsList,
          page: () => const NewsListScreen(),
          binding: NewsBinding(),
        ),
        GetPage(
          name: detail,
          page: () => const DetailScreen(),
        ),
      ];
}
