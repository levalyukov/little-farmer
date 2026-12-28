extends CharacterBody2D

@onready var animals:AnimalManager = get_parent()
@onready var sprite:Sprite2D = $Sprite2D

enum Behavior {IDLE, SITTING, WANDER, EATING}

const IDLE_TIME:Vector2i 	= Vector2i(2, 6)
const SITTING_TIME:Vector2i = Vector2i(10, 30)
const WANDER_TIME:Vector2i 	= Vector2i(30, 60)
const EATING_TIME:Vector2i 	= Vector2i(15, 40)
const ANIMATION_SPEED:float = 0.2

@export var idle:CompressedTexture2D
@export var sitting:CompressedTexture2D
@export var movement_vertical:CompressedTexture2D
@export var movement_horizontal:CompressedTexture2D
@export var eating:CompressedTexture2D
@export var speed:int = 15:
	#* Почему-то в инспекторе не работает...
	set(v): speed = v if v > 0 else 15

var timer:Timer = null
var behavior_state:Behavior = Behavior.WANDER
var movement_path:Array[Vector2i] = []
var movement_target:Vector2i
var frame_step:float = 0.0

func _ready() -> void:
	if !animals\
	|| !is_instance_valid(animals.build)\
	|| !is_instance_valid(animals.tilemap):
		printerr("AnimalsManager/BuildManager/TileMap is NULL.")
		set_physics_process(false)
		return

	timer = Timer.new()
	timer.wait_time = randi_range(IDLE_TIME.x, IDLE_TIME.y)
	timer.autostart = true
	timer.timeout.connect(_change_behavior)
	self.add_child(timer)

	sprite.region_enabled = true
	sprite.region_rect.size = Vector2i(16,16)
	self.input_pickable = true
	self.input_event.connect(
		func(_v: Node, event: InputEvent, _i: int) -> void:
			if !animals.build.trigger 					\
			&& event is InputEventMouseButton 			\
			&& event.button_index == MOUSE_BUTTON_LEFT 	\
			&& event.pressed:
				var panel:Control = UIManager.add_ui(UIManager.MENUS.ANIMAL_PANEL)
				if panel != null && sprite.material:
					panel.update(self)
					UIManager.remove_ui(UIManager.get_ui("HUD"))
					UIManager.tooltip.unregister_hover(self)
					UIManager.cursor.reset_cursor(self)
					sprite.material.set_shader_parameter("highligth", false)
	)

	self.mouse_entered.connect(
		func() -> void:
			if UIManager.get_ui("HUD") \
			&& !animals.build.trigger \
			&& UIManager.tooltip \
			&& UIManager.cursor\
			&& sprite.material:
				UIManager.tooltip.register_hover(self, 
					animals.animals[self.name]["name"]\
					if animals.animals.has(self.name) \
					&& animals.animals[self.name].has("name")
					else ""
				)
				
				UIManager.cursor.change_cursor(self, Cursor.MouseStates.ACTIVE, Cursor.MouseHints.LMB)
				sprite.material.set_shader_parameter("highligth", true)
	)

	self.mouse_exited.connect(
		func() -> void:
			if UIManager.get_ui("HUD") \
			&& !animals.build.trigger \
			&& UIManager.tooltip \
			&& UIManager.cursor\
			&& sprite.material:
				UIManager.tooltip.unregister_hover(self)
				UIManager.cursor.reset_cursor(self)
				sprite.material.set_shader_parameter("highligth", false)
	)

func _change_behavior() -> void:	
	var wait:int = 0
	frame_step = 0.0
	sprite.region_rect.position.x = 0
	match randi_range(0, Behavior.size()-1):
		Behavior.IDLE:
			sprite.texture = idle
			behavior_state = Behavior.IDLE
			sprite.region_rect.position.y = 0
			wait = randi_range(IDLE_TIME.x, IDLE_TIME.y)

		Behavior.SITTING:
			sprite.texture = sitting
			behavior_state = Behavior.SITTING
			wait = randi_range(SITTING_TIME.x, SITTING_TIME.y)

		Behavior.WANDER: 
			movement_path.clear()
			movement_target = Vector2i(0,0)
			behavior_state = Behavior.WANDER
			wait = randi_range(WANDER_TIME.x, WANDER_TIME.y)

		Behavior.EATING:
			sprite.texture = eating
			behavior_state = Behavior.EATING
			wait = randi_range(EATING_TIME.x, EATING_TIME.y)

	timer.wait_time = wait


func _physics_process(delta:float) -> void:
	match behavior_state:
		Behavior.WANDER:
			if movement_path.is_empty():
				movement_target = Vector2i(
					randi_range(animals.MAP[0].x, animals.MAP[1].x),
					randi_range(animals.MAP[0].y, animals.MAP[1].y)
				)

				movement_path = animals.tilemap.get_vector_path(
					self.global_position, movement_target)

			else:
				var target_position:Vector2 = animals.tilemap.map_to_local(movement_path.front())
				
				if sprite.texture != null\
				&& sprite.texture not in [idle, sitting]:
					frame_step += delta
					if abs(frame_step) > ANIMATION_SPEED:
						frame_step = 0.0
						if sprite.region_rect.position.x + 16 > sprite.texture.get_size().x-16:
							sprite.region_rect.position.x = 0
						else: sprite.region_rect.position.x += 16
						
				match global_position.direction_to(target_position):
					Vector2.LEFT: 
						sprite.texture = movement_horizontal
						sprite.region_rect.position.y = 16
					Vector2.RIGHT: 
						sprite.texture = movement_horizontal
						sprite.region_rect.position.y = 0
					Vector2.DOWN: 
						sprite.texture = movement_vertical
						sprite.region_rect.position.y = 16
					Vector2.UP: 
						sprite.texture = movement_vertical
						sprite.region_rect.position.y = 0

				global_position = global_position.move_toward(
					target_position, speed*delta
				)

				if global_position == target_position:
					movement_path.pop_front()
					movement_path = animals.tilemap.get_vector_path(
						self.global_position, movement_target)
				
