abstract class AiAssistantState {}

class AiAssistantInitial extends AiAssistantState {}

class AiAssistantLoading extends AiAssistantState {}

class AiAssistantSuccess extends AiAssistantState {}

class AiAssistantTyping extends AiAssistantState {}

class AiAssistantError extends AiAssistantState {
  AiAssistantError({required this.error});
  final String error;
}
