// lib/features/reminder/presentation/pages/reminder_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/reminder/presentation/bloc/reminder_bloc.dart';
import 'package:grow_stroberi/core/db/app_db.dart'; // Import Model Reminder

class ReminderListPage extends StatelessWidget {
  const ReminderListPage({super.key});

  static final Color primaryAccentColor = Colors.red.shade700;
  static final Color primaryActionColor = Colors.green.shade600;

  void _loadReminders(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ReminderBloc>().add(LoadReminders(userId: authState.user.id));
    }
  }

  // Fungsi konfirmasi hapus
  Future<void> _confirmDelete(BuildContext context, Reminder reminder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Konfirmasi Hapus"),
          content: Text("Yakin ingin menghapus pengingat '${reminder.taskName}'?"),
          actions: <Widget>[
            TextButton(
              onPressed: () => context.pop(false),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () => context.pop(true),
              child: const Text("Hapus", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true && context.mounted) {
      context.read<ReminderBloc>().add(DeleteReminder(reminder: reminder));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${reminder.taskName} dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReminders(context);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFCF5F5),

      appBar: null,

      body: BlocConsumer<ReminderBloc, ReminderState>(
        listener: (context, state) {
          if (state is ReminderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.message}'), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is ReminderLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ReminderLoaded) {
            if (state.reminders.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada pengingat.\nTekan + untuk menambah.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.only(top: 16),
              itemCount: state.reminders.length,
              itemBuilder: (context, index) {
                final reminder = state.reminders[index];

                // Dismissible dihapus, diganti Card biasa
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      // Navigasi Edit dilakukan saat tap di ListTile
                      onTap: () {
                        context.go('/home/reminders/${reminder.id}'); // Navigasi ke Edit
                      },

                      // 1. Icon Status (Leading)
                      leading: CircleAvatar(
                        backgroundColor: reminder.taskType == 'siram' ? Colors.blue.shade50 : Colors.green.shade50,
                        child: Icon(
                          reminder.taskType == 'siram' ? Icons.water_drop_outlined : Icons.compost,
                          color: reminder.taskType == 'siram' ? Colors.blue : Colors.green,
                          size: 20,
                        ),
                      ),

                      title: Text(reminder.taskName, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                      subtitle: Text(
                        'Setiap ${reminder.repeatDays == 1 ? "Hari" : "${reminder.repeatDays} Hari"}, jam ${reminder.notifyTime}',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),

                      // 2. Trailing berisi Tombol Hapus dan Switch
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Tombol Hapus (Baru)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 22),
                            color: Colors.red.shade400,
                            onPressed: () => _confirmDelete(context, reminder),
                            tooltip: 'Hapus Pengingat',
                          ),
                          
                          // Switch ON/OFF
                          Transform.scale(
                            scale: 0.8, // Perkecil sedikit switch agar muat
                            child: Switch(
                              value: reminder.isActive,
                              onChanged: (bool value) {
                                final updatedReminder = reminder.copyWith(isActive: value);
                                context.read<ReminderBloc>().add(UpdateReminder(reminder: updatedReminder));
                              },
                              activeColor: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: Text('Memuat data...'));
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.go('/home/reminders/new');
        },
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: primaryActionColor,
      ),
    );
  }
}