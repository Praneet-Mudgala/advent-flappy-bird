extends Area2D

const SPEED = 180.0


func _ready():
	body_entered.connect(_on_body_entered)


func _process(delta):
	position.x -= SPEED * delta
	if position.x < -80:
		queue_free()


func _on_body_entered(body):
	if body.has_method("crash"):
		body.crash()
