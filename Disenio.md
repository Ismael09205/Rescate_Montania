# Guía de diseño

Define solo **cómo se ve** la app. Lo que hace lo definen las HU.

## 1. Prioridades

1. **Las HU mandan.** Si el diseño contradice una HU, `STACK.md` o `SENSOR.md`, PARA y consulta.
2. **Este archivo manda sobre la imagen** en colores, medidas y textos.
3. **La imagen es guía de estilo**, no de contenido. Si muestra algo que ninguna HU pide, no lo implementes. Sus textos pueden tener errores: no los copies.
4. El diseño no cambia la lógica, los BLoC, los repositorios ni la base de datos.
5. No agregues paquetes para el diseño. Usa widgets de Flutter, `CustomPainter` y los íconos de Material incluidos.

## 2. Carácter visual

Instrumento de montaña: oscuro, preciso y de alto contraste. Números enormes junto a etiquetas pequeñas, curvas de nivel como motivo y verde neón como única luz en condiciones normales.

**Evita:** tarjetas todas iguales, componentes de Material sin personalizar, degradados morados, emojis como íconos, modo claro y áreas vacías sin intención.

## 3. Tema

Todo va en `lib/core/theme/`. Ninguna pantalla escribe colores, tamaños ni radios directamente.

### Colores

| Nombre | Valor | Uso |
|---|---|---|
| `background` | `#1C1C1C` | Fondo de pantalla |
| `surface` | `#2A2A2A` | Tarjetas |
| `surfaceHigh` | `#363636` | Campos, burbujas recibidas, controles |
| `forest` | `#17301F` | Burbujas propias y fondos verdes sutiles |
| `accent` | `#3DFF6E` | Acción principal, marcador, sensor real |
| `onAccent` | `#101410` | Texto sobre verde, ámbar o rojo |
| `textPrimary` | `#FFFFFF` | Números y texto principal |
| `textSecondary` | `#B3B8B3` | Etiquetas |
| `contour` | `#FFFFFF` al 8 % | Curvas de nivel decorativas |
| `warning` | `#FFB020` | Solo cuenta regresiva y modo simulado |
| `warningSurface` | `#33240A` | Fondo de la cuenta regresiva |
| `danger` | `#FF5A52` | Solo alerta de caída y errores |
| `dangerSurface` | `#3A1715` | Fondo de la tarjeta de alerta |

- El verde, el ámbar y el rojo tienen significado. No los uses como decoración de otra cosa.
- Nunca comuniques un estado solo con color: acompáñalo de texto o ícono.

### Tipografía

Fuente por defecto de Flutter en Android (Roboto).

| Estilo | Tamaño | Peso | Uso |
|---|---|---|---|
| `countdown` | 120 | 800 | Número de la cuenta regresiva |
| `metric` | 56 | 700 | Lectura del sensor, temperatura, viento |
| `title` | 28 | 700 | Títulos |
| `button` | 18 | 700 | Botones |
| `body` | 16 | 400 | Mensajes y texto |
| `label` | 13 | 500 | Etiquetas y horas |

- Los números que cambian usan `FontFeature.tabularFigures()`, para que no salten.
- La unidad ("m/s²", "km/h") va junto al número, más pequeña y en `textSecondary`.

### Medidas

- Espaciado: 4, 8, 16, 24 y 32. Margen de pantalla: 16. Separación entre tarjetas: 8.
- Radio: 24 en tarjetas, 16 en botones y campos.
- Alto de botones: 56. "Estoy bien": 96 y todo el ancho.
- Área táctil mínima: 48 × 48.

## 4. Componentes compartidos

En `lib/core/widgets/`:

| Componente | Descripción |
|---|---|
| `AppCard` | Tarjeta `surface`, radio 24, sin sombra |
| `PrimaryButton` | Fondo `accent`, texto `onAccent` |
| `MetricText` | Número grande con su unidad pequeña |
| `ContourBackground` | Curvas de nivel con `CustomPainter`, estáticas |
| `StatusBadge` | Ícono y texto de estado: Real, Simulada |
| `StateMessage` | Estados vacío y error, con botón opcional |

