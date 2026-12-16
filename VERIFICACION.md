# Pruebas de la aplicación

- **Resultado:** Pendiente, Cumple o No cumple.
- **Evidencia:** las capturas se guardan en la carpeta `Evidencias/`, junto a este archivo.

## HU001: Selección de rol

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Selección de rol | 1. Entrar con un rol | Real. En la pantalla de inicio, presionar "Entrar como andinista" y comprobar que abre su pantalla. Repetir con "Entrar como rescatista". | Pendiente | Evidencias/hu001-entrar.png |
| Selección de rol | 2. Salir del rol | Real. Como andinista, presionar Salir, comprobar que vuelve al inicio y esperar más de 15 segundos para ver en Supabase que no se guardan posiciones nuevas. | Pendiente | Evidencias/hu001-salir.png |

## HU002: Detección de caídas

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Detección de caídas | 1. Lectura del sensor | Real y con simulador. Mover el teléfono y ver que la lectura cambia e indica que es real. Activar el simulador, mover el control deslizante y ver que indica que es simulada. | Pendiente | Evidencias/hu002-lectura-real.png, Evidencias/hu002-lectura-simulada.png |
| Detección de caídas | 2. Posible caída | Con simulador: presionar "Simular caída". Real: dejar caer el teléfono sobre un colchón. En ambos casos, ver la cuenta regresiva de 20 segundos y el botón "Estoy bien". | Pendiente | Evidencias/hu002-caida-simulada.png, Evidencias/hu002-caida-real.png |
| Detección de caídas | 3. El andinista está bien | Con simulador y dos teléfonos. Simular una caída y presionar "Estoy bien" antes de que termine la cuenta. Comprobar que el rescatista no recibe el aviso y que el mensaje del sistema aparece en el chat. | Pendiente | Evidencias/hu002-estoy-bien.png |
| Detección de caídas | 4. Sin respuesta | Con simulador y dos teléfonos. Simular una caída y dejar que la cuenta llegue a cero. Comprobar el aviso en la pantalla del rescatista, el mensaje de alerta en el chat y el evento con la posición en Supabase. | Pendiente | Evidencias/hu002-aviso.png, Evidencias/hu002-evento-supabase.png |

## HU003: Posición en el mapa

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Posición en el mapa | 1. Seguimiento | Real, con dos teléfonos y el permiso de ubicación concedido. Caminar al aire libre con el teléfono del andinista y ver que cada 15 segundos se guarda la posición y el marcador se mueve sin recargar. | Pendiente | Evidencias/hu003-seguimiento.png |
| Posición en el mapa | 2. Permiso negado | Real. Entrar como andinista y negar el permiso de ubicación. Comprobar que aparece el mensaje que explica para qué se necesita y que la aplicación no se cierra. | Pendiente | Evidencias/hu003-permiso-negado.png |

## HU004: Clima en la posición del andinista

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Clima | 1. Consulta del clima | Real. Con una posición ya guardada, entrar como rescatista y ver la temperatura y el viento. Presionar Actualizar y comprobar que se consulta de nuevo. | Pendiente | Evidencias/hu004-clima.png |
| Clima | 2. Falla de la API | Real. Activar el modo avión en el teléfono del rescatista y presionar Actualizar. Comprobar el texto "No se pudo obtener el clima", el botón Reintentar y que la aplicación no se cierra. | Pendiente | Evidencias/hu004-falla-api.png |

## HU005: Chat

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Chat | 1. Mensajes en tiempo real | Real, con dos teléfonos y el chat abierto en ambos. Enviar un mensaje desde cada rol y ver que aparece en el otro sin recargar. | Pendiente | Evidencias/hu005-tiempo-real.png |
| Chat | 2. Historial y mensajes del sistema | Real. Con mensajes guardados, cerrar y volver a abrir el chat. Comprobar que los anteriores salen en orden y que los del sistema se distinguen de los escritos por las personas. | Pendiente | Evidencias/hu005-historial.png |
