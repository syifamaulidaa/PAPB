// lib/features/troubleshoot/presentation/bloc/troubleshoot_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/troubleshoot/data/troubleshoot_repository.dart';

part 'troubleshoot_event.dart';
part 'troubleshoot_state.dart';

class TroubleshootBloc extends Bloc<TroubleshootEvent, TroubleshootState> {
  final TroubleshootRepository repository;
  
  // Internal state untuk menyimpan history chat sementara
  List<ChatMessage> _messages = [];

  TroubleshootBloc({required this.repository}) : super(TroubleshootInitial()) {
    on<TroubleshootLoadAll>(_onLoadAll);
    on<TroubleshootSearch>(_onSearch);
    on<TroubleshootConsultAi>(_onConsultAi);
    on<TroubleshootResetChat>(_onResetChat);
  }

  Future<void> _onLoadAll(
      TroubleshootLoadAll event, Emitter<TroubleshootState> emit) async {
    emit(TroubleshootLoading());
    try {
      final problems = await repository.getAllTroubleshoots();
      emit(TroubleshootLoaded(troubleshoots: problems));
    } catch (e) {
      emit(TroubleshootError(message: e.toString()));
    }
  }

  Future<void> _onSearch(
      TroubleshootSearch event, Emitter<TroubleshootState> emit) async {
    if (event.query.isEmpty) {
      add(TroubleshootLoadAll());
      return;
    }
    emit(TroubleshootLoading());
    try {
      final problems = await repository.searchTroubleshoots(event.query);
      emit(TroubleshootLoaded(troubleshoots: problems));
    } catch (e) {
      emit(TroubleshootError(message: e.toString()));
    }
  }

  Future<void> _onConsultAi(
      TroubleshootConsultAi event, Emitter<TroubleshootState> emit) async {
    // Tambahkan pesan teks user ke UI
    _messages.add(ChatMessage(text: event.symptomDescription, isUser: true));
    
    // Emit dulu agar pesan user langsung muncul
    emit(TroubleshootChatUpdated(messages: List.from(_messages), isTyping: true));

    try {
      final result = await repository.consultAi(event.symptomDescription);
      
      // Tambahkan balasan AI
      _messages.add(ChatMessage(text: result, isUser: false));
      
      emit(TroubleshootChatUpdated(messages: List.from(_messages), isTyping: false));
    } catch (e) {
      _messages.add(ChatMessage(text: "Gagal terhubung: ${e.toString()}", isUser: false));
      emit(TroubleshootChatUpdated(messages: List.from(_messages), isTyping: false));
    }
  }

  void _onResetChat(
      TroubleshootResetChat event, Emitter<TroubleshootState> emit) {
    repository.startNewChat();
    _messages = [];
    emit(const TroubleshootChatUpdated(messages: [])); 
  }
}