import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/session/domain/app_user.dart';
import '../core/theme/app_dimens.dart';
import '../core/widgets/sliding_layer.dart';
import '../features/caida/presentation/bloc/fall_alerts_bloc.dart';
import '../features/caida/presentation/widgets/fall_alert_overlay.dart';
import '../features/chat/domain/entities/chat_message.dart';
import '../features/chat/presentation/bloc/chat_bloc.dart';
import '../features/chat/presentation/widgets/chat_view.dart';
import '../features/clima/presentation/bloc/weather_bloc.dart';
import '../features/clima/presentation/widgets/weather_card.dart';
import '../features/ubicacion/presentation/bloc/climber_position_bloc.dart';
import '../features/ubicacion/presentation/widgets/climber_map_view.dart';
import 'dependencies.dart';
import 'widgets/role_scaffold.dart';

/// Pantalla del rescatista: mapa, clima, chat y avisos de posible caída.
class RescuerScreen extends StatelessWidget {
  const RescuerScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              deps.createClimberPositionBloc()
                ..add(const ClimberPositionWatchRequested()),
        ),
        BlocProvider(create: (_) => deps.createWeatherBloc()),
        BlocProvider(
          create: (_) =>
              deps.createChatBloc(SenderRole.rescuer)..add(const ChatOpened()),
        ),
        BlocProvider(
          create: (_) =>
              deps.createFallAlertsBloc()
                ..add(const FallAlertsWatchRequested()),
        ),
      ],
      child: _RescuerView(user: user),
    );
  }
}

class _RescuerView extends StatefulWidget {
  const _RescuerView({required this.user});

  final AppUser user;

  @override
  State<_RescuerView> createState() => _RescuerViewState();
}

class _RescuerViewState extends State<_RescuerView> {
  bool _chatOpen = false;

  /// Pide el clima con la posición actual del andinista.
  void _requestWeather() {
    final state = context.read<ClimberPositionBloc>().state;
    final position = state is ClimberPositionLoaded
        ? state.position.position
        : null;
    context.read<WeatherBloc>().add(WeatherRequested(position));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClimberPositionBloc, ClimberPositionState>(
      // Al abrir la pantalla, el clima se consulta con la primera posición.
      listenWhen: (previous, current) =>
          previous is! ClimberPositionLoaded &&
          current is ClimberPositionLoaded,
      listener: (context, _) {
        if (context.read<WeatherBloc>().state is WeatherNoPosition) {
          _requestWeather();
        }
      },
      child: RoleScaffold(
        user: widget.user,
        chatOpen: _chatOpen,
        onToggleChat: () => setState(() => _chatOpen = !_chatOpen),
        body: Stack(
          children: [
            Column(
              children: [
                const FallConnectionWarning(),
                Expanded(
                  child: SlidingLayer(
                    open: _chatOpen,
                    base: Column(
                      children: [
                        // El mapa ocupa cerca del 60 % de la pantalla.
                        Expanded(
                          flex: 6,
                          child:
                              BlocSelector<
                                FallAlertsBloc,
                                FallAlertsState,
                                bool
                              >(
                                selector: (state) => state.alerts.isNotEmpty,
                                builder: (context, alertActive) =>
                                    ClimberMapView(alertActive: alertActive),
                              ),
                        ),
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpace.screen),
                            child: WeatherCard(onRefresh: _requestWeather),
                          ),
                        ),
                      ],
                    ),
                    layer: const ChatView(),
                  ),
                ),
              ],
            ),
            // El aviso queda encima de todo, también del chat.
            const Positioned.fill(child: FallAlertOverlay()),
          ],
        ),
      ),
    );
  }
}
