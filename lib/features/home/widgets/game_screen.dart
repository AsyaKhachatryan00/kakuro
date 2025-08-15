import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';
import 'package:kakuro/features/main/controller/main_controller.dart';
import 'package:kakuro/models/kakuro_cell.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final MainController _controller;
  RxBool get _showNumbers => _controller.showNumbers;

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
          onPressed: () {
            Get.back();
            _controller.stopTimer();
          },
          icon: Icon(Icons.arrow_back),
        ),
        title: Obx(() {
          final b = _controller.board.value;
          String diff = b?.difficulty.name ?? '';
          diff = diff.isEmpty ? '' : diff.capitalize!;

          return Text(
            diff.capitalize!,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(letterSpacing: -0.43),
          );
        }),
        actionsPadding: EdgeInsets.only(right: 16.w),
        actions: [
          Obx(() {
            final checked = _controller.hasChecked.value;
            final isCorrect = checked && _controller.mistakesSet.isEmpty;

            return InkWell(
              child: Text(
                isCorrect ? 'Next Level' : 'Check',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  letterSpacing: -0.43,
                  color:
                      (_controller.isBoardFull() &&
                              !_controller.hasChecked.value) ||
                          isCorrect
                      ? AppColors.blue
                      : Color(0xFF3C3C43).withValues(alpha: 0.18),
                ),
              ),
              onTap: () {
                if (_controller.isBoardFull() &&
                    !_controller.hasChecked.value) {
                  _controller.checkSolution();
                } else if (isCorrect) {
                  _controller.newGame(_controller.currentDifficulty);
                }
              },
            );
          }),
        ],
      ),

      body: Obx(() {
        final b = _controller.board.value;
        if (b == null) return const SizedBox.shrink();

        final crossAxis = b.cols;
        final total = b.rows * b.cols;

        return Column(
          children: [
            Obx(() {
              if (_controller.hasChecked.value &&
                  _controller.mistakesSet.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 55.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 62.w,
                        margin: EdgeInsets.only(right: 16.w),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.black.withValues(alpha: 9.2),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'Correct',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      Container(
                        width: 62.w,
                        margin: EdgeInsets.only(left: 16.w),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.black.withValues(alpha: 9.2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SizedBox();
            }),

            GetBuilder<MainController>(
              builder: (controller) {
                return Expanded(
                  child: GridView.builder(
                    physics: _showNumbers.value
                        ? BouncingScrollPhysics()
                        : NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxis,
                    ),
                    itemCount: total,
                    itemBuilder: (_, i) {
                      final r = i ~/ b.cols;
                      final c = i % b.cols;
                      final cell = b.cells[r][c];

                      switch (cell.kind) {
                        case CellKind.block:
                          return _buildBlackBlock();
                        case CellKind.clue:
                          if ((cell.clueAcross ?? 0) == 0 &&
                              (cell.clueDown ?? 0) == 0) {
                            return _buildBlackBlock();
                          }
                          return InkWell(
                            onTap: _controller.unfocusSelected,
                            child: _ClueCell(
                              across: cell.clueAcross,
                              down: cell.clueDown,
                            ),
                          );
                        case CellKind.play:
                          final selected =
                              _controller.selected.value?.r == r &&
                              _controller.selected.value?.c == c;
                          final wrong = _controller.mistakesSet.contains(
                            '$r,$c',
                          );
                          final checked = _controller.hasChecked.value;

                          Color color;
                          if (selected) {
                            color = AppColors.lightBlue;
                          } else if (checked) {
                            color = wrong
                                ? AppColors.lightRed
                                : AppColors.lightGreen;
                          } else {
                            color = AppColors.white;
                          }

                          return InkWell(
                            onTap: () =>
                                _controller.hasChecked.value &&
                                    _controller.mistakesSet.isEmpty
                                ? null
                                : _controller.tapCell(r, c),
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                border: Border.all(
                                  width: checked || wrong || selected ? 2 : 0.5,
                                  color: selected
                                      ? AppColors.blue
                                      : checked
                                      ? wrong
                                            ? AppColors.red
                                            : AppColors.green
                                      : AppColors.black,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  // b.solution?[r][c]?.toString() ?? '',
                                  cell.value?.toString() ?? '',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: checked
                                        ? wrong
                                              ? AppColors.red
                                              : AppColors.green
                                        : AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                          );
                      }
                    },
                  ),
                );
              },
            ),
            SizedBox(height: 30.h),
            Obx(() {
              if (_showNumbers.value) {
                return _NumberPad(
                  onNum: _controller.inputNumber,
                  onErase: _controller.clearCell,
                );
              }

              return SizedBox();
            }),
          ],
        );
      }),
    );
  }

  Widget _buildBlackBlock() {
    return InkWell(
      onTap: _controller.unfocusSelected,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.black,
          border: Border.all(color: AppColors.white, width: 0.5),
        ),
      ),
    );
  }
}

class _ClueCell extends StatelessWidget {
  final int? across;
  final int? down;
  const _ClueCell({this.across, this.down});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CluePainter(across: across, down: down),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.white, width: 0.5),
        ),
      ),
    );
  }
}

class _CluePainter extends CustomPainter {
  final int? across, down;
  _CluePainter({this.across, this.down});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = AppColors.black;
    canvas.drawRect(Offset.zero & size, bg);

    final diag = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(0, 0), Offset(size.width, size.height), diag);

    final tpAcross = TextPainter(
      text: TextSpan(
        text: across?.toString() ?? '',
        style: TextStyle(
          fontFamily: 'SfPro',
          fontWeight: FontWeight.w500,
          fontSize: 12.sp,
          height: 1,
          letterSpacing: -0.04 * 12,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 4);

    final tpDown = TextPainter(
      text: TextSpan(
        text: down?.toString() ?? '',
        style: TextStyle(
          fontFamily: 'SfPro',
          fontWeight: FontWeight.w500,
          fontSize: 12.sp,
          height: 1,
          letterSpacing: -0.04 * 12,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 4);

    tpAcross.paint(canvas, Offset(size.width - tpAcross.width - 3, 2));
    tpDown.paint(canvas, Offset(2, size.height - tpDown.height - 2));
  }

  @override
  bool shouldRepaint(covariant _CluePainter old) =>
      old.across != across || old.down != down;
}

class _NumberPad extends StatelessWidget {
  final void Function(int) onNum;
  final VoidCallback onErase;
  const _NumberPad({required this.onNum, required this.onErase});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 375.w,
      height: 291.h,
      decoration: BoxDecoration(
        color: Color(0xE5555555),
        backgroundBlendMode: BlendMode.luminosity,
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 150, sigmaY: 150),
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              Color(0xDE56585C),
              BlendMode.colorDodge,
            ),
            child: Container(
              width: 375.w,
              height: 291.h,
              padding: EdgeInsets.all(12.w),

              color: Color(0xFF939393),
              child: GridView.count(
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.2,
                children: [
                  for (int n = 1; n <= 9; n++)
                    InkWell(
                      onTap: () => onNum(n),
                      child: Container(
                        width: 117.w,
                        height: 46.h,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5.r),
                          color: AppColors.white,
                          boxShadow: [
                            BoxShadow(
                              offset: Offset(0, 1),
                              color: AppColors.black.withValues(alpha: 0.35),
                              spreadRadius: 0,
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          n.toString(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'SfPro',
                            fontSize: 25.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(),
                  SizedBox(),
                  InkWell(
                    onTap: onErase,
                    child: Icon(CupertinoIcons.delete_left),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
