import 'package:five_jars_ultra/core/config/app_bloc_observer.dart';
import 'package:five_jars_ultra/core/config/env_config.dart';
import 'package:five_jars_ultra/core/config/injection_container.dart' as di;
import 'package:five_jars_ultra/core/config/router/router.dart';
import 'package:five_jars_ultra/core/state/app_state_cubit.dart';
import 'package:five_jars_ultra/core/state/theme_cubit.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_bloc.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_event.dart';
import 'package:five_jars_ultra/shared/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  timeDilation = 1.0; // TODO: Remove this line before production

  // Set the global logger to print in this format
  Logger.root.onRecord.listen((record) {
    debugPrint(
      '${record.level.name} '
      '[${record.loggerName}] '
      '${record.time}: '
      '${record.message}',
    );
  });

  Bloc.observer = AppBlocObserver();

  // Initialize Dependency Injections the Holy Grail
  await di.init();

  // Use the get_it initalized config to set the logger level
  final envConfig = di.serviceLocator<EnvConfig>();
  Logger.root.level = envConfig.env == 'prod' ? Level.WARNING : Level.FINE;

  // Ensure portrait orientation
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  if (_isDesktop) {
    await _setUpWindow();
  }

  runApp(const App());
}

/// Whether this is a desktop app. A browser reports the OS it runs on as its
/// target platform, so the web has to be excluded explicitly
bool get _isDesktop =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      _ => false,
    };

/// Sets the initial and minimum window size. Works only on desktop
Future<void> _setUpWindow() async {
  await windowManager.ensureInitialized();

  const options = WindowOptions(
    size: Size(1280, 720),
    minimumSize: Size(640, 360),
    center: true,
    title: 'Five Jars Ultra',
  );

  windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false, // Run this immediately to check for an existing session
          create: (_) {
            final bloc = di.serviceLocator<AuthSessionBloc>();
            bloc.add(AppStarted());
            return bloc;
          },
        ),
        BlocProvider(
          lazy: false, // Run this immediately to set the app state to loading
          create: (_) {
            final cubit = di.serviceLocator<AppStateCubit>();
            // Set the splash screen until the session bloc is determined
            cubit.runTasks(
              tasks: [di.serviceLocator<AuthSessionBloc>().isReady],
            );

            return cubit;
          },
        ),
        BlocProvider(
          lazy: false, // Run this immediately to load the saved theme mode
          create: (_) => di.serviceLocator<ThemeCubit>(),
        ),
      ],
      child: const AppView(),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    final router = di.serviceLocator<AppRouter>().config;
    final themeMode = context.watch<ThemeCubit>().state;

    return MaterialApp.router(
      scaffoldMessengerKey: di.snackbarKey,
      title: '5 Jars Ultra',
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode:
          themeMode, // The theme is reactive to changes in the ThemeCubit
    );
  }
}
