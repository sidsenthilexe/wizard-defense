extends Node2D

@export var enemy_group : String = "enemies"
@export var attack_interval: float = 5.0

var timer: Timer
func _ready() -> void:
	timer = Timer.new()
	timer.wait_time = attack_interval
	timer.autostart = true
	timer.one_shot = false
	add_child(timer)
	
	timer.timeout.connect(_on_attack_timeout)

func _on_attack_timeout() -> void:
	var closest_enemy: Node2D = get_closest_enemy()
	if closest_enemy: closest_enemy.queue_free()
func get_closest_enemy() -> Node2D:
	var enemies = get_tree().get_nodes_in_group(enemy_group)
	var closest: Node2D = null
	var min_dist = INF
	
	for enemy in enemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			closest = enemy
	return closest
