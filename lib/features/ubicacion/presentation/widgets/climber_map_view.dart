import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/one_line_text.dart';
import '../../../../core/widgets/periodic_builder.dart';
import '../../../../core/widgets/state_message.dart';
import '../../domain/entities/climber_position.dart';
import '../bloc/climber_position_bloc.dart';

/// Mapa del rescatista con la última posición del andinista.
class ClimberMapView extends StatelessWidget {
  const ClimberMapView({super.key, this.alertActive = false});

  /// Hay un aviso de posible caída: el mapa se oscurece y el marcador pasa a rojo.
  final bool alertActive;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClimberPositionBloc, ClimberPositionState>(
      builder: (context, state) => switch (state) {
        ClimberPositionLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        ClimberPositionEmpty() => const Padding(
          padding: EdgeInsets.all(AppSpace.l),
          child: Center(
            child: StateMessage(
              icon: Icons.location_off,
              title: 'Aún no hay posiciones del andinista',
              message:
                  'El marcador aparecerá cuando el andinista comparta su '
                  'posición.',
            ),
          ),
        ),
        ClimberPositionFailure() => Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Center(
            child: StateMessage(
              icon: Icons.cloud_off,
              color: AppColors.danger,
              title: 'No se pudo cargar la posición del andinista',
              actions: [
                StateAction(
                  'Reintentar',
                  () => context.read<ClimberPositionBloc>().add(
                    const ClimberPositionWatchRequested(),
                  ),
                ),
              ],
            ),
          ),
        ),
        ClimberPositionLoaded(:final position) => _PositionMap(
          position: position,
          alertActive: alertActive,
        ),
      },
    );
  }
}

class _PositionMap extends StatefulWidget {
  const _PositionMap({required this.position, required this.alertActive});

  final ClimberPosition position;
  final bool alertActive;

  @override
  State<_PositionMap> createState() => _PositionMapState();
}

class _PositionMapState extends State<_PositionMap> {
  static const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _userAgentPackageName = 'ec.andinismo.rescate_montania';
  static const _markerWidth = 220.0;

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
    final color = widget.alertActive ? AppColors.danger : AppColors.accent;
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _point,
            initialZoom: 14,
            backgroundColor: AppColors.background,
            onMapReady: () => _ready = true,
          ),
          children: [
            TileLayer(
              urlTemplate: _tileUrl,
              userAgentPackageName: _userAgentPackageName,
              tileBuilder: darkModeTileBuilder,
            ),
            if (widget.alertActive)
              IgnorePointer(
                child: ColoredBox(
                  color: AppColors.background.withValues(alpha: 0.5),
                  child: const SizedBox.expand(),
                ),
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _point,
                  width: _markerWidth,
                  height: AppSize.markerArea,
                  child: _MarkerWithAge(
                    recordedAt: widget.position.position.recordedAt,
                    color: color,
                    alert: widget.alertActive,
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          left: AppSpace.s,
          right: AppSpace.s,
          top: AppSpace.s,
          child: _PositionDetails(position: widget.position),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: ColoredBox(
            color: AppColors.background.withValues(alpha: 0.8),
            child: const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpace.s,
                vertical: AppSpace.xs,
              ),
              child: Text(
                '© OpenStreetMap contributors',
                style: AppTextStyles.label,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Marcador con pulso de radar y, a su lado, la antigüedad de la posición.
class _MarkerWithAge extends StatelessWidget {
  const _MarkerWithAge({
    required this.recordedAt,
    required this.color,
    required this.alert,
  });

  final DateTime recordedAt;
  final Color color;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final clock = context.read<Clock>();
    const half = _PositionMapState._markerWidth / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: half - AppSize.markerArea / 2,
          top: 0,
          width: AppSize.markerArea,
          height: AppSize.markerArea,
          child: RadarPulse(color: color, fast: alert),
        ),
        Positioned(
          left: half + AppSize.markerDot,
          top: AppSize.markerArea / 2 - AppSize.icon / 2 - AppSpace.xs,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.s,
                vertical: AppSpace.xs,
              ),
              child: PeriodicBuilder(
                builder: (_) => Text(
                  TimeFormat.age(recordedAt, clock.nowUtc()),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Punto con ondas que se expanden. Lento en calma, rápido en alerta.
/// Si las animaciones del teléfono están desactivadas, se dibuja fijo.
class RadarPulse extends StatefulWidget {
  const RadarPulse({super.key, required this.color, this.fast = false});

  final Color color;
  final bool fast;

  @override
  State<RadarPulse> createState() => _RadarPulseState();
}

class _RadarPulseState extends State<RadarPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  Duration get _duration => widget.fast
      ? const Duration(milliseconds: 1400)
      : const Duration(milliseconds: 2800);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant RadarPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fast != widget.fast) {
      _controller.duration = _duration;
      _sync(restart: true);
    }
  }

  void _sync({bool restart = false}) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.6;
    } else if (restart || !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _RadarPainter(
          progress: _controller,
          color: widget.color,
          rings: widget.fast ? 3 : 2,
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.progress,
    required this.color,
    required this.rings,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;
    for (var i = 0; i < rings; i++) {
      final t = (progress.value + i / rings) % 1.0;
      final radius =
          AppSize.markerDot / 2 + t * (maxRadius - AppSize.markerDot / 2);
      final opacity = math.max(0.0, 1 - t) * 0.55;
      canvas
        ..drawCircle(
          center,
          radius,
          Paint()..color = color.withValues(alpha: opacity * 0.35),
        )
        ..drawCircle(
          center,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = color.withValues(alpha: opacity),
        );
    }
    canvas
      ..drawCircle(
        center,
        AppSize.markerDot / 2 + 4,
        Paint()..color = AppColors.background,
      )
      ..drawCircle(center, AppSize.markerDot / 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.color != color || old.rings != rings;
}

/// Coordenadas, altitud y hora: se ven aunque el mapa no cargue.
class _PositionDetails extends StatelessWidget {
  const _PositionDetails({required this.position});

  final ClimberPosition position;

  @override
  Widget build(BuildContext context) {
    final p = position.position;
    final altitude = p.altitudeM;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.m,
          vertical: AppSpace.s,
        ),
        child: Row(
          children: [
            _Detail(
              label: 'Coordenadas',
              value:
                  '${p.latitude.toStringAsFixed(5)}, '
                  '${p.longitude.toStringAsFixed(5)}',
              flex: 3,
            ),
            _Detail(
              label: 'Altitud',
              value: altitude == null ? 'Sin dato' : '${altitude.round()} m',
              flex: 2,
            ),
            _Detail(
              label: 'Hora (Ecuador)',
              value: TimeFormat.ecuadorTimeWithSeconds(p.recordedAt),
              flex: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value, required this.flex});

  final String label;
  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OneLineText(label, style: AppTextStyles.label),
          OneLineText(
            value,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
