extends Node2D

@export var enemy_scene: PackedScene
@export var path: NodePath
@export var enemy_count: int = 5
@export var spacing: float = 100.0
@export var speed: float = 100.0

@onready var lose: TextureRect = $TextureRect2
@onready var win: TextureRect = $TextureRect3

@export var buttons: Array[TextureButton]
@export var scenes: Array[PackedScene]
@onready var tilemap: TileMapLayer = $TileMapLayer

var path_node: Path2D
var trackers: Array[PathFollow2D] = []
var enemies: Array[Node2D] = []
var next_spawn_index: int = 0

var active_index: int = -1

func _ready() -> void:
	path_node = get_node(path)
	lose.visible = false
	win.visible = false
	
	for i in buttons.size():
		buttons[i].pressed.connect(_on_button_pressed.bind(i))
		
func _process(delta: float) -> void:
	var path_length = path_node.curve.get_baked_length()
	var any_enemy_reached_end = false
	for i in trackers.size():
		var tracker = trackers[i]
		var enemy = enemies[i]
		
		if not is_instance_valid(enemy):
			continue
		
		if tracker.progress < path_length:
			tracker.progress += speed * delta
			if tracker.progress > path_length:
				tracker.progress = path_length
				any_enemy_reached_end = true
		
		enemy.global_position = tracker.global_position
		
	if next_spawn_index < enemy_count:
		
		if next_spawn_index == 0:
			spawn_enemy()
			
		else:
			var prev_tracker = trackers[next_spawn_index - 1]
			if prev_tracker.progress >= spacing:
				spawn_enemy()
	if any_enemy_reached_end:
		lose.visible = true
				
func spawn_enemy() -> void:
	var tracker = PathFollow2D.new()
	path_node.add_child(tracker)
	tracker.progress = 0
	trackers.append(tracker)
	
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemies.append(enemy)
	
	next_spawn_index += 1
	
func _on_button_pressed(index: int) -> void:
	active_index = index
	buttons[index].disabled = true

func _unhandled_input(event) -> void:
	if active_index == -1:
		return
	
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var world_pos = get_global_mouse_position()
			var cell = tilemap.local_to_map(world_pos)
			
			var scene_to_spawn: PackedScene = scenes[active_index]
			var node = scene_to_spawn.instantiate()
			tilemap.add_child(node)
			node.global_position = tilemap.map_to_local(cell)
			
			buttons[active_index].hide()
			active_index = -1
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			buttons[active_index].disabled = false
			active_index = -1
