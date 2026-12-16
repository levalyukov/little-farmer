extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var indicator: Sprite2D = $Indicator
@onready var collision: Area2D = $Area2D
@onready var anim: AnimationPlayer = $Animation

var id: int = 0
var level: int = 0
var max_level: int = -1


func _ready() -> void:
	if collision != null:
		collision.mouse_entered.connect(
			func() -> void:
				if sprite.material:
					var build: BuildManager = get_tree().current_scene.build

					if (
						build
						&& build.buildings.has("Grid")
						&& get_parent().plants[self.name]["growed"]
						&& build.buildings["Grid"] is Node2D
						&& build.buildings["Grid"].mode == BuildManager.GridModes.HARVESTING
					):
						sprite.material.set_shader_parameter("success", true)
						sprite.material.set_shader_parameter("destroy", false)
						sprite.material.set_shader_parameter("highligth", true)

					if (
						build
						&& build.buildings.has("Grid")
						&& build.buildings["Grid"] is Node2D
						&& build.buildings["Grid"].mode == BuildManager.GridModes.DESTROY
					):
						sprite.material.set_shader_parameter("success", false)
						sprite.material.set_shader_parameter("destroy", true)
						sprite.material.set_shader_parameter("highligth", true)
						return

					if !(build && build.buildings.has("Grid") && build.buildings["Grid"] is Node2D):
						sprite.material.set_shader_parameter("success", false)
						sprite.material.set_shader_parameter("destroy", false)
						sprite.material.set_shader_parameter("highligth", true)

						UIManager.cursor.change_cursor(self, Cursor.MouseStates.ACTIVE)
						UIManager.tooltip.register_hover(
							self,
							(
								"%s\n%d/%d %s"
								% [
									Crops.get_crop_name(id),
									level,
									max_level,
									(
										"Погибло"
										if get_parent().plants[self.name]["dead"]
										else (
											"Выросло"
											if get_parent().plants[self.name]["growed"]
											else (
												"Требует полива"
												if !get_parent().plants[self.name]["watering"]
												else "Растет"
											)
										)
									)
								]
							)
						)
		)

		collision.mouse_exited.connect(
			func() -> void:
				UIManager.cursor.reset_cursor(self)
				UIManager.tooltip.unregister_hover(self)
				if sprite.material:
					sprite.material.set_shader_parameter("destroy", false)
					sprite.material.set_shader_parameter("highligth", false)
		)


func update() -> void:
	if sprite == null:
		return

	level = clamp(level + 1, 1, max_level)
	sprite.region_rect.position.x = level * Crops.SIZE.x
