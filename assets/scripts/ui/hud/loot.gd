extends MarginContainer

@onready var anim:AnimationPlayer = $Animation
@onready var text:RichTextLabel = $Margin/RichTextLabel

func _ready() -> void:
    anim.play("create")
    anim.animation_finished.connect(
        func(anim_name:StringName)->void:
            if anim_name == "remove":
                self.queue_free()
    )

func text_update(image:CompressedTexture2D, title:String, amount:int) -> void:
    if text != null:
        text.clear()
        text.add_image(image,48,48)
        text.add_text(" %s %sx" % [title, str(amount)])

func remove() -> void:
    anim.play("remove")