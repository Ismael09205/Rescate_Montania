import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/clock.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/periodic_builder.dart';
import '../../../../core/widgets/status_message.dart';
import '../../domain/location_constants.dart';
import '../bloc/location_tracking_bloc.dart';

/// Estado de la ubicación en la pantalla del andinista.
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
    // Al volver de los ajustes se comprueba otra vez el permiso y el GPS.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final bloc = context.read<LocationTrackingBloc>();
        if (bloc.state.status != TrackingStatus.tracking) {
          bloc.add(const TrackingStarted());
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
    final error = Theme.of(context).colorScheme.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<LocationTrackingBloc, LocationTrackingState>(
          builder: (context, state) {
            final bloc = context.read<LocationTrackingBloc>();
            return switch (state.status) {
              TrackingStatus.checking => const StatusMessage(
                icon: Icons.location_searching,
                title: 'Comprobando la ubicación…',
              ),
              TrackingStatus.tracking => _Tracking(state: state),
              TrackingStatus.denied => StatusMessage(
                icon: Icons.location_disabled,
                color: error,
                title: 'Permiso de ubicación negado',
                message: _permissionReason,
                actionLabel: 'Conceder permiso',
                onAction: () => bloc.add(const TrackingStarted()),
              ),
              TrackingStatus.deniedForever => StatusMessage(
                icon: Icons.location_disabled,
                color: error,
                title: 'Permiso de ubicación negado',
                message:
                    '$_permissionReason\n\nActívalo en los ajustes de la '
                    'app, en Permisos > Ubicación.',
                actionLabel: 'Abrir ajustes',
                onAction: () => bloc.add(const TrackingSettingsRequested()),
              ),
              TrackingStatus.serviceDisabled => StatusMessage(
                icon: Icons.gps_off,
                color: error,
                title: 'El GPS está apagado',
                message:
                    'Tu posición no se está compartiendo. Enciende la '
                    'ubicación del teléfono para que el rescatista pueda '
                    'verte en el mapa.',
                actionLabel: 'Abrir ajustes de ubicación',
                onAction: () => bloc.add(const TrackingSettingsRequested()),
              ),
              TrackingStatus.error => StatusMessage(
                icon: Icons.error_outline,
                color: error,
                title: 'No se pudo obtener la ubicación',
                message: 'Tu posición no se está compartiendo.',
                actionLabel: 'Reintentar',
                onAction: () => bloc.add(const TrackingStarted()),
              ),
            };
          },
        ),
      ),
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
    final fix = state.lastFix;
    final clock = context.read<Clock>();
    return StatusMessage(
      icon: Icons.my_location,
      color: Colors.green.shade700,
      title:
          'Compartiendo tu posición cada '
          '${positionSaveInterval.inSeconds} segundos',
      footer: fix == null
          ? const Text('Esperando señal del GPS…')
          : PeriodicBuilder(
              builder: (_) => Text(
                'Última lectura del GPS: '
                '${TimeFormat.ecuadorTimeWithSeconds(fix.recordedAt)} '
                '(${TimeFormat.age(fix.recordedAt, clock.nowUtc())})',
              ),
            ),
    );
  }
}
