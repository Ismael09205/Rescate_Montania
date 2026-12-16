import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/session/domain/app_role.dart';
import '../core/session/presentation/session_cubit.dart';

/// Pantalla de inicio: se elige el rol (HU001, escenario 1).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton(
                onPressed: () => session.enter(AppRole.climber),
                child: const Text('Entrar como andinista'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => session.enter(AppRole.rescuer),
                child: const Text('Entrar como rescatista'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
