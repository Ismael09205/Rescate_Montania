import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/app/home_screen.dart';
import 'package:rescate_montania/app/widgets/role_scaffold.dart';
import 'package:rescate_montania/core/session/presentation/session_cubit.dart';
import 'package:rescate_montania/core/session/presentation/session_state.dart';

import '../fake_session_repository.dart';
import '../session_cubit_factory.dart';

/// Inicio y pantalla de rol, sin el contenido de cada feature.
Widget _app(SessionCubit cubit) => BlocProvider.value(
  value: cubit,
  child: MaterialApp(
    home: BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) => switch (state) {
        SessionActive(:final user) => RoleScaffold(
          user: user,
          body: const SizedBox(),
        ),
        _ => const HomeScreen(),
      },
    ),
  ),
);

void main() {
  testWidgets('entrar con un rol y salir vuelve al inicio', (tester) async {
    final cubit = buildSessionCubit(FakeSessionRepository());
    await cubit.restore();
    await tester.pumpWidget(_app(cubit));

    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();
    expect(find.text('Andinista'), findsOneWidget);

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });

  testWidgets('el botón atrás sale del rol', (tester) async {
    final cubit = buildSessionCubit(FakeSessionRepository());
    await cubit.restore();
    await tester.pumpWidget(_app(cubit));

    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();
    expect(find.text('Rescatista'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });
}
