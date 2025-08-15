import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    this.data,
    this.onTap,
    this.isLight = false,
    this.height,
    this.textColor,
    this.width,
    this.color,
    this.child,
    this.style,
    this.boxShadow,
  });

  final String? data;
  final void Function()? onTap;
  final bool isLight;
  final double? height;
  final double? width;
  final Color? textColor;
  final Color? color;
  final Widget? child;
  final TextStyle? style;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? 240.w,
        height: height ?? 55.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color ?? AppColors.white),
        child: data != null
            ? Text(
                data!,
                textAlign: TextAlign.center,
                style:
                    style ??
                    Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(color: textColor),
              )
            : child,
      ),
    );
  }
}
