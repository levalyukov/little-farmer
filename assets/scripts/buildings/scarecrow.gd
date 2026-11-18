extends Node2D

@onready var cycle: WorldCycle = get_tree().current_scene.cycle
@onready var build: BuildManager = get_tree().current_scene.build
@onready var collision: Area2D = $Area2D
@onready var sprite: Sprite2D = $Sprite2D

const TEXTURES: Dictionary = {
	WorldCycle.Season.SPRING: preload("res://assets/resources/buildings/scarecrow/spring.png"),
	WorldCycle.Season.SUMMER: preload("res://assets/resources/buildings/scarecrow/summer.png"),
	WorldCycle.Season.AUTUMN: preload("res://assets/resources/buildings/scarecrow/autumn.png"),
	WorldCycle.Season.WINTER: preload("res://assets/resources/buildings/scarecrow/winter.png")
}


func _ready() -> void:
	if !is_instance_valid(cycle) || !is_instance_valid(build):
		printerr("WorldCycle or BuildManager node is NULL.")
		return

	if !TEXTURES.is_empty() && sprite:
		sprite.texture = TEXTURES[cycle.season]

	if collision && sprite.material:
		collision.mouse_entered.connect(
			func() -> void:
				sprite.material.set_shader_parameter(
					"destroy",
					build.buildings.has("Grid") && build.buildings["Grid"].mode == BuildManager.GridModes.DESTROY
				)

				sprite.material.set_shader_parameter(
					"highligth",
					(
						(build.buildings.has("Grid") && build.buildings["Grid"].mode == BuildManager.GridModes.DESTROY)
						|| UIManager.get_ui("HUD")
					)
				)

				if UIManager.get_ui("HUD"):
					UIManager.tooltip.register_hover(self, tr("node.scarecrow.title"))
					UIManager.cursor.change_cursor(self, Cursor.States.ACTIVE)
		)

		collision.mouse_exited.connect(
			func() -> void:
				UIManager.tooltip.unregister_hover(self)
				UIManager.cursor.reset_cursor(self)
				sprite.material.set_shader_parameter("highligth", false)
		)
