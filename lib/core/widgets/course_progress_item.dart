import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_colors.dart';
import '../utils/app_decorations.dart';
import '../utils/app_styles.dart';

class CourseProgressItem extends StatelessWidget {
  const CourseProgressItem({
    required this.title,
    required this.moduleInfo,
    required this.progress,
    super.key,
  });
  final String title;
  final String moduleInfo;
  final double progress;

  @override
  Widget build(BuildContext context) => Container(
        width: 345.w,
        height: 88.h,
        decoration: BoxDecoration(
          borderRadius: AppDecorations.glassCardRadius(),
          boxShadow: AppDecorations.courseCardShadow,
        ),
        child: ClipRRect(
          borderRadius: AppDecorations.glassCardRadius(),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: AppDecorations.glassCardRadius(),
                gradient: AppDecorations.whiteGradient,
              ),
              padding: const EdgeInsets.all(1),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7.r),
                  gradient: AppDecorations.lightGradient,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64.w,
                      height: 64.w,
                      decoration: BoxDecoration(
                        color: AppColors.primary100,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: AppColors.primary600,
                          size: 30,
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            title,
                            style: AppStyles.h4Bold20.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary900,
                              height: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                height: 8.h,
                                decoration: BoxDecoration(
                                  color: AppColors.primary50,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  height: 8.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary600,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                moduleInfo,
                                style: AppStyles.smallRegular10.copyWith(
                                  fontSize: 12.sp,
                                  color: AppColors.primary800,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: AppStyles.pMedium16.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
