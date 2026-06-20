import 'package:engipedia/features/ai_assistant/logic/ai_assistant_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/scale_clickable.dart';

class SuggestionChipWidget extends StatelessWidget {
  const SuggestionChipWidget({required this.text, super.key});
  final String text;

  @override
  Widget build(BuildContext context) => ScaleClickable(
        onTap: () {
          context.read<AiAssistantCubit>().sendMessage(text);
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF5B6CD7), Color(0xFF141C52)],
            ),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                offset: const Offset(0, 4),
                blurRadius: 4,
              ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontStyle: FontStyle.italic,
              fontSize: 12.sp,
              color: const Color(0xFFEAEDFA),
            ),
          ),
        ),
      );
}
