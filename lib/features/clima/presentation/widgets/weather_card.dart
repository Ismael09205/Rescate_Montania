import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/metric_text.dart';
import '../../../../core/widgets/one_line_text.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../bloc/weather_bloc.dart';

/// Clima en la posición del andinista: temperatura y viento.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.onRefresh});

  /// Pide el clima con la posición actual del andinista.
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ...switch (state) {
              WeatherNoPosition() => [
                const StateMessage(
                  icon: Icons.location_off,
                  title: 'Aún no hay una posición del andinista',
                  message: 'El clima se consulta en su última posición.',
                ),
              ],
              WeatherLoading() => [
                const _Blocks(temperature: null, wind: null),
              ],
              WeatherFailure() => [
                StateMessage(
                  icon: Icons.cloud_off,
                  color: AppColors.danger,
                  title: 'No se pudo obtener el clima',
                  actions: [StateAction('Reintentar', onRefresh)],
                ),
              ],
              WeatherLoaded(:final weather) => [
                _Blocks(
                  temperature: weather.temperatureC
                      .toStringAsFixed(0)
                      .replaceAll('-0', '0'),
                  wind: weather.windSpeedKmh.toStringAsFixed(0),
                ),
                const SizedBox(height: AppSpace.s),
                Text(
                  'Dato de las ${TimeFormat.ecuadorTime(weather.observedAt)} '
                  '(hora de Ecuador), de un modelo meteorológico y no de una '
                  'estación en la montaña.',
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: AppSpace.m),
                PrimaryButton(
                  label: 'Actualizar',
                  icon: Icons.refresh,
                  onPressed: onRefresh,
                ),
              ],
            },
            const SizedBox(height: AppSpace.s),
            const Text(
              'Datos del clima: Open-Meteo.com',
              style: AppTextStyles.label,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dos bloques lado a lado: temperatura y viento. Sin valor, muestran carga.
class _Blocks extends StatelessWidget {
  const _Blocks({required this.temperature, required this.wind});

  final String? temperature;
  final String? wind;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Block(
              icon: Icons.thermostat,
              value: temperature,
              unit: '°C',
              label: 'Temperatura',
            ),
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: _Block(
              icon: Icons.air,
              value: wind,
              unit: 'km/h',
              label: 'Viento',
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
  });

  final IconData icon;
  final String? value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.surfaceHigh,
      padding: const EdgeInsets.all(AppSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: value == null
                    ? const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SizedBox.square(
                          dimension: AppSize.icon,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : MetricText(value: value!, unit: unit),
              ),
              Icon(icon, color: AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          OneLineText(label, style: AppTextStyles.label),
        ],
      ),
    );
  }
}
