extends PathFollow2D

@export var speed: float = 32.0
@export_node_path var enemy_path: NodePath
var enemy_node: Node2D

func _ready() -> void:
	enemy_node = get_node(enemy_path)
	
func _process(delta: float) -> void:
	if progress_ratio < 1.0:
		var path_length = get_parent().curve.get_baked_length()
		progress += speed * delta
		if progress >= path_length: progress = path_length
		
	if enemy_node:
		enemy_node.global_position = global_position
 
