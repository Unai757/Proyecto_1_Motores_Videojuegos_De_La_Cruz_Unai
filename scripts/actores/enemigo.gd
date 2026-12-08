class_name Enemigo
extends CharacterBody2D
## Enemigo que patrulla por una plataforma sin caerse y da la vuelta ante paredes y bordes.
## Si el jugador cae sobre él, muere y el jugador rebota; si lo toca por un lateral, lo golpea.

@export var speed: float = 70.0
@export var gravity: float = 1800.0
## Altura del enemigo en píxeles; sirve para decidir si el jugador lo está pisando.
@export var body_height: float = 66.0
## Distancia por delante del enemigo a la que busca suelo para no caerse.
@export var ledge_offset: float = 22.0
## Si el dibujo original mira a la derecha.
@export var sprite_faces_right: bool = true

var direction: int = 1
var defeated: bool = false

@onready var visual := $Visual as Node2D
@onready var ledge_detector := $LedgeDetector as RayCast2D
@onready var contact_area := $ContactArea as Area2D


func _ready() -> void:
	_update_facing()


func _physics_process(delta: float) -> void:
	if defeated:
		return
	velocity.y = minf(900.0, velocity.y + gravity * delta)
	velocity.x = direction * speed
	move_and_slide()
	# Dar la vuelta ante una pared o al llegar al borde de la plataforma
	if is_on_wall() or (is_on_floor() and not ledge_detector.is_colliding()):
		_turn_around()
	_check_player_contact()


func _turn_around() -> void:
	direction *= -1
	_update_facing()
	# Actualizar el rayo ya, para no volver a girar en el fotograma siguiente
	ledge_detector.force_raycast_update()


func _update_facing() -> void:
	ledge_detector.position.x = direction * ledge_offset
	var looks_right: bool = direction > 0
	visual.scale.x = 1.0 if looks_right == sprite_faces_right else -1.0


## Se consulta en cada paso de física (y no solo con body_entered) para no perder un
## pisotón si el jugador entró en la zona subiendo y luego cae encima.
func _check_player_contact() -> void:
	for body in contact_area.get_overlapping_bodies():
		var player := body as Jugador
		if player == null:
			continue
		var feet_above: bool = player.global_position.y <= global_position.y - body_height * 0.5
		if feet_above:
			# Solo cuenta como pisotón si el jugador está cayendo
			if player.velocity.y >= 0.0:
				defeat()
				player.bounce()
		else:
			player.take_hit(global_position)
		return


## El jugador (espada o pisotón) llama a esto para derrotar al enemigo.
func defeat() -> void:
	if defeated:
		return
	defeated = true
	velocity = Vector2.ZERO
	contact_area.set_deferred("monitoring", false)
	# Se aplasta contra el suelo y se desvanece (interpolación) antes de desaparecer
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.3, 0.0), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)
