extends Node2D
## Nivel 1 (versión 0.2): el samurái debe rescatar a todos los gatos.
## Este script solo coordina la partida: cada actor controla su propio comportamiento
## y avisa al nivel mediante señales.

@export var max_lives: int = 3
## Rapidez con la que la cámara alcanza al jugador (mayor = más pegada).
@export var camera_follow_speed: float = 5.0
## Cuánto se adelanta la cámara en la dirección en la que mira el jugador.
@export var look_ahead: float = 80.0

var lives: int = 0
var rescued_count: int = 0
var total_cats: int = 0
var playing: bool = true
## Punto donde reaparece el jugador al caer. Se actualiza al rescatar a cada gato.
var spawn_point: Vector2 = Vector2.ZERO

@onready var player := $Jugador as Jugador
@onready var camera := $Camera2D as Camera2D
@onready var status_label := $HUD/StatusLabel as Label
@onready var message_label := $HUD/MessageLabel as Label
@onready var notice_label := $HUD/AvisoLabel as Label


func _ready() -> void:
	lives = max_lives
	spawn_point = player.global_position
	camera.global_position = _camera_target()
	player.damaged.connect(_on_player_damaged)
	for node in get_tree().get_nodes_in_group(&"gatos"):
		var cat := node as GatoCautivo
		cat.rescued.connect(_on_cat_rescued)
		total_cats += 1
	_update_hud()


func _process(delta: float) -> void:
	# Interpolación exponencial: la cámara se acerca al objetivo igual de rápido
	# sea cual sea la tasa de fotogramas, porque depende de delta.
	var weight: float = 1.0 - exp(-camera_follow_speed * delta)
	camera.global_position = camera.global_position.lerp(_camera_target(), weight)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


## Punto al que apunta la cámara: sobre el jugador y algo adelantado hacia donde mira.
func _camera_target() -> Vector2:
	return player.global_position + Vector2(player.facing * look_ahead, -70.0)


func _update_hud() -> void:
	status_label.text = "Gatos: %d/%d   Vidas: %d" % [rescued_count, total_cats, lives]


func _lose_life() -> void:
	lives -= 1
	_update_hud()
	if lives <= 0:
		_finish("Has perdido")


func _on_player_damaged() -> void:
	if playing:
		_lose_life()


# Señal body_entered de la zona de vacío situada bajo el nivel
func _on_zona_caida_body_entered(body: Node2D) -> void:
	if not playing or body != player:
		return
	_lose_life()
	if playing:
		player.respawn(spawn_point)


func _on_cat_rescued(cat: Node2D) -> void:
	rescued_count += 1
	# Al rescatar a un gato, ese punto pasa a ser el nuevo punto de reaparición
	spawn_point = cat.global_position + Vector2(0.0, -4.0)
	_update_hud()
	if rescued_count >= total_cats:
		_finish("¡Nivel completado!")


# Señal activated del punto de control: ahora el jugador reaparecerá allí
func _on_punto_control_activated(point: Vector2) -> void:
	spawn_point = point
	notice_label.text = "Punto de control guardado"
	notice_label.show()
	# El aviso se oculta solo a los 2 segundos
	get_tree().create_timer(2.0).timeout.connect(notice_label.hide)


func _finish(title: String) -> void:
	playing = false
	player.controls_enabled = false
	for node in get_tree().get_nodes_in_group(&"enemigos"):
		node.set_physics_process(false)
	message_label.text = title + "\nPulsa R para volver a jugar"
	message_label.show()
