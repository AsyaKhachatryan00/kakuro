import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/constants/app_assets.dart';
import 'package:kakuro/core/confing/constants/storage_keys.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/core/route/routes.dart';
import 'package:kakuro/core/widgets/custom_button.dart';
import 'package:kakuro/core/widgets/dialog_screen.dart';
import 'package:kakuro/core/widgets/utils/shared_prefs.dart';
import 'package:kakuro/service_locator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  RxBool startAnimations = false.obs;
  late AnimationController _opacityController;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _opacityController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _opacityAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_opacityController)..addListener(updateUi);

    Future.delayed(const Duration(milliseconds: 500), () {
      startAnimations.value = true;
      _opacityController.forward();
    });

    _opacityController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(Duration(microseconds: 3000), () async {
          final isNotificationsOn = locator<SharedPrefs>().getBool(
            StorageKeys.isNotificationsOn,
          );
          if (!isNotificationsOn) {
            openNotDialog();
          }
        });
      }
    });
  }

  void updateUi() {
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    _opacityAnimation.removeListener(updateUi);
    _opacityController.dispose();
  }

  void openNotDialog() {
    showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext context) => DialogScreen(
        onTap: (value) => locator<SharedPrefs>().setBool(
          StorageKeys.isNotificationsOn,
          value,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          AnimatedOpacity(
            opacity: 1 - _opacityAnimation.value,
            duration: Duration(milliseconds: 500),
            child: Center(
              child: Image.asset(AppImages.splash, fit: BoxFit.cover),
            ),
          ),

          AnimatedOpacity(
            opacity: _opacityController.value,
            duration: Duration(milliseconds: 1000),
            child: Stack(
              children: [
                Positioned(
                  bottom: 0,
                  height: 295.h,
                  width: 375.w,
                  child: Image.asset(
                    AppImages.bg,
                    fit: BoxFit.cover,
                    height: 295.h,
                    width: 375.w,
                  ),
                ),
                Positioned(
                  top: 120.h,
                  left: 67.w,
                  right: 67.w,
                  child: Column(
                    children: [
                      Text(
                        'Kakuro',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Conquer The Mind',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      SizedBox(height: 40.h),
                      CustomButton(
                        data: 'Continue',
                        onTap: () => Get.offAllNamed(RouteLink.main),
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: CustomButton(
                          data: 'Terms of Use',
                          color: AppColors.black,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                      CustomButton(
                        data: 'Privacy Policy',
                        color: AppColors.black,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
