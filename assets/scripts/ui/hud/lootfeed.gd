extends Control

@onready var container:VBoxContainer = $Margin/VBox

const LOOT_NODE:PackedScene = preload("res://assets/nodes/ui/hud/loot.tscn")
const BACKGROUND_TEXTURE:CompressedTexture2D = preload("res://assets/resources/ui/panels/bg-2.png")

var timer:Timer = null
var loots:Dictionary = {}


func _ready() -> void:
    timer = Timer.new()
    timer.wait_time = 1.0
    timer.timeout.connect(_lifetime_update)
    self.add_child(timer)
    Inventory.inventory_update.connect(loot_feed)
    _timer_check()

func _lifetime_update() -> void:
    for i in loots:
        if loots[i]["timer"] - 1 > 0:
            loots[i]["timer"] -= 1
        else:
            loots[i]["node"].remove()
            loots.erase(i)
            _timer_check()

func loot_feed(id:int, amount:int) -> void:
    var data:Dictionary = Items.get_item(id)

    if !loots.has(id):
        var node:Control = LOOT_NODE.instantiate()
        if node != null:
            loots[id] = {}
            loots[id]["node"] = node
            loots[id]["timer"] = 5
            loots[id]["amount"] = amount
            container.add_child(node)
            node.text_update(data["icon"], data["title"], loots[id]["amount"])
    else:
        var node:Control = loots[id]["node"]
        loots[id]["amount"] += amount
        loots[id]["timer"] = 5
        node.text_update(data["icon"], data["title"], loots[id]["amount"])
    _timer_check()


func _timer_check() -> void:
    timer.start() if loots.size() > 0 else timer.stop()