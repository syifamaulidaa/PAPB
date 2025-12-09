import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // Import Markdown
import 'package:grow_stroberi/features/troubleshoot/data/troubleshoot_repository.dart';
import 'package:grow_stroberi/features/troubleshoot/presentation/bloc/troubleshoot_bloc.dart';

class AiConsultationPage extends StatefulWidget {
  const AiConsultationPage({super.key});

  @override
  State<AiConsultationPage> createState() => _AiConsultationPageState();
}

class _AiConsultationPageState extends State<AiConsultationPage> {
  final TextEditingController _symptomController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _symptomController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submitConsultation(BuildContext context) {
    final text = _symptomController.text.trim();
    if (text.isNotEmpty) {
      FocusScope.of(context).unfocus(); // Tutup keyboard
      context.read<TroubleshootBloc>().add(
            TroubleshootConsultAi(symptomDescription: text),
          );
      _symptomController.clear(); // Bersihkan input
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon jelaskan gejala tanaman Anda')),
      );
    }
  }

  // Fungsi untuk scroll otomatis ke bawah
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100, // +100 untuk margin extra
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kita gunakan BlocProvider di sini.
    // Catatan: Jika ingin chat bertahan saat pindah halaman,
    // BlocProvider ini harus dipindah ke atas AppRouter (main.dart).
    return BlocProvider(
      create: (context) => TroubleshootBloc(
        repository: context.read<TroubleshootRepository>(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dokter Stroberi AI'),
          centerTitle: true,
          elevation: 1,
        ),
        body: Column(
          children: [
            // AREA CHAT LIST
            Expanded(
              child: BlocConsumer<TroubleshootBloc, TroubleshootState>(
                listener: (context, state) {
                  // Scroll ke bawah setiap kali ada update chat
                  if (state is TroubleshootChatUpdated) {
                    // Beri sedikit delay agar UI ter-render dulu
                    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
                  }
                },
                builder: (context, state) {
                  List<ChatMessage> messages = [];
                  bool isTyping = false;

                  if (state is TroubleshootChatUpdated) {
                    messages = state.messages;
                    isTyping = state.isTyping;
                  }

                  // Tampilan Kosong (Belum ada chat)
                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.spa_outlined,
                              size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text(
                            'Ceritakan masalah tanaman Anda...',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    );
                  }

                  // List Chat
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length + (isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Jika index terakhir dan sedang typing, tampilkan indikator loading
                      if (index == messages.length && isTyping) {
                        return const _TypingIndicator();
                      }

                      final msg = messages[index];
                      return _ChatBubble(message: msg);
                    },
                  );
                },
              ),
            ),

            // AREA INPUT
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: BlocBuilder<TroubleshootBloc, TroubleshootState>(
                        builder: (context, state) {
                          bool isLoading = false;
                          if (state is TroubleshootChatUpdated) {
                             isLoading = state.isTyping;
                          }
                          
                          return TextField(
                            controller: _symptomController,
                            enabled: !isLoading, // Disable saat loading
                            maxLines: 4,
                            minLines: 1,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: 'Tulis pertanyaan...',
                              filled: true,
                              fillColor: Colors.grey[100],
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Tombol Kirim
                    BlocBuilder<TroubleshootBloc, TroubleshootState>(
                      builder: (context, state) {
                        bool isLoading = false;
                        if (state is TroubleshootChatUpdated) {
                           isLoading = state.isTyping;
                        }
                        
                        return CircleAvatar(
                          radius: 24,
                          backgroundColor:
                              isLoading ? Colors.grey : Colors.green,
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: isLoading
                                ? null
                                : () => _submitConsultation(context),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget Bubble Chat
class _ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final alignment = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bgColor = isUser ? Colors.green.shade600 : Colors.grey.shade200;
    
    // Style text untuk user (putih) dan AI (hitam)
    // MarkdownBody akan menggunakan style dasar ini, tetapi override untuk bold/list
    final textColor = isUser ? Colors.white : Colors.black87;
    
    final borderRadius = isUser
        ? const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
            topRight: Radius.circular(16),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(4),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
            topRight: Radius.circular(16),
          );

    return Column(
      crossAxisAlignment: alignment,
      children: [
        // Tampilkan Label Nama (Opsional, agar lebih jelas)
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: Text(
            isUser ? "Anda" : "Dokter Stroberi",
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ),
        
        // Tampilkan Gambar jika ada (Khusus User)
        if (message.imagePath != null)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: FileImage(File(message.imagePath!)),
                fit: BoxFit.cover,
              ),
            ),
          ),

        // Bubble Text
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: borderRadius,
          ),
          // Batasi lebar bubble maksimal 80% layar
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8),
          
          // Ganti Text biasa dengan MarkdownBody
          child: MarkdownBody(
            data: message.text,
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(color: textColor, height: 1.4, fontSize: 15),
              strong: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              listBullet: TextStyle(color: textColor),
            ),
          ),
        ),
      ],
    );
  }
}

// Widget Loading Indicator Sederhana
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text(
              "Sedang mengetik...",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}