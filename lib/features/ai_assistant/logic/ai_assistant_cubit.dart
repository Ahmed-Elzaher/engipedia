import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/ai_repo.dart';
import '../data/chat_message_model.dart';
import 'ai_assistant_state.dart';

class AiAssistantCubit extends Cubit<AiAssistantState> {
  AiAssistantCubit(this._aiRepo) : super(AiAssistantInitial());
  final AiAssistantRepo _aiRepo;

  // لستة الرسائل اللي الشاشة هتقرأ منها
  final List<ChatMessageModel> messages = [];

  bool isTyping = false;

  void setTyping({required bool typing}) {
    if (isTyping == typing) {
      return;
    }
    isTyping = typing;
    emit(AiAssistantTyping());
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) {
      return;
    }

    // 1. إضافة رسالة المستخدم للستة (في الآخر)
    messages.add(ChatMessageModel(text: text.trim(), isUser: true));
    emit(AiAssistantLoading());

    // 2. إرسال الطلب للباك إند
    final answer = await _aiRepo.askQuestion(text.trim());

    // 3. إضافة رد الذكاء الاصطناعي للستة
    messages.add(ChatMessageModel(text: answer, isUser: false));
    emit(AiAssistantSuccess());
  }
}
