class_name PuntoControl
extends Area2D
## Punto de control (disparador). Cuando el samurái pasa por él, guarda ahí el punto
## de reaparición. Solo detecta cuerpos de la capa 1 ("jugador"): los enemigos
## (capa 2) pueden pasar por encima y no lo activan, porque su capa no está en la máscara.

## Se emite una sola vez, cuando el jugador activa el punto de control.
signal activated(point: Vector2)

var is_active: bool = false

@onready var flag := $Bandera as Polygon2D


# Señal body_entered de este Area2D (conectada en punto_control.tscn)
func _on_body_entered(_body: Node2D) -> void:
	# Si el jugador vuelve a pasar, no se activa otra vez
	if is_active:
		return
	is_active = true
	# No se puede cambiar monitoring dentro de una señal de física: se hace en diferido
	set_deferred("monitoring", false)
	# La bandera pasa de gris a verde con una interpolación
	var tween := create_tween()
	tween.tween_property(flag, "color", Color(0.3, 0.9, 0.4), 0.3)
	# El jugador reaparecerá justo encima del punto de control
	activated.emit(global_position + Vector2(0.0, -4.0))
