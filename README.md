# MVP de fútbol 2D en Godot 4 (GDScript, PC + Android)

Base jugable, sin arte externo (todo se dibuja con `_draw()`), pensada para que la
entiendas, la toques y la exportes a Windows y Android el mismo día.

![Captura del juego](screenshots/game.png)

**Qué incluye**

- 1 vs 1 + arquero por lado, vista cenital.
- Movimiento, regate (la pelota queda pegada al cuerpo), pique y disparo.
- IA rival simple (se ubica detrás de la pelota y patea al arco).
- Arqueros que siguen la pelota y despejan.
- Marcador, reloj de 2 minutos, saque inicial, gol, final y reinicio.
- Controles de teclado y **táctiles** (joystick + botón TIRO) al mismo tiempo.
- Tests headless (`tests/`) y un script para sacar capturas (`tools/`).

---

## 1. Abrirlo y jugarlo

En la terminal, desde esta carpeta:

```powershell
& "C:\Users\Asc\Downloads\workspace\godot\Godot_v4.7.2-stable_win64.exe" --path .
```

O abrí el Gestor de Proyectos → Importar → elegí `project.godot` → F5.

**Controles**

| Acción | Teclado | Táctil |
| --- | --- | --- |
| Mover | WASD o flechas | Joystick abajo a la izquierda |
| Patear | Espacio | Botón TIRO abajo a la derecha |
| Reiniciar (al terminar) | R o Enter | Botón REINICIAR |

---

## 2. Estructura

```
project.godot          Config del proyecto (input, ventana, renderer, orientación)
scenes/
  main.tscn            Escena principal: cancha, pelota, 2 jugadores, 2 arqueros, HUD
  ball.tscn            Pelota
  player.tscn          Jugador (sirve para humano e IA)
  keeper.tscn          Arquero
  hud.tscn             Capa de UI (solo CanvasLayer + script)
scripts/
  constants.gd         TODAS las medidas y colores en un solo lugar
  main.gd              Director del partido: estados, marcador, choques
  field.gd             Dibuja la cancha
  ball.gd              Física de la pelota
  player.gd            Movimiento, pique y lógica de la IA
  keeper.gd            Arquero
  hud.gd               Marcador, reloj, mensajes, joystick y botón
  joystick.gd          Control táctil reutilizable
tests/
  smoke_test.gd        Carga la escena, patea, verifica que se detecte un gol
  soak_test.gd         Simula 60 s de partido y controla que nada se rompa
tools/
  capture.gd           Guarda screenshots/game.png sin depender de la ventana
```

## 3. Las decisiones importantes (y por qué)

1. **Un solo "mundo" de 1280×720.** Todo (cancha, jugadores, HUD) se ubica en esas
   coordenadas. El `stretch` del proyecto escala el conjunto a cualquier pantalla,
   así no hay que pelear con DPI ni resoluciones. La `Camera2D` centra la cancha
   cuando la pantalla es más ancha que 16:9 (celulares), y el HUD se recalcula
   aparte para quedar pegado a los bordes reales.
2. **Física propia, sin `RigidBody2D`.** La pelota es un `Node2D` con `velocity` y
   un rozamiento exponencial (`velocity *= exp(-k * delta)`). Es más predecible,
   más fácil de tunear y no depende de configurar colisiones en el editor. Los
   choques son círculo-círculo, resueltos en `main.gd` (empuje tipo regate para
   jugadores, rebote para arqueros).
3. **Sin assets.** Cancha, jugadores y pelota se dibujan con `_draw()`. Cero
   imports, cero pesos muertos, y podés reemplazar el dibujo por sprites cuando
   tengas arte.
4. **`main.gd` es el director.** Los nodos no tienen `_physics_process` propio: el
   orden de actualización (input → jugadores → arqueros → pelota → choques → gol)
   se lee de arriba a abajo en un solo lugar.
5. **Estados explícitos** (`KICKOFF`, `PLAY`, `GOAL`, `OVER`) con una pausa corta:
   evita el clásico bug de "el gol se cuenta 40 veces".
6. **Renderer `gl_compatibility`** y `ETC2/ASTC` activado: es lo que mejor corre en
   Android, y no necesitás Vulkan para un 2D así.

## 4. Dónde tocar para cambiar el juego

Casi todo está en `scripts/constants.gd`:

| Constante | Efecto |
| --- | --- |
| `MATCH_TIME` | Duración del partido (120 s) |
| `PLAYER_SPEED`, `PLAYER_ACCEL` | Velocidad y "respuesta" del jugador |
| `KICK_POWER`, `KICK_COOLDOWN` | Fuerza y cadencia del disparo |
| `BALL_DAMPING` | Cuánto rueda la pelota (más alto = frena antes) |
| `GOAL_MOUTH` | Ancho del arco (más chico = más difícil) |

Dificultad de la IA: `speed_multiplier` en `player.gd` (0.88) y el error de puntería
`randf_range(-0.30, 0.30)`. Arquero: `line_speed` en `keeper.gd`.

## 5. Tests rápidos

