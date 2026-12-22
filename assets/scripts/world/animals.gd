class_name AnimalManager extends Node2D

@export var tilemap:TileMap

const MAP:Array[Vector2i] = [Vector2i(-9,-13), Vector2i(48,24)]


func get_random_vector() -> Vector2i:
    return Vector2i(
        randi_range(MAP[0].x, MAP[1].x),
        randi_range(MAP[0].y, MAP[1].y)
    )


func get_vector_path(pos:Vector2, target:Vector2i) -> Array[Vector2i]:
    if !is_instance_valid(tilemap):
        printerr("Tilemap is NULL.")
        return []

    var cells:Array[Vector2i] = tilemap.astar.get_id_path(
        tilemap.local_to_map(pos), 
        tilemap.local_to_map(target)
    ).slice(1)

    return cells
