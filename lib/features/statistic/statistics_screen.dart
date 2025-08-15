import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/features/main/controller/main_controller.dart';
import 'package:kakuro/models/kakuro_cell.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final RxList<bool> _isSelected = [true, false, false].obs;
  late final MainController _controller;
  Difficulty get selectedDifficulty {
    if (_isSelected[0]) return Difficulty.easy;
    if (_isSelected[1]) return Difficulty.normal;
    return Difficulty.hard;
  }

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
        title: Text(
          'Statistics',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(letterSpacing: -0.43),
        ),
        actionsPadding: EdgeInsets.only(right: 16.w),
        actions: [
          InkWell(
            onTap: () => _controller.resetStats(),
            child: Text(
              'Reset',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                letterSpacing: -0.43,
                color: AppColors.blue,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            Obx(
              () => Container(
                height: 32.h,
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: Color(0xFF787880).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: ToggleButtons(
                  splashColor: Colors.transparent,
                  renderBorder: false,
                  selectedColor: AppColors.black,
                  isSelected: _isSelected,
                  textStyle: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(),
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 5.h,
                        horizontal: 39.w,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9.r),
                        color: _isSelected[0]
                            ? Colors.white
                            : Colors.transparent,
                      ),
                      child: Text('Esay'),
                    ),

                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 5.h,
                        horizontal: 38.5.w,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40.r),
                        color: _isSelected[1]
                            ? Colors.white
                            : Colors.transparent,
                      ),
                      child: Text('Normal'),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 5.h,
                        horizontal: 38.5.w,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40.r),
                        color: _isSelected[2]
                            ? Colors.white
                            : Colors.transparent,
                      ),
                      child: Text('Hard'),
                    ),
                  ],
                  onPressed: (index) => _isSelected.value = [
                    index == 0 ? true : false,
                    index == 1 ? true : false,
                    index == 2 ? true : false,
                  ],
                ),
              ),
            ),

            Expanded(
              child: Obx(() {
                final diff = selectedDifficulty;
                final games = _controller.gamesByDifficulty[diff] ?? 0;
                final gamesNoMistakes =
                    _controller.gamesNoMistakesByDifficulty[diff] ?? 0;
                final recentTime = _controller.recentSecondsByDifficulty[diff];
                final bestTime = _controller.bestSecondsByDifficulty[diff];

                String formatTime(int? sec) {
                  if (sec == null) return '--:--';
                  final m = sec ~/ 60;
                  final s = sec % 60;
                  String two(int x) => x.toString().padLeft(2, '0');
                  return '${two(m)}:${two(s)}';
                }

                return ListView(
                  children: [
                    _item('$games', 'Games'),
                    _item('$gamesNoMistakes', 'Games w/o Mistakes'),
                    _item(formatTime(recentTime), 'Recent Time'),
                    _item(formatTime(bestTime), 'Best Time'),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String left, String right) {
    return Column(
      children: [
        ListTile(
          title: Text(left, style: const TextStyle(fontSize: 20)),
          trailing: Text(
            right,
            style: const TextStyle(color: Colors.black45, fontSize: 16),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
