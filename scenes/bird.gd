extends CharacterBody2D

signal died

const GRAVITY = 900.0
const FLAP_VELOCITY = -300.0

@onready var anim = $AnimatedSprite2D

var is_alive = true


func _ready():
	anim.play("Idle")
	anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta):
	if not is_alive:
		return
	
	velocity.y += GRAVITY * delta
	
	if Input.is_action_just_pressed("flap"):
		velocity.y = FLAP_VELOCITY
		anim.stop()
		anim.play("Flap")
	
	move_and_slide()
	
	if position.y < 0 or position.y > 360:
		crash()


func crash():
	if is_alive:
		is_alive = false
		died.emit()


func _on_animation_finished():
	if anim.animation == "Flap" and is_alive:
		anim.play("Idle")
