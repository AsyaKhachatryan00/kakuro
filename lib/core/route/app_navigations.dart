import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/route/routes.dart';
import 'package:kakuro/core/widgets/utils/shared_prefs.dart';
import 'package:kakuro/features/home/home_screen.dart';
import 'package:kakuro/features/home/widgets/game_screen.dart';
import 'package:kakuro/features/main/main_screen.dart';
import 'package:kakuro/features/premium/premium_screen.dart';
import 'package:kakuro/features/settings/settings_screen.dart';
import 'package:kakuro/features/splash/splash_screen.dart';
import 'package:kakuro/features/statistic/statistics_screen.dart';
import 'package:kakuro/service_locator.dart';

class AppRoute {
  factory AppRoute() => AppRoute._internal();

  AppRoute._internal();
  final main = Get.nestedKey(0);
  final nested = Get.nestedKey(1);

  Bindings? initialBinding() {
    return BindingsBuilder(() {
      locator<SharedPrefs>();
    });
  }

  Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteLink.splash:
        return pageRouteBuilder(page: SplashScreen());

      case RouteLink.main:
        return pageRouteBuilder(page: MainScreen());

      case RouteLink.premium:
        return pageRouteBuilder(page: PremiumScreen());

      case RouteLink.settings:
        return pageRouteBuilder(page: SettingsScreen());

      case RouteLink.game:
        return pageRouteBuilder(page: GameScreen());

      case RouteLink.home:
        return pageRouteBuilder(page: HomeScreen());

      case RouteLink.stats:
        return pageRouteBuilder(page: StatisticsScreen());

      default:
        return pageRouteBuilder(
          page: Scaffold(body: Container(color: Colors.red)),
        );
    }
  }

  GetPageRoute pageRouteBuilder({
    required Widget page,
    RouteSettings? settings,
  }) => GetPageRoute(
    transitionDuration: Duration.zero,
    page: () => page,
    settings: settings,
  );
}
