import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/time_format.dart';
import '../bloc/weather_bloc.dart';

/// Tarjeta del clima en la posición del andinista.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.onRefresh});

  /// Pide el clima con la posición actual del andinista.
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: BlocBuilder<WeatherBloc, WeatherState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Clima en la posición del andinista',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...switch (state) {
                WeatherNoPosition() => [
                  const Text('Aún no hay una posición del andinista.'),
                ],
                WeatherLoading() => [
                  const Center(child: CircularProgressIndicator()),
                ],
                WeatherFailure() => [
                  Text(
                    'No se pudo obtener el clima',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: onRefresh,
                    child: const Text('Reintentar'),
                  ),
                ],
                WeatherLoaded(:final weather) => [
                  Text(
                    'Temperatura: ${weather.temperatureC.toStringAsFixed(1)} °C',
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    'Viento: ${weather.windSpeedKmh.toStringAsFixed(0)} km/h',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hora del dato: ${TimeFormat.ecuadorTime(weather.observedAt)} '
                    '(hora de Ecuador). Dato de un modelo meteorológico, '
                    'no de una estación en la montaña.',
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: onRefresh,
                    child: const Text('Actualizar'),
                  ),
                ],
              },
              const SizedBox(height: 4),
              Text(
                'Datos del clima: Open-Meteo.com',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