```powershell
$g = "C:\Users\Asc\Downloads\workspace\godot\Godot_v4.7.2-stable_win64_console.exe"
& $g --headless --path . --script res://tests/smoke_test.gd
& $g --headless --path . --script res://tests/soak_test.gd
```

El soak test corre 60 s de simulación sin ventana: si la pelota se escapa de la
cancha o la IA deja de hacer goles, falla. Es la forma más barata de detectar
regresiones mientras tocás números.

Captura del juego a PNG (útil para el README):

```powershell
& $g --path . --script res://tools/capture.gd
```

---

## 6. Exportar

### 6.1 Windows (5 minutos)

1. Editor → **Gestionar plantillas de exportación** → descargá las de **4.7.2**
   (si no, "Exportar" falla con "No export template found").
2. **Proyecto → Exportar → Añadir… → Windows Desktop**.
3. Arquitectura `x86_64`, formato `.exe`. Si querés un único archivo, dejá
   activado *Embed PCK*.
4. **Exportar proyecto** → `build/futbol.exe`.

Desde la terminal (sirve para CI):

```powershell
& $g --headless --export-release "Windows Desktop" build/futbol.exe
```

### 6.2 Android

Requisitos en tu máquina (ya los tenés): JDK 21 en
`C:\Program Files\Eclipse Adoptium\jdk-21.0.10.7-hotspot` y el SDK en
`C:\Users\Asc\AppData\Local\Android\Sdk` con `build-tools;35.0.0` y
`platform-tools`.

1. **Plantillas 4.7.2** (mismas que Windows): Editor → Gestionar plantillas de
   exportación → Descargar.
2. **Editor → Configuración del editor → Exportar → Android**:
   - *Android SDK Path*: `C:\Users\Asc\AppData\Local\Android\Sdk`
   - *Java SDK Path*: la carpeta del JDK 21
   - El *debug keystore* se genera solo la primera vez. Si el editor se queja de
     `adb`, agregá `...\Android\Sdk\platform-tools` al PATH.
3. **Proyecto → Exportar → Añadir… → Android**:
   - *Package / Unique Name*: `com.tuNombre.futbolmvp` (tiene que ser único).
   - *Export Format*: `APK` (para probar) o `AAB` (para Play Store).
   - *Architectures*: `arm64-v8a` (casi todos los celulares); agregá
     `armeabi-v7a` solo si apuntás a equipos viejos.
   - *Screen*: `Landscape` (ya está forzado por `handheld/orientation`).
4. **Exportar proyecto** → `build/futbol.apk`, y a probar:

```powershell
adb install -r build\futbol.apk
```

Notas que te van a ahorrar dolores:

- El primer export tarda: Godot compila la plantilla con Gradle.
- Para publicar necesitás una keystore propia:
  `keytool -genkeypair -v -keystore futbol.keystore -alias futbol -keyalg RSA -keysize 2048 -validity 10000`
  y cargarla en el preset (Release). **No la subas al repo.**
- En Android, el botón "atrás" cierra la app por defecto. Si querés pausa, manejá
  `NOTIFICATION_WM_GO_BACK_REQUEST` en `main.gd`.
- Probá en un celular real desde el día 1: los joysticks que se sienten bien con
  mouse suelen quedar chicos con el pulgar.

---

## 7. De este MVP a un juego (en este orden)

1. **Pases y cambio de jugador** (2 vs 2): botón PASS, y que el control salte al
   jugador más cercano a la pelota. Es lo que más cambia la sensación de juego.
2. **Menú + pausa + ajustes**: escena `menu.tscn`, dificultad, volumen.
3. **Audio**: silbato, gol, patada. `AudioStreamPlayer` y samples libres (Kenney,
   Freesound). En Android, cuidado con el formato (OGG).
4. **Arte**: reemplazar `_draw()` por `Sprite2D` con una hoja de sprites. La lógica
   no cambia.
5. **Animaciones**: correr, patear, festejo. `AnimationPlayer` + `AnimationTree`.
6. **Cámara**: pasar de "toda la cancha" a cámara que sigue la pelota, con límites
   (esto es lo que hace que se vea profesional).
7. **Guardado**: `user://config.cfg` con `ConfigFile` (récords, ajustes).
8. **Optimización móvil**: `Engine.max_fps = 60`, evitar `_process` por nodo,
   precargar escenas, y medir con el monitor de FPS en el celular.

## 8. Problemas típicos

| Síntoma | Causa / solución |
| --- | --- |
| "No export template found" | Faltan las plantillas 4.7.2 (Gestionar plantillas). |
| El HUD queda chico o descolocado en el celular | Revisá `hud.gd::_layout()`: se recalcula con `size_changed`. |
| No responde el joystick con mouse | Tiene que estar activo `input_devices/pointing/emulate_touch_from_mouse` (ya está). |
| La pelota atraviesa el arco | Subí `GOAL_DEPTH` o revisá `ball.gd::_bounce_walls()`. |
| La IA es imbatible / muy tonta | `speed_multiplier` en `player.gd` + `line_speed` del arquero. |

---

Hecho y verificado con **Godot 4.7.2 stable** en Windows. Si abrís el proyecto en
Android Studio no hace falta: el export de Godot genera el APK solo.
