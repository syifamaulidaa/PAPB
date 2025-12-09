// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:grow_stroberi/core/di/service_locator.dart';
import 'package:grow_stroberi/core/routes/app_router.dart';

// Repository
import 'package:grow_stroberi/features/auth/data/auth_repository.dart';
import 'package:grow_stroberi/features/guide/data/guide_repository.dart';
import 'package:grow_stroberi/features/reminder/data/reminder_repository.dart';
import 'package:grow_stroberi/features/troubleshoot/data/troubleshoot_repository.dart';

// ⬇️ BARU (Profile Repository)
import 'package:grow_stroberi/features/profile/data/profile_repository.dart';

// BLoC
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/reminder/presentation/bloc/reminder_bloc.dart';
import 'package:grow_stroberi/features/guide/presentation/bloc/guide_bloc.dart';

// ⬇️ BARU (Profile Bloc)
import 'package:grow_stroberi/features/profile/presentation/bloc/profile_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => sl<AuthRepository>()),
        RepositoryProvider(create: (context) => sl<GuideRepository>()),
        RepositoryProvider(create: (context) => sl<ReminderRepository>()),
        RepositoryProvider(create: (context) => sl<TroubleshootRepository>()),

        // ⬇️ BARU: Tambah Profile Repository
        RepositoryProvider(create: (context) => sl<ProfileRepository>()),
      ],

      child: MultiBlocProvider(
        providers: [
          // AuthBloc
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            )..add(AuthAppStarted()),
          ),

          // ReminderBloc
          BlocProvider<ReminderBloc>(
            create: (context) => ReminderBloc(
              repository: context.read<ReminderRepository>(),
            ),
          ),

          // GuideBloc
          BlocProvider<GuideBloc>(
            create: (context) => GuideBloc(
              repository: context.read<GuideRepository>(),
            ),
          ),

          // ⬇️ BARU: ProfileBloc
          BlocProvider<ProfileBloc>(
            create: (context) => ProfileBloc(
              authBloc: context.read<AuthBloc>(),
              repository: context.read<ProfileRepository>(),
            ),
          ),
        ],

        child: Builder(
          builder: (context) {
            final goRouter = AppRouter(
              authBloc: context.read<AuthBloc>(),
            ).router;

            return MaterialApp.router(
              title: 'GrowStroberi',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
                useMaterial3: true,
                textTheme: GoogleFonts.poppinsTextTheme(),
              ),
              routerConfig: goRouter,
            );
          },
        ),
      ),
    );
  }
}
