import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/periodic_builder.dart';
import '../../../../core/widgets/state_message.dart';
import '../../domain/location_constants.dart';
import '../bloc/location_tracking_bloc.dart';

/// Estado de la ubicación en la pantalla del andinista. Si no se comparte la
/// posición, lo dice con claridad.
class LocationStatusCard extends StatefulWidget {
  const LocationStatusCard({super.key});

  @override
  State<LocationStatusCard> createState() => _LocationStatusCardState();
}

class _LocationStatusCardState extends State<LocationStatusCard> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Al volver de los ajustes se comprueba otra vez el permiso y el GPS, sin
    // volver a mostrar el cuadro del permiso.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final bloc = context.read<LocationTrackingBloc>();
        if (bloc.state.status != TrackingStatus.tracking) {
          bloc.add(const TrackingStarted(askPermission: false));
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationTrackingBloc, LocationTrackingState>(
      builder: (context, state) {
        final bloc = context.read<LocationTrackingBloc>();
        final problem = switch (state.status) {
          TrackingStatus.checking || TrackingStatus.tracking => false,
          _ => true,
        };
        return AppCard(
          color: problem ? AppColors.dangerSurface : AppColors.surface,
          borderColor: problem ? AppColors.danger : null,
          child: switch (state.status) {
            TrackingStatus.checking => const StateMessage(
              icon: Icons.location_searching,
              title: 'Comprobando la ubicación…',
            ),
            TrackingStatus.tracking => _Tracking(state: state),
            TrackingStatus.denied => StateMessage(
              icon: Icons.location_disabled,
              color: AppColors.danger,
              title: 'Permiso de ubicación negado',
              message: _permissionReason,
              actions: [
                StateAction(
                  'Conceder permiso',
                  () => bloc.add(const TrackingStarted()),
                ),
              ],
            ),
            TrackingStatus.deniedForever => StateMessage(
              icon: Icons.location_disabled,
              color: AppColors.danger,
              title: 'Permiso de ubicación negado',
              message:
                  '$_permissionReason Actívalo en los ajustes de la app, en '
                  'Permisos > Ubicación.',
              actions: [
                StateAction(
                  'Abrir ajustes',
                  () => bloc.add(const TrackingSettingsRequested()),
                ),
              ],
            ),
            TrackingStatus.serviceDisabled => StateMessage(
              icon: Icons.gps_off,
              color: AppColors.danger,
              title: 'El GPS está apagado',
              message:
                  'Tu posición no se está compartiendo. Enciende la '
                  'ubicación para que el rescatista pueda verte en el mapa.',
              actions: [
                StateAction(
                  'Abrir ajustes',
                  () => bloc.add(const TrackingSettingsRequested()),
                ),
              ],
            ),
            TrackingStatus.error => StateMessage(
              icon: Icons.error_outline,
              color: AppColors.danger,
              title: 'No se pudo obtener la ubicación',
              message: 'Tu posición no se está compartiendo.',
              actions: [
                StateAction(
                  'Reintentar',
                  () => bloc.add(const TrackingStarted()),
                ),
              ],
            ),
          },
        );
      },
    );
  }
}

const _permissionReason =
    'Tu posición no se está compartiendo. La app necesita tu ubicación para '
    'que el rescatista vea en el mapa dónde estás y pueda ir a buscarte si '
    'sufres una caída.';

class _Tracking extends StatelessWidget {
  const _Tracking({required this.state});

  final LocationTrackingState state;

  @override
  Widget build(BuildContext context) {
    final saved = state.lastSaved;
    final clock = context.read<Clock>();
    return StateMessage(
      icon: Icons.my_location,
      color: AppColors.accent,
      title:
          'Compartiendo tu posición cada '
          '${positionSaveInterval.inSeconds} segundos',
      // Se muestra la posición que ve el rescatista, no cada lectura del GPS.
      footer: saved != null
          ? PeriodicBuilder(
              builder: (_) => Text(
                'Última posición guardada: '
                '${TimeFormat.ecuadorTimeWithSeconds(saved.recordedAt)} '
                '(${TimeFormat.age(saved.recordedAt, clock.nowUtc())})',
                style: AppTextStyles.label,
              ),
            )
          : Text(
              state.lastFix == null ? 'Esperando señal del GPS…' : 'GPS listo. La primera posición se guarda en unos segundos.',
              style: AppTextStyles.label,
            ),
    );
  }
}
