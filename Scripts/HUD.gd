extends Control

@onready var health_bar = $EnemyHealthBar
@onready var enemy = $"../../Enemy/Damageable"

func _ready():
	connect_enemy(enemy)
	
func connect_enemy(enemy):
	enemy.health_changed.connect(update_health_bar)
	update_health_bar(enemy.current_health, enemy.max_health)
	
func update_health_bar(current: int, max: int):
	health_bar.max_value = max
	health_bar.value = current
	
	var percent := float(current) / float(max)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0 - percent, 0.25 + percent, 0.5)  
		
	health_bar.add_theme_stylebox_override("fill", fill)
	
