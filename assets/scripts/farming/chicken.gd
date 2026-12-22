extends CharacterBody2D

@onready var animals:AnimalManager = get_parent()
@onready var collision:Area2D = $Area2D
@onready var sprite:Sprite2D = $Sprite2D
@onready var agent:NavigationAgent2D = $Agent2D

const SPEED:int = 30
var path:Array[Vector2i] = []
var target:Vector2i

func _ready() -> void:
	if animals == null \
	&& animals.tilemap == null:
		set_physics_process(false)
		return

	target = animals.get_random_vector()
	path = animals.get_vector_path(self.global_position, target)

	self.input_pickable = true
	self.mouse_entered.connect(
		func() -> void:
			if UIManager.get_ui("HUD") && UIManager.tooltip && UIManager.cursor:
				UIManager.tooltip.register_hover(self, "Почтовый ящик")
				UIManager.cursor.change_cursor(self, Cursor.MouseStates.ACTIVE, Cursor.MouseHints.LMB)
	)

	self.mouse_exited.connect(
	func() -> void:
		if UIManager.get_ui("HUD") && UIManager.tooltip && UIManager.cursor:
			UIManager.tooltip.unregister_hover(self)
			UIManager.cursor.reset_cursor(self)
	)


func _physics_process(delta:float) -> void:
	if path.is_empty():
		return

	var target_position:Vector2 = animals.tilemap.map_to_local(path.front())
	global_position = global_position.move_toward(
		target_position, SPEED*delta
	)

	if global_position == target_position:
		path.pop_front()
		path = animals.get_vector_path(self.global_position, target)
