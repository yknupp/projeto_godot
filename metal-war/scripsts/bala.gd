extends Area2D

const SPEED = 400
var direction = 1 

func _physics_process(delta):
	position.x += SPEED * direction * delta

func set_direction(dir):
	direction = dir
	if dir < 0:
		if has_node("Sprite2D"):
			$Sprite2D.flip_h = true
		elif has_node("AnimatedSprite2D"):
			$AnimatedSprite2D.flip_h = true

func _on_body_entered(body):
	if body.is_in_group("enemy"):
		if body.has_method("take_damage"):
			body.take_damage()
		queue_free()
	elif body.name != "Player":
		queue_free()
