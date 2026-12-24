extends Area2D

signal clicked(player_name: String, message: String)

@onready var sprite = $Sprite2D 
@onready var name_label = $NameLabel

var player_name = ""
var message_text = ""

var textures = {
	"Tree": preload("res://assets/marker1.png"),
	"Heart": preload("res://assets/marker2.png"),
	"Candy Cane": preload("res://assets/marker3.png"),
	"Gingerbread Man": preload("res://assets/marker4.png")
}


func _ready():
	input_pickable = true
	input_event.connect(_on_input_event)


func setup(symbol_name: String, p_name: String, message: String):
	player_name = p_name
	message_text = message
	name_label.text = p_name
	if textures.has(symbol_name):
		sprite.texture = textures[symbol_name]
	else:
		sprite.texture = textures["Tree"]


func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(player_name, message_text)
