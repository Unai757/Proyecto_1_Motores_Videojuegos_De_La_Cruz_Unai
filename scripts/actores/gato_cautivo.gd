class_name GatoCautivo
extends Area2D
## Gato atrapado que el jugador rescata con solo tocarlo.

## Se emite una sola vez, cuando el jugador rescata al gato.
signal rescued(cat: Node2D)

var is_rescued: bool = false


func _on_body_entered(body: Node2D) -> void:
	if body is Jugador:
		rescue()


func rescue() -> void:
	if is_rescued:
		return
	is_rescued = true
	set_deferred("monitoring", false)
	# Salto de alegría: sube y vuelve a caer con rebote (interpolación de la posición)
	var start_y: float = position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", start_y - 60.0, 0.18)
	tween.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", start_y, 0.5)
	rescued.emit(self)
