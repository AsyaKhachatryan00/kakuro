import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/constants/app_assets.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/core/widgets/custom_button.dart';
import 'package:kakuro/features/main/controller/main_controller.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MainController controller = Get.isRegistered()
        ? Get.find<MainController>()
        : Get.put(MainController());

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        leading: BackButton(color: AppColors.white),
      ),
      body: Stack(
        children: [
          Positioned(
            height: 295.h,
            width: 375.w,
            bottom: 0,
            child: Image.asset(
              AppImages.bg,
              fit: BoxFit.cover,
              height: 295.h,
              width: 375.w,
            ),
          ),
          Positioned(
            top: 24.h,
            left: 24.w,
            right: 24.w,
            child: Column(
              children: [
                Text(
                  'Support\nOur App ',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 64.sp,
                    height: 0.92,
                    letterSpacing: -0.02 * 64,
                  ),
                ),

                SizedBox(height: 48.h),
                CustomButton(
                  data: 'Support for \$0.49',
                  onTap: () => controller.setPremium(),
                ),
                SizedBox(height: 8.h),
                CustomButton(
                  data: 'Restore',
                  color: AppColors.black,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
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
