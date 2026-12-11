# MVP de fútbol 2D en Godot 4 (GDScript, PC + Android)

**Qué incluye**

- 1 vs 1 + arquero por lado, vista cenital.
- Movimiento, regate (la pelota queda pegada al cuerpo), pique y disparo.
- IA rival simple (se ubica detrás de la pelota y patea al arco).
- Arqueros que siguen la pelota y despejan.
- Marcador, reloj de 2 minutos, saque inicial, gol, final y reinicio.
- Controles de teclado y **táctiles** (joystick + botón TIRO) al mismo tiempo.
- Tests headless (`tests/`) y un script para sacar capturas (`tools/`).

---

## Estructura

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

## Dónde tocar para cambiar el juego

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