## 5. Pantallas

### Selección de rol (HU001)

- Mitad superior: silueta de volcán nevado en capas, hecha con `CustomPainter`, cruzada por curvas de nivel verdes.
- Mitad inferior: dos tarjetas grandes que funcionan como botones, con los textos "Entrar como andinista" y "Entrar como rescatista", cada una con su ícono.

### Andinista (HU002 y HU003)

- Arriba: botón "Salir" y acceso al chat.
- Protagonista: la lectura del acelerómetro en `metric` sobre una **onda en vivo**, tipo sismógrafo, que ocupa todo el ancho y muestra los últimos segundos.
- `StatusBadge` siempre visible: verde "Real" o ámbar "Simulada: no se detectan caídas reales". La onda toma el mismo color.
- Debajo, una sola tarjeta compacta con los controles del simulador: interruptor, control deslizante y botón "Simular caída". En modo real, el control y el botón se ven deshabilitados.
- La onda solo dibuja las lecturas que ya llegan al BLoC. No lee el sensor por su cuenta.

### Cuenta regresiva (HU002)

- Ocupa toda la pantalla, sobre `warningSurface` con un brillo ámbar suave.
- Título "Posible caída".
- Anillo de **20 segmentos** en `warning`; se apaga uno por segundo. En el centro, los segundos restantes en `countdown`.
- El número y los segmentos salen del tiempo restante que da el BLoC, no de una animación propia.
- Abajo, "Estoy bien" en verde, muy grande. Es el único botón de la pantalla.

### Rescatista (HU003 y HU004)

- Arriba: botón "Salir" y acceso al chat.
- El mapa ocupa cerca del 60 % de la pantalla, de borde a borde. Usa OpenStreetMap con el filtro oscuro de `flutter_map`.
- Marcador verde con un pulso de radar lento. Junto a él, la antigüedad de la posición: "hace 8 s".
- "© OpenStreetMap contributors" siempre visible sobre el mapa.
- Tarjeta del clima: dos bloques, temperatura y viento, con números en `metric` e ícono. Botón "Actualizar", hora del dato y crédito "Datos del clima: Open-Meteo.com".
- Falla del clima: en la misma tarjeta, "No se pudo obtener el clima" y el botón "Reintentar".

### Aviso de caída al rescatista (HU002)

- Sobre la pantalla del rescatista: el mapa se oscurece, el marcador pasa a rojo con ondas que se expanden y el borde de la pantalla brilla en rojo.
- Tarjeta `dangerSurface` con borde `danger`, ícono de alerta y el texto del aviso.
- No agregues botones al aviso que ninguna HU pida. Si hace falta decidir cómo se cierra, PARA y consulta.

### Chat (HU005)

- Fondo con `ContourBackground` muy tenue.
- Mensajes propios a la derecha en `forest`; recibidos a la izquierda en `surfaceHigh`. Un ícono pequeño indica el rol.
- **Los mensajes del sistema no son burbujas:** van centrados, en una tarjeta ancha con ícono y franja lateral. Franja `danger` para la alerta y `accent` para "está bien".
- Cada mensaje propio muestra si está pendiente, enviado o fallido.
- Abajo: campo "Escribe un mensaje" y botón de enviar.

## 6. Movimiento y rendimiento

- Transiciones de 200 a 300 ms. Solo se repiten la onda del sensor, el pulso del marcador y las ondas de la alerta.
- Envuelve la onda y las animaciones en `RepaintBoundary`. No reconstruyas la pantalla completa con cada lectura.
- Detén las animaciones al salir de la pantalla.
- Si el teléfono tiene las animaciones desactivadas (`MediaQuery.disableAnimationsOf`), muestra la versión fija.

## 7. Plugins
Usa el plugin oficial de claude de forntend-design para poder implementar el disenio propuesto aqui

## 8. Fuente de inspiracion 
Puedes usar Disenio_guia como gia visual de como implementar el disenio