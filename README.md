# Proyecto 1: Motores de Videojuegos (De La Cruz, Unai)

**Versión actual: 0.2** (hecho con Godot 4.7)

## De qué va el juego

Un samurái tiene que rescatar a 3 gatos que han secuestrado unos encapuchados. Es un juego de plataformas en 2D con un solo nivel. El samurái puede saltar, hacer un dash, atacar con la katana y derrotar a los enemigos saltándoles encima.

Los dibujos del samurái, de los enemigos y de los gatos los he hecho yo. El suelo, el fondo y las plataformas son de packs gratuitos (están en `CREDITS.md`).

## Exportación

El juego se ha exportado como ejecutable desde Godot (Proyecto > Exportar).

## Cómo probarlo

1. Abrir la carpeta del proyecto con Godot 4.7.
2. Pulsar F5 (la escena principal es `scenes/levels/Nivel1.tscn`).

## Controles

| Acción | Tecla |
|---|---|
| Moverse | Flechas izquierda y derecha |
| Saltar | Espacio (si se mantiene, salta más alto) |
| Katana | X |
| Dash | Z |
| Reiniciar el nivel | R |

## Cómo se juega

- Hay que tocar a los 3 gatos para rescatarlos. Si los rescatas todos, ganas.
- Tienes 3 vidas. Pierdes una si un enemigo te toca por un lado o si te caes al vacío.
- Los enemigos se derrotan saltándoles encima o con la katana.
- Si pierdes una vida por caerte, reapareces en el último gato que rescataste.

## Qué he añadido en la 0.2

En la 0.1 solo tenía escenas y scripts sueltos de las prácticas. En la 0.2 he hecho un nivel jugable con:

- **Movimiento**: salto, dash y ataque con la katana.
- **Enemigos**: patrullan por el suelo, no se caen por los bordes y se pueden pisar.
- **Gatos**: al tocarlos se rescatan y avisan al nivel con una señal.
- **Vidas y final**: el nivel cuenta las vidas y los gatos y enseña el mensaje de victoria o derrota.
- **Cámara**: sigue al jugador de forma suave usando una interpolación.

Para esto he usado señales (`damaged`, `rescued`, `body_entered`, `timeout`), Timers (ataque e invulnerabilidad) y Tweens (parpadeo y animaciones pequeñas).

## Qué he añadido en el tema 3.1 (físicas)

He puesto un **punto de control** en el nivel. Está en el suelo, entre el primer y el segundo gato, justo por donde patrulla un enemigo. Está en `scenes/actores/punto_control.tscn` y su script es `scripts/actores/punto_control.gd`.

Cómo está hecho:

- Es un `Area2D` con una forma rectangular y una bandera dibujada con `Polygon2D`.
- No tiene capa (`collision_layer = 0`) porque no hay que chocar con él, solo detecta.
- La máscara es solo la capa 1 (`jugador`), así que solo detecta al samurái. Los enemigos están en la capa 2 y lo atraviesan sin activarlo.
- Uso la señal `body_entered` del propio `Area2D`. Cuando salta, el punto de control emite una señal mía, `activated`, y `Nivel1` la recibe para guardar el sitio.
- Al activarse, la bandera se pone verde y sale un aviso en pantalla. Si luego me caigo por un hueco, reaparezco en el punto de control.
- Si vuelvo a pasar por encima no pasa nada, porque ya está activado (`is_active`).

## Carpetas

```
assets/            dibujos y packs de terceros
scenes/actores/    escenas del jugador, el enemigo, el gato y el punto de control
scenes/levels/     Nivel1.tscn y las escenas de las prácticas
scripts/actores/   scripts del jugador, el enemigo y el gato
scripts/nivel/     script del nivel
docs/              controles y pruebas
```

## Cosas que faltan

- Solo hay un nivel y no hay menú ni sonido.
- El suelo está hecho con sprites colocados a mano. En la 0.3 lo cambiaré por un TileMap.
