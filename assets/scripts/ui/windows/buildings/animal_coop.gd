extends Control

@onready var animals:AnimalManager = get_tree().current_scene.animals

@onready var close:Button = $Close
@onready var anim:AnimationPlayer = $Animation
@onready var container:VBoxContainer = $Margin/Margin/HBox/Margin/Scroll/Margin/VBox
@onready var icon:TextureRect = $Margin/Margin/HBox/VBox/Icon/TextureRect
@onready var header:Label = $Margin/Margin/HBox/VBox/Header/Label
@onready var summary:RichTextLabel = $Margin/Margin/HBox/VBox/Summary/Scroll/RichTextLabel

func _ready() -> void:
    if !is_instance_valid(animals):
        printerr("AnimalsManager is NULL.")
        return

    UIManager.button_register(close)
    close.pressed.connect(
        func() -> void:
            UIManager.add_ui(UIManager.MENUS.HUD)
            UIManager.blur.blur(false)
            anim.play("hide")
    )

    anim.play("show")
    UIManager.blur.blur(true)
    anim.animation_finished.connect(
        func(anim_name:StringName) -> void:
            if anim_name != "show":
                UIManager.remove_ui(self)
    )

func update(node:Node2D) -> void:
    if animals == null \
    || !animals.coops.has(node.name):
        return

    var data:Dictionary = animals.coops[node.name]
    icon.texture = node.sprite.texture \
    if node.sprite != null \
    && node.sprite.texture != null \
    else null

    header.text = tr(data["name"])
    summary.text = "%s: %d" % [
        tr("animal_coop.summary.count"), 
        data["animals"].size() if data.has("animals")\
        && data["animals"] is Array else -1
    ]

    _update_container(
        data["animals"] if data.has("animals")\
        && data["animals"] is Array else []
    )

func _update_container(data:Array) -> void:
    if data.is_empty():
        return

    if container.get_children().size() > 0:
        for i in container.get_children():
            container.remove_child(i)

    for j in data:
        container.add_child(_create_button(
            j, j.idle if j != null && j.idle is CompressedTexture2D else null, 
            animals.animals[j.name]["name"]
        ))

func _create_button(_self:Node2D, _icon:CompressedTexture2D, _name:String) -> Control:
    var parent:MarginContainer = MarginContainer.new()
    var button:Button = Button.new()
    var hbox:HBoxContainer = HBoxContainer.new()
    var margin:MarginContainer = MarginContainer.new()
    var rect:TextureRect = TextureRect.new()
    var label:Label = Label.new()

    label.text = _name
    rect.texture = _icon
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
    
    UIManager.button_register(button)
    button.pressed.connect(
        func()->void:
            var panel:Control = UIManager.add_ui(UIManager.MENUS.ANIMAL_PANEL)
            if panel != null\
            && _self != null:
                panel.update(_self)
                anim.play("hide")
    )

    parent.add_child(button)
    parent.add_child(hbox)
    hbox.add_child(margin)
    margin.add_child(rect)
    hbox.add_child(label)

    return parent

    
    