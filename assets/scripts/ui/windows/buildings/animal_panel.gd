extends Control

@onready var manager:AnimalManager = get_tree().current_scene.animals
@onready var anim:AnimationPlayer = $Animation
@onready var close:Button = $Close 

@onready var icon:TextureRect = $Margin/Margin/HBox/AnimalInfo/AnimalIcon/TextureRect
@onready var header:LineEdit = $Margin/Margin/HBox/AnimalInfo/AnimalName/LineEdit
@onready var description:RichTextLabel = $Margin/Margin/HBox/AnimalInfo/AnimalSummary/Margin/RichTextLabel
@onready var hint:Label = $Margin/Margin/HBox/Container/HintLabel/Label
@onready var container:VBoxContainer = $Margin/Margin/HBox/Container/Margin/Scroll/VBox

func _ready() -> void:
    anim.play("show")
    UIManager.blur.blur(true)
    anim.animation_finished.connect(
        func(anim_name:StringName) -> void:
            if anim_name != "show":
                UIManager.remove_ui(self)
    )

    UIManager.button_register(close)
    close.pressed.connect(
        func()->void:
            UIManager.add_ui(UIManager.MENUS.HUD)
            UIManager.blur.blur(false)
            anim.play("hide")
    )

func update(node:Node2D) -> void:
    if !is_instance_valid(manager):
        printerr("AnimalManager is invalid.")
        return

    if !node || !manager.animals.has(node.name):
        printerr("Invalid animal node.")
        return

    icon.texture = node.idle \
    if node.idle != null else null
    
    header.placeholder_text = tr("animal_panel.placeholder.text")
    header.text = manager.animals[node.name]["name"] \
    if manager.animals[node.name].has("name") else ""
    header.text_changed.connect(
        func(new_string:String)->void:
            if manager.animals.has(node.name)\
            && manager.animals[node.name].has("name")\
            && new_string.replace(" ", "").length() > 0:
                manager.animals[node.name]["name"] = new_string
            else:  
                manager.animals[node.name]["name"] = manager.get_animal_name(
                    manager.animals[node.name]["type"] \
                    if manager.animals.has(node.name) \
                    && manager.animals[node.name].has("type") \
                    && manager.animals[node.name]["type"] is \
                    AnimalManager.AnimalType else 0
                )
    )
    _update_container(node)

func _update_container(node:Node2D) -> void:
    if manager.coops.is_empty():
        return

    for i in manager.coops:
        container.add_child(_create_button(
            node, i,
            manager.coops[i]["node"].sprite.texture\
            if manager.coops[i]["node"].sprite != null\
            && manager.coops[i]["node"].sprite.texture != null\
            else null,
            manager.coops[i]["name"]
        ))

func _create_button(_self:Node2D, _coop:String, _texture:CompressedTexture2D, _name:String) -> Control:
    var parent:MarginContainer = MarginContainer.new()
    var button:Button = Button.new()
    var hbox:HBoxContainer = HBoxContainer.new()
    var margin:MarginContainer = MarginContainer.new()
    var rect:TextureRect = TextureRect.new()
    var label:Label = Label.new()

    label.text = _name
    rect.texture = _texture
    rect.custom_minimum_size = Vector2i(48,48)
    rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH
    rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    hbox.size_flags_horizontal = HORIZONTAL_ALIGNMENT_FILL
    hbox.size_flags_vertical = VERTICAL_ALIGNMENT_FILL
    rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
    margin.add_theme_constant_override("margin_top", 8)
    margin.add_theme_constant_override("margin_bottom", 8)
    margin.add_theme_constant_override("margin_right", 8)
    margin.add_theme_constant_override("margin_left", 8)
    button.disabled = true \
    if manager.animals[_self.name]["home"] == _coop\
    else false

    UIManager.button_register(button)
    button.pressed.connect(
        func() -> void:
            if manager != null\
            && manager.animals.has(_self.name):
                if manager.animals[_self.name]["home"] not in [null, _coop]\
                && manager.coops.has(manager.animals[_self.name]["home"]):
                    manager.coops[manager.animals[_self.name]\
                    ["home"]]["animals"].erase(_self)
                    
                manager.animals[_self.name]["home"] = _coop
                manager.coops[_coop]["animals"].append(_self)
                UIManager.add_ui(UIManager.MENUS.HUD)
                UIManager.blur.blur(false)
                anim.play("hide")
    )

    parent.add_child(button)
    parent.add_child(hbox)
    hbox.add_child(margin)
    margin.add_child(rect)
    hbox.add_child(label)

    return parent

