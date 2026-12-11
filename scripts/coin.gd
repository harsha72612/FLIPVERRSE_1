extends Area2D

var speed: float = 350.0

signal collected

func _ready():
	var points = PackedVector2Array()
	
	for i in range(24):
		var angle = TAU * i / 24.0
		 
		points.append(
			Vector2(cos(angle), sin(angle)) * 12
		)
		
	$Polygon2D.polygon = points
	$Polygon2D.color = Color("FFD700")
	
	body_entered.connect(_on_body_entered)
	
func _physics_process(delta):
	position.x -= speed * delta
	
	if position.x < -100:
		queue_free()
		
func _on_body_entered(body):
	if body.name == "Player":
		collected.emit()
		queue_free()
