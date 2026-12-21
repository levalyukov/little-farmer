extends Control

@onready var anim: AnimationPlayer 		= $Animation
@onready var container:HBoxContainer	= $HBox
@onready var resume: Button 			= $HBox/Margin/Main/Container/Resume/Button
@onready var settings: Button 			= $HBox/Margin/Main/Container/Settings/Button
@onready var report: Button 			= $HBox/Margin/Main/Container/Report/Button
@onready var exit: Button 				= $HBox/Margin/Main/Container/Exit/Button
@onready var version: Label	 			= $HBox/Margin/Main/Container/Version


func _ready() -> void:
	self.visible = false
	anim.animation_finished.connect(
		func(anim_name: StringName) -> void:
			if anim_name != "show":
				UIManager.remove_ui(self)
	)

	self.visible = true
	UIManager.blur.blur(true)
	anim.play("show")
	_init_()


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc") \
	&& abs(self.modulate.a) == 1.0:
		_close()


func _close() -> void:
	UIManager.add_ui(UIManager.MENUS.HUD)
	UIManager.blur.blur(false)
	anim.play("hide")


func _init_() -> void:
	UIManager.button_register(resume)
	UIManager.button_register(settings)
	UIManager.button_register(report)
	UIManager.button_register(exit)
	version.text = "v%s (%s)" % [
		str(ProjectSettings.get_setting("application/config/version")),
		Engine.get_architecture_name()
	]

	resume.pressed.connect(func() -> void: _close())
	settings.pressed.connect(
		func() -> void:
			if container.get_children().size() == 1:
				var options:Control = UIManager.create_ui(UIManager.MENUS.OPTIONS)
				if options != null:
					options.size_flags_horizontal = Control.SIZE_SHRINK_END|Control.SIZE_EXPAND
					container.add_child(options)
	)

	report.pressed.connect(func() -> void: OS.shell_open("https://www.youtube.com/watch?v=gAsNvXDsrGA"))

	exit.pressed.connect(
		func() -> void:
			if is_instance_valid(UIManager.blackout):
				UIManager.blackout.anim.animation_finished.connect(
					func(animation_name: String) -> void:
						if animation_name != "show":
							GameData.save()
							get_tree().change_scene_to_file("res://levels/menu.tscn")
							UIManager.blur.blur(false)
							UIManager.remove_ui(self),
					CONNECT_ONE_SHOT
				)
				UIManager.blackout.blackout(true)
	)
