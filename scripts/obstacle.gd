extends Area2D

var speed: float = 350.0

signal player_hit

func _ready():
	var points = PackedVector2Array([
		Vector2(-25, 0),
		Vector2(0, -45),
		Vector2(25, 0)
	])
	
	$Polygon2D.polygon = points
	$Polygon2D.color = Color("#FF3864")
	$CollisionPolygon2D.polygon = points
	
	body_entered.connect(_on_body_entered)
	
func _physics_process(delta):
	position.x -= speed * delta
	
	if position.x < -100:
		queue_free()
		
func _on_body_entered(body):
	if body.name == "Player":
		player_hit.emit()
