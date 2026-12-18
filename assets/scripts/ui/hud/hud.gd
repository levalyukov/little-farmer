extends Control

@onready var cycle: WorldCycle = get_tree().current_scene.cycle
@onready var build: BuildManager = get_tree().current_scene.build

@onready var anim: AnimationPlayer = $Animation
@onready var date: Label = $Main/Statistics/Container/HBox/Clock/Margin/HBox/MarginText/VBox/Day
@onready var time: Label = $Main/Statistics/Container/HBox/Clock/Margin/HBox/MarginText/VBox/Time
@onready var balance: Label = $Main/Statistics/Container/HBox/Balance/Margin/HBox/Money

@onready var trash: Button = $Main/Actions/Container/Buttons/HBox/Trash/Button
@onready var shovel: Button = $Main/Actions/Container/Buttons/HBox/Shovel/Button
@onready var watering: Button = $Main/Actions/Container/Buttons/HBox/Watering/Button
@onready var sickle: Button = $Main/Actions/Container/Buttons/HBox/Sickle/Button

@onready var mail: Button = $Main/Statistics/Actions/HBox/Mail/Button
@onready var building: Button = $Main/Statistics/Actions/HBox/Build/Button
@onready var inventory: Button = $Main/Statistics/Actions/HBox/Inventory/Button
@onready var book: Button = $Main/Statistics/Actions/HBox/TutorialBook/Button

const SEPARATION: String = ","


func _ready() -> void:
	if !is_instance_valid(build) || !is_instance_valid(cycle):
		printerr("BuildManager or WorldCycle is NULL.")
		return

	_update_balance(PlayerControl.balance)
	_update_datetime(cycle.day, cycle.hours, cycle.minuts)
	cycle.datetime_changed.connect(_update_datetime)

	self.visible = true
	anim.animation_finished.connect(
		func(animation_name: StringName) -> void:
			if animation_name != "show":
				UIManager.remove_ui(self)
	)

	anim.play("show")
	_init_hud()


func _update_balance(value: int) -> void:
	var format: String = ""
	var counter: int = 0

	for i in range(str(value).length() - 1, -1, -1):
		counter += 1
		format = str(value)[i] + format
		if counter % 3 == 0 && i != 0:
			format = SEPARATION + format

	balance.text = format


func _update_datetime(days: int, hours: int, minuts: int) -> void:
	time.text = str(hours) + ":" + str(minuts) + "0"
	date.text = tr("hud.date") + ": " + str(days)


func _init_hud() -> void:
	var buttons: Array[Button] = [trash, shovel, watering, sickle]
	var modes: Array[BuildManager.GridModes] = [
		BuildManager.GridModes.DESTROY,
		BuildManager.GridModes.FARMING,
		BuildManager.GridModes.WATERING,
		BuildManager.GridModes.HARVESTING
	]

	for i in buttons.size():
		UIManager.button_register(buttons[i])
		buttons[i].pressed.connect(
			func() -> void:
				build.grid_add(modes[i])
				anim.play("hide")
		)

	UIManager.button_register(book)
	UIManager.button_register(mail)
	UIManager.button_register(building)
	UIManager.button_register(inventory)

	mail.pressed.connect(_choose_ui.bind(UIManager.MENUS.MAILBOX))
	building.pressed.connect(_choose_ui.bind(UIManager.MENUS.BUILD))
	inventory.pressed.connect(_choose_ui.bind(UIManager.MENUS.INVENTORY))


func _choose_ui(ui: PackedScene) -> void:
	UIManager.add_ui(ui)
	anim.play("hide")
