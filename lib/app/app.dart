import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/session/domain/app_role.dart';
import '../core/session/presentation/session_cubit.dart';
import '../core/session/presentation/session_state.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../core/time/clock.dart';
import 'climber_screen.dart';
import 'dependencies.dart';
import 'home_screen.dart';
import 'rescuer_screen.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.sessionCubit,
    required this.dependencies,
    this.clock = const SystemClock(),
  });

  final SessionCubit sessionCubit;

  final AppDependencies dependencies;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Clock>.value(value: clock),
        RepositoryProvider<AppDependencies>.value(value: dependencies),
      ],
      child: BlocProvider.value(
        value: sessionCubit,
        child: MaterialApp(
          title: 'Rescate Montaña',
          theme: AppTheme.dark,
          debugShowCheckedModeBanner: false,
          home: BlocBuilder<SessionCubit, SessionState>(
            builder: (context, state) => AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.slow),
              switchInCurve: AppMotion.curve,
              switchOutCurve: AppMotion.curve,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: KeyedSubtree(
                key: ValueKey(_screenKey(state)),
                child: switch (state) {
                  SessionLoading() => const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  ),
                  SessionSignedOut() => const HomeScreen(),
                  SessionActive(:final user) => switch (user.role) {
                    AppRole.climber => ClimberScreen(user: user),
                    AppRole.rescuer => RescuerScreen(user: user),
                  },
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _screenKey(SessionState state) => switch (state) {
    SessionLoading() => 'loading',
    SessionSignedOut() => 'home',
    SessionActive(:final user) => user.role.name,
  };
}
