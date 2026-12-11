extends Node2D

const OBSTACLE = preload("res://scenes/obstacle.tscn")
const COIN = preload("res://scenes/coin.tscn")

var game_running: bool = false
var game_over: bool = false

var score: float = 0
var coins: int = 0
var best_score: int = 0
var game_speed: float = 350.0

@onready var player = $Player
@onready var score_label = $UI/ScoreLabel
@onready var best_label = $UI/BestLabel
@onready var message = $UI/MessageLabel
@onready var coin_label = $UI/CoinLabel

func _ready():
	load_best_score()
	
	var platform_points = PackedVector2Array([
		Vector2(-576, -20),
		Vector2(576, -20),
		Vector2(576, 20),
		Vector2(-576, 20)
	])
	
	$Floor/Polygon2D.polygon = platform_points
	$Ceiling/Polygon2D.polygon = platform_points
	
	$Floor/Polygon2D.color = Color("C084FC")
	$Ceiling/Polygon2D.color = Color("#C084FC")
	
	$ObstacleTimer.timeout.connect(spawn_obstacle)
	$CoinTimer.timeout.connect(spawn_coin)
	
	player.set_physics_process(false)
	
	setup_menu()
	show_main_menu()
	
	score_label.text = "SCORE: 0"
	best_label.text = "BEST: " + str(best_score)
	
	coin_label.text = "COINS: 0"
	
func _process(delta):
	if not game_running:
		if Input.is_action_just_pressed("flip") and not game_over:
			start_game()
			
		elif game_over and Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
			
		return
		
	score += delta * 10
	
	game_speed = min(
		350.0 + score * 0.3,
		750.0
	)
	
	score_label.text = "SCORE: " + str(int(score))
	
	for object in get_tree().get_nodes_in_group("moving_objects"):
		object.speed = game_speed
		
func start_game():
	game_running = true
	game_over = false
	
	message.hide()
	$UI/MenuPanel.hide()
	
	player.set_physics_process(true)
	
	$ObstacleTimer.start()
	$CoinTimer.start()
	
func spawn_obstacle():
	if not game_running:
		return
		
	var obstacle = OBSTACLE.instantiate()
	
	obstacle.speed = game_speed
	obstacle.position.x = 1200
	
	if randf() < 0.5:
		obstacle.position.y = 608
	else:
		obstacle.position.y = 40
		obstacle.rotation = PI
		
	add_child(obstacle)
	
	obstacle.add_to_group("moving_objects")
	obstacle.player_hit.connect(end_game)
	
func spawn_coin():
	if not game_running:
		return
		
	var coin = COIN.instantiate()
	
	coin.speed = game_speed
	coin.position = Vector2(
		1200,
		randf_range(120, 528)
	)
	
	add_child(coin)
	
	coin.add_to_group("moving_objects")
	coin.collected.connect(add_coin_score)
	
func add_coin_score():
	if game_running:
		coins +=1
		score += 10
		
		coin_label.text = "COINS: " + str(coins)
		
		$CoinSound.play()
		
func end_game():
	if not game_running:
		return
		
	game_running = false
	game_over = true
	
	$CollisionSound.play()
	$BackgroundMusic.stop()
	
	$ObstacleTimer.stop()
	$CoinTimer.stop()
	
	player.set_physics_process(false)
	
	for object in get_tree().get_nodes_in_group("moving_objects"):
		object.set_physics_process(false)
		
	if int(score) > best_score:
		best_score = int(score)
		save_best_score()
		
	best_label.text ="BEST: " + str(best_score)
	
	show_game_over()
	
func save_best_score():
	var file = FileAccess.open(
		"user://highscore.save",
		FileAccess.WRITE
	)
	
	if file:
		file.store_32(best_score)
		
func load_best_score():
	if FileAccess.file_exists("user://highscore.save"):
		var file = FileAccess.open(
			"user://highscore.save",
			FileAccess.READ
		)
		
		if file:
			best_score = file.get_32()

func setup_menu():
	message.bbcode_enabled = true
	message.scroll_active = false
	message.fit_content = false
	message.position = Vector2(0, 155)
	message.size = Vector2(1152, 400)
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	$UI/MenuPanel.position = Vector2(276, 125)
	$UI/MenuPanel.size = Vector2(600, 400)
	$UI/MenuPanel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var style = StyleBoxFlat.new()
	
	style.bg_color = Color("#0D081C")
	style.border_color = Color("#C084FC")
	style.set_border_width_all(2)
	style.set_corner_radius_all(24)
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 12
	
	$UI/MenuPanel.add_theme_stylebox_override(
		"panel", style
	)
	
func show_main_menu():
	$UI/MenuPanel.show()
	message.show()
	
	message.text = (
		"[center]"
		+ "[font_size=72][b]"
		+ "[color=#C084FC]FLIP[/color]"
		+ "[color=#22D3EE]VERSE[/color]"
		+ "[/b][/font_size]\n"
		+ "[font_size=24][color=#C4B5FD]"
		+ "FLIP. SURVIVE. REPEAT."
		+ "[/color][/font_size]\n\n"
		+ "[font_size=30][color=#22D3EE]"
		+ "[b]PRESS SPACE TO PLAY[/b]"
		+ "[/color][/font_size]\n\n"
		+ "[font_size=18][color=#94A3B8]"
		+ "DEFY GRAVITY. BREAK LIMITS."
		+ "[/color][/font_size]"
		+ "[/center]"
	)
	
func show_game_over():
	$UI/MenuPanel.show()
	message.show()
	
	message.text = (
		"[center]"
		+ "[font_size=48][color=#FF3864]"
		+ "[b]GAME OVER[/b][/color][/font_size]\n\n"
		+ "[font_size=20][color=#94A3B8]"
		+ "FINAL SCORE[/color][/font_size]\n"
		+ "[font_size=64][color=#22D3EE][b]"
		+ str(int(score))
		+ "[/b][/color][/font_size]\n"
		+ "[font_size=28][color=#FFD700]"
		+ "Coins: " + str(coins)
		+ "[/color][/font_size]\n\n"
		+ "[font_size=26][color=#C084FC][b]"
		+ "PRESS R TO RESTART"
		+ "[/b][/color][/font_size]"
		+ "[/center]"
	)
	
