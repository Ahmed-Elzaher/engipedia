import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/app_styles.dart';
import '../utils/app_colors.dart';
import '../utils/app_decorations.dart';

class AppTextFormField extends StatelessWidget {

  const AppTextFormField({
    super.key,
    required this.labelText,
    this.labelRightWidget,
    this.isObscureText = false,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
  });
  final String labelText;
  final Widget? labelRightWidget;
  final bool isObscureText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) => FormField<String>(
      validator: validator,
      initialValue: controller?.text,
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (labelText.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    labelText,
                    style: AppStyles.pMedium16.copyWith(
                      color: AppColors.primary700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (labelRightWidget != null) labelRightWidget!,
                ],
              ),
              SizedBox(height: 8.h),
            ],
            Container(
              width: double.infinity,
              height: 36.h,
              decoration: BoxDecoration(
                borderRadius: AppDecorations.inputFieldRadius(),
                boxShadow: AppDecorations.glassCardShadow,
              ),
              child: ClipRRect(
                borderRadius: AppDecorations.inputFieldRadius(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      gradient: state.hasError
                          ? AppDecorations.errorInputGradient
                          : AppDecorations.inputGradient,
                      borderRadius: AppDecorations.inputFieldRadius(),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppDecorations.lightGradient,
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: controller,
                        obscureText: isObscureText,
                        keyboardType: keyboardType,
                        style: AppStyles.pMedium16.copyWith(
                          color: Colors.black,
                        ),
                        textAlignVertical: TextAlignVertical.center,
                        onChanged: (value) {
                          state.didChange(value);
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: SizedBox(
                width: double.infinity,
                child: !state.hasError
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: EdgeInsets.only(top: 6.h, left: 4.w),
                        child: Text(
                          state.errorText ?? '',
                          style: AppStyles.smallRegular10.copyWith(
                            color: AppColors.error,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
}
