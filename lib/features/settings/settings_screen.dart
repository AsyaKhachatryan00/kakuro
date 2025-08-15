import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/constants/app_assets.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/core/route/routes.dart';
import 'package:kakuro/features/main/controller/main_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late MainController _controller;
  RxBool get _isNotsOn => _controller.isNotsOn;
  RxBool get _isPremium => _controller.isPremium;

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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: () => Get.back(),
          child: Icon(Icons.arrow_back),
        ),
        centerTitle: true,
        title: Text(
          'Settings',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(letterSpacing: -0.43),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              Obx(
                () => InkWell(
                  onTap: () =>
                      _isPremium.value ? null : Get.toNamed(RouteLink.premium),
                  child: Container(
                    width: 343.w,
                    height: 164.h,
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 24.h,
                          left: 24.w,
                          child: Text(
                            _isPremium.value
                                ? 'Thank\nYou!'
                                : 'Support \nOur App',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 24.sp,
                                  letterSpacing: 0,
                                  height: 1,
                                ),
                          ),
                        ),

                        Positioned(
                          top: _isPremium.value ? 62.h : 0,
                          right: _isPremium.value ? 92.w : 84.w,
                          width: 87.w,
                          height: 66.h,
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Image.asset(
                              AppImages.settings,
                              fit: !_isPremium.value
                                  ? BoxFit.contain
                                  : BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: _isPremium.value ? 14.h : 0,
                          right: _isPremium.value ? -44.w : -74.w,
                          width: _isPremium.value ? 153.w : 239.w,
                          height: _isPremium.value ? 116.h : 182.h,
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Image.asset(
                              AppImages.settings1,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Obx(
                () => _decoration(
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Notifications',
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    trailing: CupertinoSwitch(
                      value: _isNotsOn.value,
                      onChanged: (value) => _controller.setNots(value),
                    ),
                  ),
                ),
              ),

              _decoration(
                Text(
                  'Terms of Use',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
              _decoration(
                Text(
                  'Privacy Policy',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _decoration(Widget child) => Container(
    width: 339.w,
    padding: EdgeInsets.all(16.w),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: AppColors.black.withValues(alpha: 0.2),
          width: 0.33,
        ),
      ),
      borderRadius: BorderRadius.circular(35.r),
    ),
    child: child,
  );
}
