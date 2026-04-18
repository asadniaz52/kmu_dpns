import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_router.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'injection_container.dart';

import 'features/canvas/presentation/bloc/canvas_bloc.dart';
import 'features/notebook/presentation/bloc/notebook_bloc.dart';
import 'features/classroom/presentation/bloc/classroom_bloc.dart';
import 'core/storage/hive_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Local Storage
  await HiveStorage.init();

  // Dependency Injection
  await initDependencies();

  // Check auth state on startup
  sl<AuthBloc>().add(const AuthCheckRequested());

  runApp(const KmuDpnsApp());
}

class KmuDpnsApp extends StatelessWidget {
  const KmuDpnsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: sl<AuthBloc>()),
        BlocProvider<NotebookBloc>.value(value: sl<NotebookBloc>()),
        BlocProvider<CanvasBloc>(create: (_) => sl<CanvasBloc>()),
        BlocProvider<ClassroomBloc>.value(value: sl<ClassroomBloc>()),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.createRouter(context.read<AuthBloc>());
          return MaterialApp.router(
            title: 'KMU Practicals',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
