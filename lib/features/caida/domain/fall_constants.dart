/// Constantes de la detección de caídas, en un solo archivo.
/// Los umbrales son los aprobados en docs/SENSOR.md: no se cambian sin consultar.
library;

/// Por debajo de este valor (m/s²) se considera caída libre.
const freeFallThreshold = 3.0;

/// Duración mínima de la caída libre.
const freeFallMinDuration = Duration(milliseconds: 100);

/// Por encima de este valor (m/s²) se considera golpe.
const impactThreshold = 25.0;

/// Tiempo máximo entre el fin de la caída libre y el golpe.
const impactMaxDelay = Duration(milliseconds: 1000);

/// Duración de la cuenta regresiva antes de avisar al rescatista.
const fallCountdownDuration = Duration(seconds: 20);

/// Período de muestreo del acelerómetro y del simulador.
const sensorSamplingPeriod = Duration(milliseconds: 20);

/// Rango del control deslizante del simulador (m/s²). Abarca ambos umbrales.
const simulatorMinMagnitude = 0.0;
const simulatorMaxMagnitude = 40.0;

/// Valor inicial del simulador: el teléfono quieto (m/s²).
const simulatorRestMagnitude = 9.8;
