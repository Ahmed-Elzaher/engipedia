import 'package:engipedia/core/di/dependency_injection.dart';
import 'package:engipedia/core/widgets/common_app_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../logic/ai_assistant_cubit.dart';
import '../logic/ai_assistant_state.dart';
import 'widgets/chat_bubble_widget.dart';
import 'widgets/chat_input_widget.dart';
import 'widgets/suggestion_chip_widget.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 1000.h,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (context) => getIt<AiAssistantCubit>(),
        child: Scaffold(
          backgroundColor: const Color(0xFFD6DAF5),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                CustomScrollView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  slivers: [
                    SliverPersistentHeader(
                      delegate: CommonAppHeader(),
                    ),
                  ],
                ),
                Expanded(
                  child: BlocConsumer<AiAssistantCubit, AiAssistantState>(
                    listener: (context, state) {
                      // Scroll to bottom ONLY when the user sends a message (Loading state)
                      // NOT when the bot replies, so the user doesn't get thrown to the bottom.
                      if (state is AiAssistantLoading) {
                        Future.delayed(
                            const Duration(milliseconds: 100), _scrollToBottom);
                      }
                    },
                    builder: (context, state) {
                      final cubit = context.read<AiAssistantCubit>();

                      return CustomScrollView(
                        controller: _scrollController,
                        reverse: false,
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.w, vertical: 20.h),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  if (cubit.messages.isEmpty &&
                                      !cubit.isTyping) {
                                    return _buildWelcomeSection();
                                  }

                                  if (index < cubit.messages.length) {
                                    final message = cubit.messages[index];
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 16.h),
                                      child: ChatBubbleWidget(message: message),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                                childCount:
                                    cubit.messages.isEmpty && !cubit.isTyping
                                        ? 1
                                        : cubit.messages.length,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                BlocBuilder<AiAssistantCubit, AiAssistantState>(
                  builder: (context, state) {
                    if (state is AiAssistantLoading) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: const CircularProgressIndicator(
                            color: Color(0xFF1349EC)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const ChatInputWidget(),
              ],
            ),
          ),
        ),
      );

  // الجزء الترحيبي والاقتراحات المبدئية للشات
  Widget _buildWelcomeSection() => Column(
        children: [
          SizedBox(height: 40.h),
          Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  offset: const Offset(0, 4),
                  blurRadius: 4,
                ),
              ],
              image: const DecorationImage(
                image: AssetImage(
                    'assets/images/Engipedia AI Robot Assistant 1.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'AI Study Assistant',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w700,
              fontSize: 24.sp,
              color: const Color(0xFF0A0E29),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Get instant academic support\nand simplify your learning journey.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
              color: const Color(0xFF0A0E29),
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 40.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            alignment: WrapAlignment.center,
            children: const [
              SuggestionChipWidget(text: 'Explain TCP vs UDP'),
              SuggestionChipWidget(text: 'Summarize OOP concepts'),
              SuggestionChipWidget(text: 'Help with Calculus'),
            ],
          ),
          SizedBox(height: 40.h),
        ],
      );
}
