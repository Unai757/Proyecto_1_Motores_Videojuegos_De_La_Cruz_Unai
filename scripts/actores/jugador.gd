class_name Jugador
extends CharacterBody2D
## Samurái controlable de la versión 0.2 (nivel de plataformas).
## Se mueve, salta, ataca con la espada y puede pisar enemigos.

## Se emite cuando un enemigo golpea al jugador (no durante la invulnerabilidad).
signal damaged

@export_group("Movimiento")
@export var speed: float = 260.0
@export var acceleration: float = 1800.0
@export var friction: float = 2400.0

@export_group("Salto")
@export var jump_velocity: float = -640.0
@export var gravity: float = 1800.0
@export var max_fall_speed: float = 900.0
## Al soltar el salto con el personaje subiendo, la velocidad vertical se multiplica por esto.
@export var jump_cut: float = 0.5
## Tiempo extra para saltar justo después de abandonar el suelo.
@export var coyote_time: float = 0.1
## Tiempo durante el que se recuerda un salto pulsado un poco antes de tocar el suelo.
@export var jump_buffer_time: float = 0.12
## Velocidad vertical del rebote al pisar a un enemigo.
@export var stomp_bounce_velocity: float = -420.0

@export_group("Dash")
@export var dash_speed: float = 650.0
## Duración del impulso en segundos.
@export var dash_time: float = 0.15
## Tiempo de espera hasta poder volver a hacer dash.
@export var dash_cooldown: float = 0.6

@export_group("Combate")
@export var attack_reach: float = 46.0
@export var attack_cooldown: float = 0.35
## Velocidad con la que sale despedido al ser golpeado.
@export var knockback: Vector2 = Vector2(260.0, -300.0)
## Tiempo durante el que no se pueden usar los controles tras un golpe.
@export var stun_time: float = 0.25

## Hacia dónde mira: 1 derecha, -1 izquierda.
var facing: int = 1
## El nivel lo desactiva al terminar la partida.
var controls_enabled: bool = true

var _coyote_left: float = 0.0
var _jump_buffer_left: float = 0.0
var _stun_left: float = 0.0
var _attack_cooldown_left: float = 0.0
var _attacking: bool = false
var _dash_left: float = 0.0
var _dash_cooldown_left: float = 0.0
var _dash_dir: int = 1

@onready var sprite := $Sprite2D as Sprite2D
@onready var attack_area := $AttackArea as Area2D
@onready var slash := $Tajo as Polygon2D
@onready var attack_timer := $AttackTimer as Timer
@onready var hit_timer := $HitTimer as Timer


func _physics_process(delta: float) -> void:
	var direction: float = 0.0
	if controls_enabled and _stun_left <= 0.0:
		direction = Input.get_axis("move_left", "move_right")
	_stun_left = maxf(0.0, _stun_left - delta)

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
		sprite.flip_h = facing < 0

	_dash_cooldown_left -= delta
	if _can_dash():
		_start_dash()
	if _dash_left > 0.0:
		_process_dash(delta)
		return

	# Movimiento horizontal con aceleración y rozamiento
	var rate: float = acceleration if direction != 0.0 else friction
	velocity.x = move_toward(velocity.x, direction * speed, rate * delta)
	# Gravedad con velocidad máxima de caída
	velocity.y = minf(max_fall_speed, velocity.y + gravity * delta)

	_handle_jump(delta)
	move_and_slide()
	_handle_attack(delta)


func _can_dash() -> bool:
	return controls_enabled and _stun_left <= 0.0 and _dash_cooldown_left <= 0.0 \
			and Input.is_action_just_pressed("dash")


func _start_dash() -> void:
	_dash_left = dash_time
	_dash_cooldown_left = dash_cooldown
	_dash_dir = facing
	sprite.self_modulate = Color(0.6, 0.9, 1.0)


## Durante el dash no hay gravedad: el samurái se lanza en horizontal a velocidad constante.
func _process_dash(delta: float) -> void:
	_dash_left -= delta
	velocity = Vector2(_dash_dir * dash_speed, 0.0)
	move_and_slide()
	_handle_attack(delta)
	if _dash_left <= 0.0:
		_end_dash()
		# Al terminar conserva la velocidad normal de carrera
		velocity.x = _dash_dir * speed


func _end_dash() -> void:
	_dash_left = 0.0
	sprite.self_modulate = Color.WHITE


func _handle_jump(delta: float) -> void:
	# Coyote time: se puede saltar un instante después de salir de una plataforma
	if is_on_floor():
		_coyote_left = coyote_time
	else:
		_coyote_left -= delta
	# Buffer: si se pulsa salto un poco antes de aterrizar, se ejecuta al tocar suelo
	if controls_enabled and Input.is_action_just_pressed("jump"):
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left -= delta

	if _jump_buffer_left > 0.0 and _coyote_left > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_left = 0.0
		_coyote_left = 0.0
	elif controls_enabled and Input.is_action_just_released("jump") and velocity.y < 0.0:
		# Soltar pronto el botón recorta el salto
		velocity.y *= jump_cut


func _handle_attack(delta: float) -> void:
	_attack_cooldown_left -= delta
	if controls_enabled and Input.is_action_just_pressed("attack") and _attack_cooldown_left <= 0.0:
		_start_attack()
	if _attacking:
		for body in attack_area.get_overlapping_bodies():
			var enemy := body as Enemigo
			if enemy != null:
				enemy.defeat()


func _start_attack() -> void:
	_attacking = true
	_attack_cooldown_left = attack_cooldown
	attack_area.position.x = attack_reach * facing
	slash.scale.x = facing
	slash.show()
	attack_timer.start()
	# Pequeño giro del sprite que se interpola de vuelta a la posición normal
	sprite.rotation = 0.35 * facing
	var tween := create_tween()
	tween.tween_property(sprite, "rotation", 0.0, attack_timer.wait_time)


func _on_attack_timer_timeout() -> void:
	_attacking = false
	slash.hide()


## Lo llaman los enemigos al tocar al jugador por un lateral o por debajo.
func take_hit(from_position: Vector2) -> void:
	if not controls_enabled or not hit_timer.is_stopped():
		return
	hit_timer.start()
	_stun_left = stun_time
	_end_dash()
	var away: float = signf(global_position.x - from_position.x)
	if away == 0.0:
		away = -float(facing)
	velocity = Vector2(away * knockback.x, knockback.y)
	_blink()
	damaged.emit()


## Rebote al pisar a un enemigo. Si se mantiene el salto, rebota más alto.
func bounce() -> void:
	if Input.is_action_pressed("jump"):
		velocity.y = jump_velocity
	else:
		velocity.y = stomp_bounce_velocity
	_coyote_left = 0.0


## Coloca al jugador en un punto y lo hace invulnerable un momento.
func respawn(point: Vector2) -> void:
	global_position = point
	velocity = Vector2.ZERO
	hit_timer.start()
	_blink()


## Parpadeo mientras dura la invulnerabilidad.
func _blink() -> void:
	var blink := create_tween().set_loops(int(hit_timer.wait_time / 0.2))
	blink.tween_property(sprite, "modulate:a", 0.3, 0.1)
	blink.tween_property(sprite, "modulate:a", 1.0, 0.1)
