import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/constants/app_assets.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/core/route/routes.dart';
import 'package:kakuro/features/main/controller/main_controller.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final MainController _controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<MainController>()) {
      _controller = Get.find<MainController>();
    } else {
      _controller = Get.put(MainController());
    }
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        width: 375.w,
        height: 812.h,
        decoration: BoxDecoration(
          image: DecorationImage(image: AssetImage(AppImages.main)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () => Get.toNamed(RouteLink.home),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: Text(
                  'Play',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
            ),
            Divider(
              color: AppColors.black.withValues(alpha: 0.2),
              endIndent: 67.w,
              indent: 67.w,
            ),
            InkWell(
              onTap: () => Get.toNamed(RouteLink.stats),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: Text(
                  'Statistics',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
            ),
            Divider(
              color: AppColors.black.withValues(alpha: 0.2),
              endIndent: 67.w,
              indent: 67.w,
            ),
            InkWell(
              onTap: () => Get.toNamed(RouteLink.settings),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
