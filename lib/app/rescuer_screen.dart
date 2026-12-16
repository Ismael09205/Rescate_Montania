import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/session/domain/app_user.dart';
import '../features/caida/presentation/bloc/fall_alerts_bloc.dart';
import '../features/caida/presentation/widgets/fall_alert_banner.dart';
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
      child: DefaultTabController(
        length: 2,
        child: BlocListener<ClimberPositionBloc, ClimberPositionState>(
          // Al abrir la pantalla, el clima se consulta con la primera posición.
          listenWhen: (previous, current) =>
              previous is! ClimberPositionLoaded &&
              current is ClimberPositionLoaded,
          listener: (context, _) {
            if (context.read<WeatherBloc>().state is WeatherNoPosition) {
              _requestWeather(context);
            }
          },
          child: RoleScaffold(
            user: user,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Mapa'),
                Tab(text: 'Chat'),
              ],
            ),
            body: Column(
              children: [
                const FallAlertBanner(),
                Expanded(
                  child: TabBarView(
                    children: [
                      Column(
                        children: [
                          const SizedBox(height: 8),
                          Builder(
                            builder: (context) => WeatherCard(
                              onRefresh: () => _requestWeather(context),
                            ),
                          ),
                          const Expanded(child: ClimberMapView()),
                        ],
                      ),
                      const ChatView(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Pide el clima con la posición actual del andinista.
  static void _requestWeather(BuildContext context) {
    final state = context.read<ClimberPositionBloc>().state;
    final position = state is ClimberPositionLoaded
        ? state.position.position
        : null;
    context.read<WeatherBloc>().add(WeatherRequested(position));
  }
}
