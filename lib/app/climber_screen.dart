import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/session/domain/app_user.dart';
import '../core/theme/app_dimens.dart';
import '../core/widgets/sliding_layer.dart';
import '../features/caida/presentation/bloc/fall_bloc.dart';
import '../features/caida/presentation/widgets/fall_countdown_overlay.dart';
import '../features/caida/presentation/widgets/sensor_card.dart';
import '../features/chat/domain/entities/chat_message.dart';
import '../features/chat/presentation/bloc/chat_bloc.dart';
import '../features/chat/presentation/widgets/chat_view.dart';
import '../features/ubicacion/presentation/bloc/location_tracking_bloc.dart';
import '../features/ubicacion/presentation/widgets/location_status_card.dart';
import 'dependencies.dart';
import 'widgets/role_scaffold.dart';

/// Pantalla del andinista: comparte su posición, chatea y vigila caídas
/// mientras está abierta.
class ClimberScreen extends StatelessWidget {
  const ClimberScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              deps.createLocationTrackingBloc()..add(const TrackingStarted()),
        ),
        BlocProvider(
          create: (_) =>
              deps.createChatBloc(SenderRole.climber)..add(const ChatOpened()),
        ),
        BlocProvider(
          create: (_) =>
              deps.createFallBloc()..add(const FallMonitoringStarted()),
        ),
      ],
      child: _ClimberView(user: user),
    );
  }
}

class _ClimberView extends StatefulWidget {
  const _ClimberView({required this.user});

  final AppUser user;

  @override
  State<_ClimberView> createState() => _ClimberViewState();
}

class _ClimberViewState extends State<_ClimberView> {
  bool _chatOpen = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BlocSelector<FallBloc, FallState, bool>(
          selector: (state) => state.phase != FallPhase.countdown,
          builder: (context, canExit) => RoleScaffold(
            user: widget.user,
            canExit: canExit,
            chatOpen: _chatOpen,
            onToggleChat: () => setState(() => _chatOpen = !_chatOpen),
            // Las dos vistas siguen vivas: la onda y el chat no se reinician.
            body: SlidingLayer(
              open: _chatOpen,
              base: ListView(
                padding: const EdgeInsets.all(AppSpace.screen),
                children: const [
                  SensorCard(),
                  SizedBox(height: AppSpace.betweenCards),
                  SimulatorCard(),
                  SizedBox(height: AppSpace.betweenCards),
                  LocationStatusCard(),
                ],
              ),
              layer: const ChatView(),
            ),
          ),
        ),
        // La cuenta regresiva cubre todo, también el chat.
        const Positioned.fill(child: FallCountdownOverlay()),
      ],
    );
  }
}
