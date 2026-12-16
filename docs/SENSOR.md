# Especificación técnica: sensor de caídas y simulador

Feature: `caida`. Ubicación de este archivo: `docs/SENSOR.md`.

Este archivo no es una HU. Describe cómo construir el sensor y el simulador que necesita `docs/hu/HU002.md`, y complementa a `CLAUDE.md`.

Si algo de aquí contradice a HU002, PARA y consulta al usuario. No elijas por tu cuenta.

**Alcance:** desde leer el acelerómetro hasta emitir el evento "posible caída". Ese evento inicia el estado `cuentaRegresiva` descrito en `CLAUDE.md`. La cuenta regresiva, el botón "Estoy bien" y el aviso al rescatista los define HU002.

## 1. Requisitos del enunciado

No se modifican.

### Sensor

- **R1.** La app usa el acelerómetro del teléfono del andinista para reconocer una caída.
- **R2.** Una caída tiene dos fases seguidas: durante un instante el teléfono casi no registra aceleración, porque va en el aire, y enseguida recibe un golpe fuerte.
- **R3.** Se lee la aceleración que incluye la gravedad. Con el teléfono quieto sobre la mesa, la lectura ronda 9,8 m/s².

### Simulador obligatorio

- **R4.** La app incluye un simulador del sensor para validarla el día de la defensa.
- **R5.** Hay un interruptor visible para pasar del sensor real al modo simulado.
- **R6.** Hay un control deslizante para variar la lectura.
- **R7.** Hay un botón "Simular caída" que produce el evento completo.
- **R8.** En pantalla siempre se ve si la lectura es real o simulada.
- **R9.** La pantalla no cambia según la fuente. El cambio entre sensor real y simulador se hace fuera de ella.

## 2. Diseño técnico

```text
Acelerómetro real ──┐
                    ├──> Selector de fuente ──> Detector de caídas ──> BLoC ──> Pantalla
Simulador ──────────┘
```

### Fuentes

- El sensor real y el simulador implementan el mismo contrato y entregan el mismo tipo de lectura.
- Cada lectura contiene `x`, `y`, `z` en m/s², la hora de la lectura y su origen (`real` o `simulated`).
- El selector decide qué fuente está activa. Vive en `data` y se expone a través de un contrato de `domain`.
- El interruptor solo envía un evento al BLoC. Ni la pantalla ni el BLoC crean fuentes ni conocen sus clases concretas.
- La pantalla es una sola para ambos modos. El texto "Real" o "Simulada" sale del origen de la lectura, no de una variable propia de la pantalla.
- Está prohibido crear dos pantallas o usar `if (simulado)` para construir una interfaz distinta. Los controles del simulador están siempre en el mismo lugar; en modo real se ven deshabilitados.

### Sensor real

- Paquete: `sensors_plus`, aprobado.
- Usa `accelerometerEventStream`, que incluye la gravedad. No uses `userAccelerometerEventStream`, que la descuenta: en reposo daría cerca de 0 y parecería caída libre.
- No uses el período de muestreo por defecto, porque puede perderse el golpe. Propuesta: una lectura cada 20 ms.

### Detector

- Es Dart puro, en `domain`, y es el mismo para ambas fuentes.
- Trabaja con la magnitud `sqrt(x² + y² + z²)`, para que no importe la orientación del teléfono.
- Emite "posible caída" solo si hay caída libre sostenida y luego un golpe dentro del tiempo máximo. Una sola de las fases no basta.
- Mide los tiempos con la hora de las lecturas, no con la hora actual del sistema.
- Una caída emite un solo evento, aunque el teléfono rebote.
- Al cambiar de fuente, el detector se reinicia para no mezclar lecturas reales y simuladas.

### Simulador

- El control deslizante fija la magnitud. El simulador emite lecturas continuas con ese valor en `z`, y `x` e `y` en 0. Su valor inicial es 9,8 m/s².
- "Simular caída" emite una secuencia de lecturas: reposo, caída libre, golpe y reposo. Al terminar, vuelve al valor del control deslizante.
- El botón no emite "posible caída" directamente. Sus lecturas pasan por el detector; si no, la defensa no demostraría que la detección funciona.
- La secuencia se calcula a partir de las constantes del detector, para que siga funcionando si cambian los umbrales.
- El simulador está disponible también en la versión release, porque se usa en la defensa.

### Seguridad

- La app siempre inicia con el sensor real. El modo simulado no se recuerda al cerrarla.
- En modo simulado no se vigilan caídas reales. El indicador debe decirlo con claridad: "Simulada: no se detectan caídas reales".
- Si el teléfono no tiene acelerómetro o el sensor falla, muestra el error. No cambies al simulador automáticamente.

## 3. Constantes del detector

Valores iniciales **aprobados**. Déjalos en un solo archivo. Si las pruebas en un teléfono real muestran que hay que ajustarlos, PARA y consulta.

| Constante | Valor | Significado |
|---|---|---|
| `freeFallThreshold` | 3 m/s² | Por debajo de este valor se considera caída libre |
| `freeFallMinDuration` | 100 ms | Duración mínima de la caída libre |
| `impactThreshold` | 25 m/s² | Por encima de este valor se considera golpe |
| `impactMaxDelay` | 1000 ms | Tiempo máximo entre el fin de la caída libre y el golpe |
| Rango del control deslizante | 0 a 40 m/s² | Debe abarcar ambos umbrales |

## 4. Comprobaciones técnicas

No son criterios de aceptación: esos están solo en las HU.

1. **Reposo.** Dado el sensor real y el teléfono quieto sobre la mesa, la lectura ronda 9,8 m/s² y no se detecta una caída.
2. **Cambio de fuente.** Dado el modo real, al activar el interruptor la misma pantalla muestra lecturas del simulador y el indicador pasa a "Simulada". Al desactivarlo, vuelve a "Real".
3. **Control deslizante.** Dado el modo simulado, al mover el control la lectura en pantalla cambia a ese valor.
4. **Simular caída.** Dado el modo simulado, al pulsar "Simular caída" se ven la caída libre y el golpe en la lectura, y se emite una sola "posible caída".
5. **Solo golpe.** Dado un golpe sin caída libre previa, no se emite "posible caída".
6. **Solo caída libre.** Dada una caída libre sin golpe dentro del tiempo máximo, no se emite "posible caída".
7. **Origen visible.** En todo momento, la pantalla muestra si la lectura es real o simulada.

## 5. Pruebas

El sensor, el detector y el simulador los prueba el usuario a mano en un teléfono real: lectura en reposo, botón "Simular caída" y dejar caer el teléfono sobre una superficie blanda, como un colchón. No escribas pruebas automáticas con datos del sensor.

## 6. Relación con el aviso al rescatista

- La caída simulada sigue el mismo flujo que la real: cuenta regresiva, aviso al rescatista y mensaje del sistema en el chat.
- No agregues la marca "SIMULACIÓN" al aviso ni al mensaje: HU002 no la pide. El origen solo se guarda en `is_simulated`.

## 7. Decisión pendiente

- ¿El andinista puede cambiar de fuente durante la cuenta regresiva? Propuesta: no, porque cambiar de fuente nunca debe cancelar una alerta. Consulta antes de implementarlo.
