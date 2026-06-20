import 'package:engipedia/features/ai_assistant/logic/ai_assistant_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatInputWidget extends StatefulWidget {
  const ChatInputWidget({super.key});

  @override
  State<ChatInputWidget> createState() => _ChatInputWidgetState();
}

class _ChatInputWidgetState extends State<ChatInputWidget> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.only(
          left: 24.w,
          right: 24.w,
          top: 16.h,
          bottom:
              MediaQuery.of(context).viewInsets.bottom + 16.h, // عشان الكيبورد
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFD6DAF5), // نفس لون الخلفية عشان التناسق
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
                ),
                borderRadius: BorderRadius.circular(9999.r),
                border: Border.all(color: const Color(0x334648D4)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(width: 16.w),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: (text) => context
                          .read<AiAssistantCubit>()
                          .setTyping(typing: text.isNotEmpty),
                      decoration: InputDecoration(
                        hintText: 'Ask anything about your courses...',
                        hintStyle: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14.sp,
                          color: const Color(0xFF1E2A7B).withValues(alpha: 0.6),
                        ),
                        border: InputBorder.none,
                      ),
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14.sp,
                        color: const Color(0xFF0A0E29),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      context
                          .read<AiAssistantCubit>()
                          .sendMessage(_controller.text);
                      _controller.clear();
                    },
                    child: Container(
                      width: 48.w,
                      height: 48.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1349EC),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(Icons.send_rounded,
                            color: const Color(0xFFEAEDFA), size: 20.sp),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'AI can occasionally provide incorrect info. Verify critical engineering facts.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontStyle: FontStyle.italic,
                fontSize: 11.sp,
                color: const Color(0xFF1E2A7B),
              ),
            ),
          ],
        ),
      );
}
