import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/time/clock.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/periodic_builder.dart';
import '../../../../core/widgets/status_message.dart';
import '../../domain/entities/climber_position.dart';
import '../bloc/climber_position_bloc.dart';

/// Mapa del rescatista con la última posición del andinista.
class ClimberMapView extends StatelessWidget {
  const ClimberMapView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClimberPositionBloc, ClimberPositionState>(
      builder: (context, state) => switch (state) {
        ClimberPositionLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        ClimberPositionEmpty() => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: StatusMessage(
              icon: Icons.location_off,
              title: 'Aún no hay posiciones del andinista',
              message:
                  'El marcador aparecerá cuando el andinista comparta '
                  'su posición.',
            ),
          ),
        ),
        ClimberPositionFailure() => Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: StatusMessage(
              icon: Icons.cloud_off,
              color: Theme.of(context).colorScheme.error,
              title: 'No se pudo cargar la posición del andinista',
              actionLabel: 'Reintentar',
              onAction: () => context.read<ClimberPositionBloc>().add(
                const ClimberPositionWatchRequested(),
              ),
            ),
          ),
        ),
        ClimberPositionLoaded(:final position) => Column(
          children: [
            Expanded(child: _PositionMap(position: position)),
            _PositionDetails(position: position),
          ],
        ),
      },
    );
  }
}

class _PositionMap extends StatefulWidget {
  const _PositionMap({required this.position});

  final ClimberPosition position;

  @override
  State<_PositionMap> createState() => _PositionMapState();
}

class _PositionMapState extends State<_PositionMap> {
  static const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _userAgentPackageName = 'ec.andinismo.rescate_montania';

  final _controller = MapController();
  bool _ready = false;

  LatLng get _point => LatLng(
    widget.position.position.latitude,
    widget.position.position.longitude,
  );

  @override
  void didUpdateWidget(covariant _PositionMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // El marcador se mueve sin recargar la pantalla.
    if (_ready && oldWidget.position.id != widget.position.id) {
      _controller.move(_point, _controller.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _point,
            initialZoom: 14,
            onMapReady: () => _ready = true,
          ),
          children: [
            TileLayer(
              urlTemplate: _tileUrl,
              userAgentPackageName: _userAgentPackageName,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _point,
                  width: 48,
                  height: 48,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_pin,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            color: Colors.white70,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: const Text('© OpenStreetMap contributors'),
          ),
        ),
      ],
    );
  }
}

/// Coordenadas, altitud y hora: se ven aunque el mapa no cargue.
class _PositionDetails extends StatelessWidget {
  const _PositionDetails({required this.position});

  final ClimberPosition position;

  @override
  Widget build(BuildContext context) {
    final p = position.position;
    final clock = context.read<Clock>();
    final altitude = p.altitudeM;
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: PeriodicBuilder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Última posición del andinista: '
                '${TimeFormat.age(p.recordedAt, clock.nowUtc())}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Hora: ${TimeFormat.ecuadorTimeWithSeconds(p.recordedAt)} '
                '(hora de Ecuador)',
              ),
              Text(
                'Coordenadas: ${p.latitude.toStringAsFixed(5)}, '
                '${p.longitude.toStringAsFixed(5)}',
              ),
              Text(
                altitude == null
                    ? 'Altitud: sin dato'
                    : 'Altitud: ${altitude.round()} m',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
