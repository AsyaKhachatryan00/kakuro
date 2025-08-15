import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';

class DialogScreen extends StatelessWidget {
  const DialogScreen({required this.onTap, super.key});
  final ValueChanged<bool> onTap;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
      child: CupertinoAlertDialog(
        title: Text(
          '"Kakuro: Conquer the Mind" Would like to Send You notifications',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        content: Text(
          'Notifications can include alerts,\n sounds, and icons. You can customize them in Settings.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        actions: <CupertinoDialogAction>[
          CupertinoDialogAction(
            isDefaultAction: false,
            onPressed: () {
              onTap.call(false);
              Get.back();
            },
            child: Text(
              "Don't allow",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.blue,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              onTap.call(true);
              Get.back();
            },
            child: Text(
              "Allow",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.blue),
            ),
          ),
        ],
      ),
    );
  }
}
