extends Node2D

const FIREBASE_URL = "https://flappy-bird-4e4c4-default-rtdb.firebaseio.com/markers.json"
const SCROLL_SPEED = 180.0
const BG_SCROLL_SPEED = 45.0
const BIRD_START_X = 140.0
const PIXELS_PER_METER = 12.0

@export var pipe_scene: PackedScene
@export var marker_scene: PackedScene

@onready var background = $Background
@onready var bird = $Bird
@onready var marker_container = $MarkerContainer
@onready var pipe_timer = $PipeTimer
@onready var save_request = $SaveMarkersRequest
@onready var load_request = $LoadMarkersRequest

@onready var distance_label = $UI/DistanceLabel
@onready var pause_hint_label = $UI/PauseHintLabel

@onready var read_box = $UI/ReadBox
@onready var read_header = $UI/ReadBox/VBoxContainer/ReadHeader
@onready var read_message = $UI/ReadBox/VBoxContainer/ReadMessage
@onready var close_read_button = $UI/ReadBox/VBoxContainer/CloseReadButton

@onready var death_popup = $UI/DeathPopup
@onready var symbol_option = $UI/DeathPopup/VBoxContainer/SymbolOption
@onready var name_input = $UI/DeathPopup/VBoxContainer/NameInput
@onready var message_input = $UI/DeathPopup/VBoxContainer/MessageInput
@onready var submit_button = $UI/DeathPopup/VBoxContainer/SubmitButton
@onready var restart_button = $UI/DeathPopup/VBoxContainer/RestartButton

var distance_pixels = 0.0
var is_playing = true
var crash_distance = 0.0
var crash_y = 0.0


func _ready():
	get_tree().paused = false
	read_box.visible = false
	death_popup.visible = false
	
	bird.died.connect(_on_bird_died)
	pipe_timer.timeout.connect(_spawn_pipe)
	load_request.request_completed.connect(_on_markers_loaded)
	submit_button.pressed.connect(_on_submit_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	close_read_button.pressed.connect(func(): read_box.visible = false)
	
	load_request.request(FIREBASE_URL)


func _process(delta):
	if not is_playing or get_tree().paused:
		return
	
	distance_pixels += SCROLL_SPEED * delta
	marker_container.position.x -= SCROLL_SPEED * delta
	background.scroll_offset.x -= BG_SCROLL_SPEED * delta
	distance_label.text = str( int( distance_pixels / PIXELS_PER_METER ) ) + "m"


func _unhandled_input(event):
	if is_playing and event.is_action_pressed("pause"):
		var now_paused = not get_tree().paused
		get_tree().paused = now_paused
		pause_hint_label.text = "PAUSED - You can click markers or press P again to keep playing!" if now_paused else "Press P to pause!"
		if not now_paused:
			read_box.visible = false


func _spawn_pipe():
	if not is_playing or get_tree().paused:
		return
	
	var pipe = pipe_scene.instantiate()
	pipe.position = Vector2(680, randf_range(80, 250))
	add_child(pipe)


func _on_bird_died():
	is_playing = false
	pipe_timer.stop()
	get_tree().paused = true
	crash_distance = distance_pixels
	crash_y = bird.position.y
	death_popup.visible = true


func _on_submit_button_pressed():
	var pname = name_input.text.strip_edges()
	var message = message_input.text.strip_edges()
	
	if pname.length() < 1 or pname.length() > 10 or message.length() < 1 or message.length() > 100:
		return
	
	submit_button.disabled = true
	
	var chosen_symbol = symbol_option.get_item_text(symbol_option.selected)
	
	var info = {
		"dist": crash_distance,
		"y": crash_y,
		"symbol": chosen_symbol,
		"pname": pname.substr(0, 10),
		"message": message.substr(0, 100)
	}
	
	var headers = ["Content-Type: application/json"]
	save_request.request(FIREBASE_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(info))
	
	await save_request.request_completed
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_markers_loaded(_result, response_code, _headers, body):
	if response_code != 200:
		return
	
	var data = JSON.parse_string(body.get_string_from_utf8())
	
	if data == null:
		return
	
	for key in data.keys():
		var entry = data[key]
		var m = marker_scene.instantiate()
		m.position = Vector2(BIRD_START_X + entry["dist"], entry["y"])
		marker_container.add_child(m)
		m.setup(
			entry.get("symbol", "Tree"),
			entry.get("pname", "Anonymous"),
			entry.get("message", "")
		)
		m.clicked.connect(_on_marker_clicked)


func _on_marker_clicked(p_name: String, message: String):
	if not get_tree().paused or not is_playing:
		return
	read_header.text = p_name + " died here."
	read_message.text = message
	read_box.visible = true
