class_name AnimalManager extends Node2D

@export var tilemap:TileMap
@export var build:BuildManager
@export var prefabs:PrefabContainer

enum AnimalType {CHICKEN}
enum AnimalMood {}
const MAP:Array[Vector2i] = [Vector2i(-9,-13), Vector2i(48,24)]
const ANIMALS:Dictionary = \
{
    AnimalType.CHICKEN: preload("res://assets/nodes/animals/chicken.tscn")
}

var timer:Timer = null
var coops:Dictionary = {}
var animals:Dictionary = {}

func _ready() -> void:
    timer = Timer.new()
    timer.wait_time = 1.0
    timer.timeout.connect(update_animals)
    self.add_child(timer)


func update_animals() -> void:
    if !animals.is_empty():
        return


func add_animal(type:AnimalType, pos:Vector2) -> Node2D: 
    if !ANIMALS.has(type) \
    || !is_instance_valid(tilemap)\
    || !is_instance_valid(prefabs):
        return null

    var node:Node2D = ANIMALS[type].instantiate()
    if node != null:
        var current_position:Vector2i = tilemap.map_to_local(tilemap.local_to_map(pos))
        var node_sprite:Sprite2D = node.get_node("Sprite2D")
        if node_sprite != null:
            prefabs.add_prefab(prefabs.create_prefab(
                PrefabContainer.PrefabType.SPAWN,
                current_position, 
                node_sprite.texture.get_size()
            ))

        node.position = current_position
        self.add_child(node, true)
        animals[node.name] = {}
        animals[node.name]["node"] = node
        animals[node.name]["type"] = type
        # animals[node.name]["mood"]
        animals[node.name]["name"] = get_animal_name(type)
        animals[node.name]["home"] = null
        if !animals.is_empty():
            timer.start()

    else: node = null

    return node

func get_animal() -> Node2D: 
    var node:Node2D = null
    return node

func remove_animal() -> void: 
    if animals.is_empty():
        timer.stop()

func add_coop(node:Node2D, type:AnimalType) -> void:
    if node == null \
    || coops.has(node.name):
        return

    coops[node.name] = {}
    coops[node.name]["node"] = node
    coops[node.name]["name"] = get_build_name(type)
    coops[node.name]["animals"] = []

func remove_coop(node:Node2D) -> void:
    if node == null \
    || !coops.has(node.name):
        return

    if coops[node.name]["animals"] is Array \
    && coops[node.name]["animals"].size() > 0:
        for i in coops[node.name]["animals"]: 
            if animals.has(i.name):
                animals[i.name]["home"] = null

    coops.erase(node.name)

func get_build_name(type:AnimalType) -> String:
    var result:String = ""

    match type:
        AnimalType.CHICKEN: result = tr("chicken_coop.title")

    return result

func get_animal_name(type:AnimalType) -> String:
    var result:String = ""

    match type:
        AnimalType.CHICKEN: result = tr("chicken.animal")

    return result