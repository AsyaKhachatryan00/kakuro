import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/constants/app_assets.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/core/route/routes.dart';
import 'package:kakuro/features/home/widgets/info_screen.dart';
import 'package:kakuro/features/main/controller/main_controller.dart';
import 'package:kakuro/models/kakuro_cell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final MainController _controller;
  final RxBool _isNewGame = false.obs;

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
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back),
        ),
        title: Obx(
          () => Text(
            _isNewGame.value ? 'New Game' : 'Play',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(letterSpacing: -0.43),
          ),
        ),
      ),
      body: Obx(
        () => Container(
          width: 375.w,
          height: 812.h,
          decoration: BoxDecoration(
            image: _isNewGame.value
                ? null
                : DecorationImage(image: AssetImage(AppImages.bgShapes)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isNewGame.value) ...[
                _decoration('Continue', () async {
                  if (_controller.canContinue) {
                    await _controller.loadCurrent();
                    Get.toNamed(RouteLink.game);
                  }
                }),
                _decoration(
                  'New Game',
                  () => _isNewGame.value = true,
                  hasBorder: false,
                ),
              ] else ...[
                _decoration('Easy ', text2: '4x4', () {
                  _controller.newGame(Difficulty.easy);
                  Get.toNamed(RouteLink.game);
                  _isNewGame.value = false;
                }),
                _decoration('Normal', text2: ' 6x6', () {
                  _controller.newGame(Difficulty.normal);
                  Get.toNamed(RouteLink.game);
                  _isNewGame.value = false;
                }),
                _decoration(
                  'Hard',
                  () {
                    _controller.newGame(Difficulty.hard);
                    Get.toNamed(RouteLink.game);
                    _isNewGame.value = false;
                  },
                  text2: ' 8x8',
                  hasBorder: false,
                ),
                SizedBox(height: 108.h),
                InkWell(
                  onTap: () => showModalBottomSheet(
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    barrierColor: AppColors.black,
                    context: context,
                    useRootNavigator: true,
                    builder: (BuildContext context) => InfoScreen(),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.help_outline),
                      SizedBox(width: 6.w),
                      Text(
                        'How To Play',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              fontSize: 15.sp,
                              height: 20 / 15,
                              letterSpacing: 0.15,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _decoration(
    String text,
    VoidCallback onTap, {
    String? text2,
    bool hasBorder = true,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          border: hasBorder
              ? Border(
                  bottom: BorderSide(
                    color: AppColors.black.withValues(alpha: 0.2),
                  ),
                )
              : null,
        ),
        child: Text.rich(
          TextSpan(
            text: text,
            style: Theme.of(context).textTheme.displayMedium,
            children: [
              TextSpan(
                text: text2,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.black.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
