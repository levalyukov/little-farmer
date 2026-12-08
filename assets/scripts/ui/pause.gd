extends Control

@onready var anim: AnimationPlayer = $Animation
@onready var resume: Button = $Margin/Main/Container/Resume/Button
@onready var settings: Button = $Margin/Main/Container/Settings/Button
@onready var report: Button = $Margin/Main/Container/Report/Button
@onready var exit: Button = $Margin/Main/Container/Exit/Button
@onready var version: Label = $Margin/Main/Container/Version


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
	if Input.is_action_just_pressed("esc") && abs(self.modulate.a) == 1.0:
		_close()


func _close() -> void:
	UIManager.add_ui(UIManager.MENUS.HUD)
	UIManager.blur.blur(false)
	anim.play("hide")


func _init_() -> void:
	version.text = (
		"v"
		+ str(ProjectSettings.get_setting("application/config/version"))
		+ " ("
		+ str(Engine.get_architecture_name())
		+ ")"
	)

	resume.pressed.connect(func() -> void: _close())
	settings.pressed.connect(
		func() -> void:
			UIManager.add_ui(UIManager.MENUS.OPTIONS)
			UIManager.remove_ui(self)
	)

	report.pressed.connect(func() -> void: Utils.open_url("https://www.youtube.com/watch?v=gAsNvXDsrGA"))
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

	resume.pressed.connect(UIManager.button_pressed)
	settings.pressed.connect(UIManager.button_pressed)
	report.pressed.connect(UIManager.button_pressed)
	exit.pressed.connect(UIManager.button_pressed)

	resume.mouse_entered.connect(UIManager.button_hovered.bind(resume))
	settings.mouse_entered.connect(UIManager.button_hovered.bind(settings))
	report.mouse_entered.connect(UIManager.button_hovered.bind(report))
	exit.mouse_entered.connect(UIManager.button_hovered.bind(exit))

	resume.mouse_exited.connect(UIManager.button_exited.bind(resume))
	settings.mouse_exited.connect(UIManager.button_exited.bind(settings))
	report.mouse_exited.connect(UIManager.button_exited.bind(report))
	exit.mouse_exited.connect(UIManager.button_exited.bind(exit))
