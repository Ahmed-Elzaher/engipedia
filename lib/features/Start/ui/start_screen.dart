import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/utils/app_assets.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _opacity = 1.0);
      }
      precacheImage(const AssetImage(AppAssets.onb1), context);
      precacheImage(const AssetImage(AppAssets.onb2), context);
      precacheImage(const AssetImage(AppAssets.onb3), context);
    });

    Timer(const Duration(seconds: 3), () {
      context.go(Routes.onboardingScreen);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            // 1. صورة الخلفية
            Image.asset(
              AppAssets.splashBg,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            // 2. اللوجو في النص
            Center(
              child: AnimatedOpacity(
                opacity: _opacity,
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeInOut,
                child: SvgPicture.asset(
                  AppAssets.appLogo,
                  width: 200.w,
                ),
              ),
            ),
          ],
        ),
      );
}
