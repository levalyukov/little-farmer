class_name Cursor extends Node2D

@onready var hint_sprite:Sprite2D = $Hint

enum MouseStates { DEFAULT, ACTIVE }
enum MouseHints \
{
	NONE, LMB, RMB
}

const CURSOR: Dictionary = \
{
	MouseStates.DEFAULT:
	{
		"static": preload("res://assets/resources/ui/cursor/arrow_default.png"),
		"active": preload("res://assets/resources/ui/cursor/arrow_active.png"),
	},
	MouseStates.ACTIVE:
	{
		"static": preload("res://assets/resources/ui/cursor/clicked_default.png"),
		"active": preload("res://assets/resources/ui/cursor/clicked_active.png"),
	}
}

const HINTS: Dictionary = \
{
	MouseHints.LMB: preload("res://assets/resources/ui/cursor/hints/lmb.png"),
	MouseHints.RMB: preload("res://assets/resources/ui/cursor/hints/rmb.png")
}

var cursor_state: MouseStates = MouseStates.DEFAULT
var current_cursor_node: Node = null
var cursor_hint_state:MouseHints = MouseHints.NONE 


func _ready() -> void:
	Input.set_custom_mouse_cursor(CURSOR[cursor_state]["static"], Input.CURSOR_ARROW, Vector2(0, 0))


func change_cursor(node: Node, state: MouseStates, hint:MouseHints = MouseHints.NONE) -> void:
	cursor_state = state
	current_cursor_node = node

	if hint != MouseHints.NONE:
		var mouse_position:Vector2i = get_global_mouse_position()
		var hint_position:Vector2i = Vector2i(
			mouse_position.x - 8, 
			mouse_position.y + 32
		)

		cursor_hint_state = hint
		hint_sprite.visible = true
		hint_sprite.scale = Vector2(1.75, 1.75)
		hint_sprite.set_position(hint_position)
		hint_sprite.texture = HINTS[cursor_hint_state] \
		if HINTS.has(cursor_hint_state) else null

	Input.set_custom_mouse_cursor(CURSOR[cursor_state]["static"], Input.CURSOR_ARROW, Vector2(0, 0))


func reset_cursor(node: Node) -> void:
	if current_cursor_node == node:
		hint_sprite.visible = false
		cursor_state = MouseStates.DEFAULT
		current_cursor_node = node
		Input.set_custom_mouse_cursor(CURSOR[cursor_state]["static"], Input.CURSOR_ARROW, Vector2(0, 0))


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		if hint_sprite.visible:
			var mouse_position:Vector2i = get_global_mouse_position()
			var hint_position:Vector2i = Vector2i(
				mouse_position.x - 8, 
				mouse_position.y + 32
			)
			hint_sprite.set_position(hint_position)

		if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
			match cursor_state:
				MouseStates.DEFAULT:
					if event.is_released():
						Input.set_custom_mouse_cursor(CURSOR[cursor_state]["static"], Input.CURSOR_ARROW, Vector2(0, 0))

					if event.is_pressed():
						Input.set_custom_mouse_cursor(CURSOR[cursor_state]["active"], Input.CURSOR_ARROW, Vector2(0, 0))

				MouseStates.ACTIVE:
					if event.is_pressed():
						Input.set_custom_mouse_cursor(CURSOR[cursor_state]["active"], Input.CURSOR_ARROW, Vector2(0, 0))

					if event.is_released():
						Input.set_custom_mouse_cursor(CURSOR[cursor_state]["static"], Input.CURSOR_ARROW, Vector2(0, 0))
