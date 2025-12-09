// lib/features/troubleshoot/presentation/bloc/troubleshoot_state.dart
part of 'troubleshoot_bloc.dart';

/// Model sederhana untuk pesan chat (Bisa dipindah ke folder domain/model nanti)
class ChatMessage extends Equatable {
  final String text;
  final bool isUser; // true = User, false = AI
  final String? imagePath; // Opsional, jika pesan berupa gambar dari user

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.imagePath,
  });

  @override
  List<Object?> get props => [text, isUser, imagePath];
}

abstract class TroubleshootState extends Equatable {
  const TroubleshootState();
  @override
  List<Object> get props => [];
}

class TroubleshootInitial extends TroubleshootState {}

class TroubleshootLoading extends TroubleshootState {}

// State untuk load list troubleshoot dari DB (fitur lama tetap ada)
class TroubleshootLoaded extends TroubleshootState {
  final List<Troubleshoot> troubleshoots;
  const TroubleshootLoaded({required this.troubleshoots});
  @override
  List<Object> get props => [troubleshoots];
}

// State BARU untuk Chat Multi-turn
class TroubleshootChatUpdated extends TroubleshootState {
  final List<ChatMessage> messages;
  final bool isTyping; // Indikator AI sedang mengetik/berpikir

  const TroubleshootChatUpdated({
    required this.messages,
    this.isTyping = false,
  });

  @override
  List<Object> get props => [messages, isTyping];
}

class TroubleshootError extends TroubleshootState {
  final String message;
  const TroubleshootError({required this.message});
  @override
  List<Object> get props => [message];
}