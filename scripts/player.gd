extends CharacterBody2D

@export var gravity_force: float = 2200.0
@export var max_fall_speed: float = 1100.0

var gravity_direction: int = 1
var rotation_tween: Tween

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	
	$Polygon2D.polygon = PackedVector2Array([
		Vector2(-20, -20),
		Vector2(20, -20),
		Vector2(20, 20),
		Vector2(-20, 20)
	])
	
	$Polygon2D.color = Color('#22D3EE')

func _physics_process(delta):
	if Input.is_action_just_pressed("flip"):
		gravity_direction *= -1
		velocity.y = 0
		get_parent().get_node("FlipSound").play()
		
		if rotation_tween:
			rotation_tween.kill()
		
		rotation_tween = create_tween()
		rotation_tween.tween_property(
			$Polygon2D,
			"rotation",
			$Polygon2D.rotation + PI,
			0.25
		)
		
	velocity.y += gravity_force * gravity_direction * delta
	
	velocity.y = clampf(velocity.y, -max_fall_speed, max_fall_speed)
	
	velocity.x = 0
	
	move_and_slide()
	
