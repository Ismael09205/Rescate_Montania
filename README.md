# Pruebas de la aplicación

No pudimos subir las capturas, así que en la columna **Evidencia** contamos con nuestras palabras lo que vimos en cada prueba.

## HU001: Selección de rol

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Selección de rol | 1. Entrar con un rol | Real. En la pantalla de inicio presionamos "Entrar como andinista" y después repetimos con "Entrar como rescatista". | Cumple | Cada botón nos llevó a la pantalla que le tocaba: el primero a la del andinista y el segundo a la del rescatista. |
| Selección de rol | 2. Salir del rol | Real. Entramos como andinista, presionamos Salir y esperamos más de 15 segundos mirando la tabla de posiciones en Supabase. | Cumple | La app regresó a la pantalla de inicio y en la tabla ya no aparecieron posiciones nuevas, o sea que sí dejó de enviarlas. |

## HU002: Detección de caídas

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Detección de caídas | 1. Lectura del sensor | Real y con simulador. Primero movimos el teléfono y luego activamos el simulador y movimos el control deslizante. | Cumple | Al mover el teléfono, la lectura iba cambiando en la pantalla y decía que era real. Con el simulador pasó a decir que era simulada y seguía lo que marcábamos en el control. |
| Detección de caídas | 2. Posible caída | Con simulador, presionando "Simular caída". Real, dejando caer el teléfono sobre un colchón. | Cumple | En los dos casos salió la cuenta regresiva desde 20 segundos, con el botón "Estoy bien". |
| Detección de caídas | 3. El andinista está bien | Con simulador y dos teléfonos. Simulamos una caída y presionamos "Estoy bien" antes de que terminara la cuenta. | Cumple | La cuenta se detuvo y al rescatista no le salió ningún aviso. En el chat sí apareció el mensaje del sistema diciendo que el andinista está bien. |
| Detección de caídas | 4. Sin respuesta | Con simulador y dos teléfonos. Simulamos una caída y no tocamos nada hasta que la cuenta llegó a cero. | Cumple | Al rescatista le salió el aviso en su pantalla y en el chat apareció el mensaje del sistema con la alerta. También revisamos Supabase y el evento estaba guardado con la posición. |

## HU003: Posición en el mapa

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Posición en el mapa | 1. Seguimiento | Real, con dos teléfonos y el permiso de ubicación concedido. Caminamos al aire libre con el teléfono del andinista. | Cumple | Cada 15 segundos se guardaba una posición y en el mapa del rescatista el marcador se iba moviendo solo, sin tener que recargar la pantalla. |
| Posición en el mapa | 2. Permiso negado | Real. Entramos como andinista y negamos el permiso de ubicación. | Cumple | Salió un mensaje que explica para qué se necesita la ubicación. La app siguió abierta, no se cerró. |

## HU004: Clima en la posición del andinista

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Clima | 1. Consulta del clima | Real. Con una posición ya guardada, entramos como rescatista y luego presionamos Actualizar. | Cumple | Apenas entramos se vieron la temperatura y el viento del lugar donde estaba el andinista. Al presionar Actualizar, la app volvió a consultarlos. |
| Clima | 2. Falla de la API | Real. Pusimos en modo avión el teléfono del rescatista y presionamos Actualizar. | Cumple | En la tarjeta del clima salió "No se pudo obtener el clima" con el botón Reintentar, y la app no se cerró. |

## HU005: Chat

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Chat | 1. Mensajes en tiempo real | Real, con dos teléfonos y el chat abierto en ambos. Enviamos un mensaje desde cada rol. | Cumple | Lo que escribíamos en un teléfono aparecía en el otro sin recargar, y funcionó en los dos sentidos. |
| Chat | 2. Historial y mensajes del sistema | Real. Con mensajes ya guardados, cerramos el chat y lo volvimos a abrir. | Cumple | Los mensajes anteriores seguían ahí y en orden. Los del sistema se distinguen a simple vista de los que escribimos nosotros. |