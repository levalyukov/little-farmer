extends CanvasLayer

@onready var cursor: Cursor = $Cursor
@onready var blur: BlurEffect = $Blur
@onready var blackout: BlackoutEffect = $Blackout
@onready var tooltip: Tooltip = $Tooltip

const MENUS: Dictionary = \
{
	PAUSE = preload("res://assets/nodes/ui/menu/pause.tscn"),
	OPTIONS = preload("res://assets/nodes/ui/menu/settings.tscn"),
	CREDITS = preload("res://assets/nodes/ui/menu/credits.tscn"),
	HUD = preload("res://assets/nodes/ui/hud/hud.tscn"),
	BUILD = preload("res://assets/nodes/ui/windows/build_menu.tscn"),
	INVENTORY = preload("res://assets/nodes/ui/windows/inventory.tscn"),
	MAILBOX = preload("res://assets/nodes/ui/windows/mail.tscn"),
	TOOLTIP = preload("res://assets/nodes/ui/hud/tooltip.tscn"),
	ANIMAL_COOP = preload("res://assets/nodes/ui/windows/buildings/animal_coop.tscn"),
	ANIMAL_PANEL = preload("res://assets/nodes/ui/windows/buildings/animal_panel.tscn")
}

var ui: Dictionary
var mouse_entered:bool = false 


func add_ui(object: PackedScene, only: bool = true) -> Control:
	var node: Control = object.instantiate()

	if only:
		if !ui.has(node.name) && node != null:
			ui[node.name] = node
			self.add_child(node)
		else:
			node = null
	else:
		self.add_child(node, true)
		ui[node.name] = node

	return node


func remove_ui(node: Control) -> void:
	if node != null \
	&& ui.has(node.name):
		ui.erase(node.name)
		self.remove_child(node)
		node.queue_free()


func create_ui(object: PackedScene) -> Control:
	return object.instantiate() \
	if object != null else null


func get_ui(node_name: String) -> Control:
	return ui[node_name] \
	if ui.has(node_name) \
	else null


func button_register(node: Button, text:String = "") -> void:
	if node == null:
		printerr("Error during button registration: Node is NULL.")
		return

	node.pressed.connect(_button_pressed.bind(node))
	node.mouse_entered.connect(_button_hovered.bind(node, text))
	node.mouse_exited.connect(_button_exited.bind(node))

func slider_register(node: Slider) -> void:
	if node == null:
		printerr("Error during slider registration: Node is NULL.")
		return

	node.mouse_entered.connect(_slider_hovered.bind(node))
	node.mouse_exited.connect(_slider_exited.bind(node))


func _button_pressed(node: Node) -> void:
	if !node.disabled:
		SoundManager.play_sound("ui/click", false)

func _button_hovered(node: Node, text:String = "") -> void:
	if !node.disabled:
		if !mouse_entered: mouse_entered = true
		SoundManager.play_sound("ui/hover", false)
		cursor.change_cursor(node, Cursor.MouseStates.ACTIVE)
		if text.replace(" ", "").length() > 0:
			UIManager.tooltip.register_hover(node, text)

func _button_exited(node: Node) -> void:
	if mouse_entered: mouse_entered = false
	UIManager.cursor.change_cursor(node, Cursor.MouseStates.DEFAULT)
	UIManager.tooltip.unregister_hover(node)

func _slider_hovered(node: Node) -> void:
	SoundManager.play_sound("ui/hover", false)
	cursor.change_cursor(node, Cursor.MouseStates.ACTIVE)

func _slider_exited(node: Node) -> void:
	UIManager.cursor.change_cursor(node, Cursor.MouseStates.DEFAULT)
