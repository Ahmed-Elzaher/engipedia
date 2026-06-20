import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/chat_message_model.dart';

class ChatBubbleWidget extends StatelessWidget {
  const ChatBubbleWidget({required this.message, super.key});
  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) => Align(
        alignment:
            message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints:
              BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: message.isUser
                  ? const [Color(0xFF5B6CD7), Color(0xFF1E2A7B)]
                  : const [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(message.isUser ? 24.r : 0),
              topRight: Radius.circular(message.isUser ? 0 : 24.r),
              bottomLeft: Radius.circular(24.r),
              bottomRight: Radius.circular(24.r),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!message.isUser) ...[
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4648D4).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(Icons.auto_awesome,
                        size: 14.sp, color: const Color(0xFF4648D4)),
                  ),
                ),
                SizedBox(width: 12.w),
              ],
              Flexible(
                child: Text(
                  message.text,
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w500,
                    fontSize: 14.sp,
                    color: message.isUser
                        ? const Color(0xFFEAEDFA)
                        : const Color(0xFF0A0E29),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
