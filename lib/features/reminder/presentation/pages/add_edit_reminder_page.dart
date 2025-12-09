// lib/features/reminder/presentation/pages/add_edit_reminder_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/reminder/presentation/bloc/reminder_bloc.dart';
import 'package:drift/drift.dart' as drift;
import 'package:grow_stroberi/features/reminder/data/reminder_repository.dart'; // FIX: Import Repository

class AddEditReminderPage extends StatefulWidget {
  final int? reminderId;
  const AddEditReminderPage({super.key, this.reminderId});

  @override
  State<AddEditReminderPage> createState() => _AddEditReminderPageState();
}

class _AddEditReminderPageState extends State<AddEditReminderPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _taskNameController;
  String _taskType = 'siram';
  int _repeatDays = 1;
  TimeOfDay _notifyTime = TimeOfDay.now();
  bool _isActive = true;

  Reminder? _initialReminder;

  @override
  void initState() {
    super.initState();
    _taskNameController = TextEditingController();

    if (widget.reminderId != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() async {
    // FIX: Akses Repository
    final repo = context.read<ReminderRepository>();

    // FIX: Menggunakan getSingle() dengan klausa where yang benar
    final reminder = await (repo.db.select(repo.db.reminders)
      ..where((r) => r.id.equals(widget.reminderId!)))
        .getSingle();

    if (mounted) {
      final parts = reminder.notifyTime.split(':');
      setState(() {
        _initialReminder = reminder;
        _taskNameController.text = reminder.taskName;
        _taskType = reminder.taskType;
        _repeatDays = reminder.repeatDays;
        _isActive = reminder.isActive;
        _notifyTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      });
    }
  }

  @override
  void dispose() {
    _taskNameController.dispose();
    super.dispose();
  }

  void _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _notifyTime,
    );
    if (pickedTime != null) {
      setState(() {
        _notifyTime = pickedTime;
      });
    }
  }

  void _saveReminder() {
    if (!_formKey.currentState!.validate()) return;

    final userId = (context.read<AuthBloc>().state as AuthAuthenticated).user.id;
    final timeString = '${_notifyTime.hour.toString().padLeft(2, '0')}:${_notifyTime.minute.toString().padLeft(2, '0')}';

    if (widget.reminderId == null) {
      // MODE ADD
      final companion = RemindersCompanion(
        taskName: drift.Value(_taskNameController.text),
        taskType: drift.Value(_taskType),
        repeatDays: drift.Value(_repeatDays),
        notifyTime: drift.Value(timeString),
        userId: drift.Value(userId),
        isActive: const drift.Value(true),
      );
      context.read<ReminderBloc>().add(AddReminder(companion: companion));
    } else {
      // MODE EDIT (UPDATE)
      // Menggunakan data lama (_initialReminder!) dan menimpanya dengan perubahan baru
      final updatedReminder = _initialReminder!.copyWith(
        taskName: _taskNameController.text,
        taskType: _taskType,
        repeatDays: _repeatDays,
        notifyTime: timeString,
        isActive: _isActive,
      );
      context.read<ReminderBloc>().add(UpdateReminder(reminder: updatedReminder));
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    const Color palePinkBackground = Color(0xFFFCF5F5);
    final isEditing = widget.reminderId != null;

    if (isEditing && _initialReminder == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: palePinkBackground,

      appBar: AppBar(
        title: Text(isEditing ? 'Edit Pengingat' : 'Pengingat Baru',
            style: GoogleFonts.poppins(color: Colors.grey.shade800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.grey.shade800),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tampilkan Toggle hanya saat mode Edit
              if (isEditing)
                SwitchListTile(
                  title: Text("Pengingat Aktif", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  value: _isActive,
                  onChanged: (bool value) {
                    setState(() { _isActive = value; });
                  },
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              if (isEditing) const SizedBox(height: 24),

              // Field 1: Nama Pengingat
              TextFormField(
                controller: _taskNameController,
                decoration: InputDecoration(
                  labelText: 'Nama Pengingat',
                  hintText: 'Cth: Siram Pagi',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none,),
                  filled: true, fillColor: Colors.white,
                ),
                validator: (value) => (value?.isEmpty ?? true) ? 'Tidak boleh kosong' : null,
              ),
              const SizedBox(height: 24),

              // Field 2: Tipe Tugas
              DropdownButtonFormField<String>(
                value: _taskType,
                decoration: InputDecoration(
                  labelText: 'Tipe Tugas',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none,),
                  filled: true, fillColor: Colors.white,
                ),
                items: [
                  DropdownMenuItem(value: 'siram', child: Text('Menyiram', style: GoogleFonts.poppins())),
                  DropdownMenuItem(value: 'pupuk', child: Text('Memberi Pupuk', style: GoogleFonts.poppins())),
                ],
                onChanged: (value) { if (value != null) setState(() => _taskType = value); },
              ),
              const SizedBox(height: 24),

              // Field 3: Ulangi Setiap
              DropdownButtonFormField<int>(
                value: _repeatDays,
                decoration: InputDecoration(
                  labelText: 'Ulangi Setiap',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none,),
                  filled: true, fillColor: Colors.white,
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 Hari (Setiap Hari)')),
                  DropdownMenuItem(value: 2, child: Text('2 Hari')),
                  DropdownMenuItem(value: 3, child: Text('3 Hari')),
                  DropdownMenuItem(value: 7, child: Text('7 Hari (Mingguan)')),
                  DropdownMenuItem(value: 14, child: Text('14 Hari (2 Minggu)')),
                ],
                onChanged: (value) { if (value != null) setState(() => _repeatDays = value); },
              ),
              const SizedBox(height: 24),

              // Field 4: Jam Notifikasi
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                tileColor: Colors.white,
                title: const Text('Jam Notifikasi'),
                subtitle: Text(_notifyTime.format(context), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade800)),
                trailing: Icon(Icons.edit_outlined, color: Colors.grey.shade700),
                onTap: _pickTime,
              ),
              const SizedBox(height: 40),

              // Tombol Simpan
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _saveReminder,
                child: Text(
                  isEditing ? 'Simpan Perubahan' : 'Simpan Pengingat',
                  style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}