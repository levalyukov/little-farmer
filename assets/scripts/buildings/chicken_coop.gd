extends Node2D

@onready var cycle: WorldCycle = get_tree().current_scene.cycle
@onready var build: BuildManager = get_tree().current_scene.build
@onready var animals: AnimalManager = get_tree().current_scene.animals

@onready var collision: Area2D = $Area2D
@onready var sprite: Sprite2D = $Sprite2D

const TEXTURES: Dictionary = {
	WorldCycle.Season.SPRING: preload("res://assets/resources/buildings/chicken_coop/summer.png"),
	WorldCycle.Season.SUMMER: preload("res://assets/resources/buildings/chicken_coop/summer.png"),
	WorldCycle.Season.AUTUMN: preload("res://assets/resources/buildings/chicken_coop/summer.png"),
	WorldCycle.Season.WINTER: preload("res://assets/resources/buildings/chicken_coop/summer.png")
}


func _ready() -> void:
	if !is_instance_valid(cycle) || !is_instance_valid(build) || !is_instance_valid(animals):
		printerr("Managers is NULL.")
		return

	if !TEXTURES.is_empty() && sprite != null:
		sprite.texture = TEXTURES[cycle.season]

	if collision != null:
		collision.input_pickable = true
		collision.input_event.connect(
			func(_viewport: Node, event: InputEvent, _index: int) -> void:
				if (
					!build.trigger
					&& !build.buildings.has("Grid")
					&& event is InputEventMouseButton
					&& event.button_index == MOUSE_BUTTON_LEFT
					&& event.pressed
				):
					UIManager.remove_ui(UIManager.get_ui("HUD"))
					var menu: Control = UIManager.add_ui(UIManager.MENUS.ANIMAL_COOP)
					if UIManager.tooltip && UIManager.cursor && sprite.material:
						UIManager.tooltip.unregister_hover(self)
						UIManager.cursor.reset_cursor(self)
						sprite.material.set_shader_parameter("highligth", false)
						if menu != null:
							menu.update(self)
		)

		collision.mouse_entered.connect(
			func() -> void:
				if sprite.material:
					sprite.material.set_shader_parameter(
						"destroy",
						build.buildings.has("Grid") && build.buildings["Grid"].mode == BuildManager.GridModes.DESTROY
					)
					sprite.material.set_shader_parameter(
						"highligth",
						(
							(
								build.buildings.has("Grid")
								&& build.buildings["Grid"].mode == BuildManager.GridModes.DESTROY
							)
							|| UIManager.get_ui("HUD")
						)
					)

					if UIManager.get_ui("HUD"):
						UIManager.cursor.change_cursor(self, Cursor.MouseStates.ACTIVE)
						UIManager.tooltip.register_hover(self, animals.get_build_name(AnimalManager.AnimalType.CHICKEN))
		)
		collision.mouse_exited.connect(
			func() -> void:
				if sprite.material:
					sprite.material.set_shader_parameter("destroy", false)
					sprite.material.set_shader_parameter("highligth", false)

				if UIManager.get_ui("HUD") && UIManager.tooltip && UIManager.cursor:
					UIManager.tooltip.unregister_hover(self)
					UIManager.cursor.reset_cursor(self)
		)

	animals.add_coop(self, AnimalManager.AnimalType.CHICKEN)


func _exit_tree() -> void:
	if animals != null:
		animals.remove_coop(self)
