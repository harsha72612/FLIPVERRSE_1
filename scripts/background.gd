extends Node2D

var offset: float = 0.0

func _process(delta):
	offset = fmod(offset + delta * 80, 48)
	queue_redraw()
	
func _draw():
	var grid_color = Color("#211735")
	
	for x in range(26):
		var px = x * 48 - offset
		
		draw_line(
			Vector2(px, 0),
			Vector2(px, 648),
			grid_color,
			1.0
		)
		
	for y in range(15):
		draw_line(
			Vector2(0, y * 48),
			Vector2(1152, y* 48),
			grid_color,
			1.0
		)
