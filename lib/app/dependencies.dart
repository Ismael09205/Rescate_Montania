import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/ids/id_generator.dart';
import '../core/location/last_known_position.dart';
import '../core/network/dio_client.dart';
import '../core/network/realtime_table_data_source.dart';
import '../core/session/data/session_local_data_source.dart';
import '../core/session/data/session_repository_impl.dart';
import '../core/session/domain/app_users.dart';
import '../core/session/domain/usecases/enter_role.dart';
import '../core/session/domain/usecases/exit_role.dart';
import '../core/session/domain/usecases/get_saved_user.dart';
import '../core/session/presentation/session_cubit.dart';
import '../core/time/clock.dart';
import '../features/caida/data/datasources/fall_event_local_data_source.dart';
import '../features/caida/data/datasources/fall_event_remote_data_source.dart';
import '../features/caida/data/datasources/real_accelerometer_data_source.dart';
import '../features/caida/data/datasources/simulated_accelerometer_data_source.dart';
import '../features/caida/data/repositories/accelerometer_source_selector_impl.dart';
import '../features/caida/data/repositories/fall_event_repository_impl.dart';
import '../features/caida/domain/usecases/acknowledge_fall_alert.dart';
import '../features/caida/domain/usecases/control_sensor_source.dart';
import '../features/caida/domain/usecases/monitor_falls.dart';
import '../features/caida/domain/usecases/resolve_fall.dart';
import '../features/caida/domain/usecases/watch_fall_alerts.dart';
import '../features/caida/presentation/bloc/fall_alerts_bloc.dart';
import '../features/caida/presentation/bloc/fall_bloc.dart';
import '../features/chat/data/datasources/message_local_data_source.dart';
import '../features/chat/data/datasources/message_remote_data_source.dart';
import '../features/chat/data/repositories/chat_repository_impl.dart';
import '../features/chat/domain/entities/chat_message.dart';
import '../features/chat/domain/usecases/send_chat_message.dart';
import '../features/chat/domain/usecases/send_system_message.dart';
import '../features/chat/domain/usecases/watch_chat.dart';
import '../features/chat/presentation/bloc/chat_bloc.dart';
import '../features/clima/data/datasources/open_meteo_data_source.dart';
import '../features/clima/data/repositories/weather_repository_impl.dart';
import '../features/clima/domain/usecases/get_current_weather.dart';
import '../features/clima/presentation/bloc/weather_bloc.dart';
import '../features/ubicacion/data/datasources/geolocator_data_source.dart';
import '../features/ubicacion/data/datasources/position_local_data_source.dart';
import '../features/ubicacion/data/datasources/position_remote_data_source.dart';
import '../features/ubicacion/data/repositories/gps_repository_impl.dart';
import '../features/ubicacion/data/repositories/position_repository_impl.dart';
import '../features/ubicacion/domain/usecases/discard_pending_positions.dart';
import '../features/ubicacion/domain/usecases/open_location_settings.dart';
import '../features/ubicacion/domain/usecases/request_location_access.dart';
import '../features/ubicacion/domain/usecases/retry_pending_positions.dart';
import '../features/ubicacion/domain/usecases/save_position.dart';
import '../features/ubicacion/domain/usecases/watch_climber_position.dart';
import '../features/ubicacion/domain/usecases/watch_gps_positions.dart';
import '../features/ubicacion/domain/usecases/watch_gps_service.dart';
import '../features/ubicacion/presentation/bloc/climber_position_bloc.dart';
import '../features/ubicacion/presentation/bloc/location_tracking_bloc.dart';

/// Une las capas: crea los repositorios una vez y los BLoC de cada pantalla.
class AppDependencies {
  AppDependencies(SupabaseClient client) {
    final realtime = RealtimeTableDataSource(client);
    _positions = PositionRepositoryImpl(
      PositionLocalDataSource(),
      PositionRemoteDataSource(client, realtime),
    );
    _gps = GpsRepositoryImpl(GeolocatorDataSource());
    _chat = ChatRepositoryImpl(
      MessageLocalDataSource(),
      MessageRemoteDataSource(client, realtime),
    );
    _falls = FallEventRepositoryImpl(
      FallEventLocalDataSource(),
      FallEventRemoteDataSource(client, realtime),
    );
    _weather = WeatherRepositoryImpl(OpenMeteoDataSource(createDio()));

    final sessionRepository = SessionRepositoryImpl(SessionLocalDataSource());
    sessionCubit = SessionCubit(
      getSavedUser: GetSavedUser(sessionRepository),
      enterRole: EnterRole(sessionRepository),
      exitRole: ExitRole(
        sessionRepository,
        exitTasks: [DiscardPendingPositions(_positions)],
      ),
    );
  }

  static final _climberId = AppUsers.climber.id;

  final Clock clock = const SystemClock();
  final IdGenerator _ids = const UuidIdGenerator();
  final _lastKnownPosition = LastKnownPosition();

  late final SessionCubit sessionCubit;
  late final PositionRepositoryImpl _positions;
  late final GpsRepositoryImpl _gps;
  late final ChatRepositoryImpl _chat;
  late final FallEventRepositoryImpl _falls;
  late final WeatherRepositoryImpl _weather;

  /// Envíos pendientes de mensajes y alertas: siguen aunque se salga del rol.
  void startBackgroundRetries() {
    _chat.startAutoRetry();
    _falls.startAutoRetry();
  }

  LocationTrackingBloc createLocationTrackingBloc() => LocationTrackingBloc(
    requestAccess: RequestLocationAccess(_gps),
    watchPositions: WatchGpsPositions(_gps, _lastKnownPosition),
    watchService: WatchGpsService(_gps),
    savePosition: SavePosition(_positions, _ids, climberId: _climberId),
    retryPending: RetryPendingPositions(_positions),
    openSettings: OpenLocationSettings(_gps),
  );

  ClimberPositionBloc createClimberPositionBloc() => ClimberPositionBloc(
    watchPosition: WatchClimberPosition(_positions, climberId: _climberId),
  );

  WeatherBloc createWeatherBloc() =>
      WeatherBloc(getCurrentWeather: GetCurrentWeather(_weather));

  ChatBloc createChatBloc(SenderRole myRole) => ChatBloc(
    watchChat: WatchChat(_chat, climberId: _climberId),
    sendMessage: SendChatMessage(_chat, _ids, clock, climberId: _climberId),
    myRole: myRole,
  );

  /// Cada pantalla del andinista crea su selector: siempre inicia con el sensor real.
  FallBloc createFallBloc() {
    final selector = AccelerometerSourceSelectorImpl(
      RealAccelerometerDataSource(),
      SimulatedAccelerometerDataSource(clock),
    );
    return FallBloc(
      monitorFalls: MonitorFalls(selector),
      controlSource: ControlSensorSource(selector),
      resolveFall: ResolveFall(
        repository: _falls,
        systemMessages: SendSystemMessage(_chat),
        ids: _ids,
        clock: clock,
        lastKnownPosition: _lastKnownPosition,
        climberId: _climberId,
      ),
      clock: clock,
    );
  }

  FallAlertsBloc createFallAlertsBloc() => FallAlertsBloc(
    watchAlerts: WatchFallAlerts(_falls, climberId: _climberId),
    acknowledge: AcknowledgeFallAlert(_falls),
  );
}
