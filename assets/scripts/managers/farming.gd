class_name FarmingManager extends Node2D

@onready var build: BuildManager = get_tree().current_scene.build
@onready var tilemap: TileMap = get_tree().current_scene.tilemap

var timer: Timer = null
var plants: Dictionary = {}

const PLANT_NODE: PackedScene = preload("res://assets/nodes/farming/plant.tscn")


func _ready() -> void:
	if !is_instance_valid(tilemap):
		printerr("TileMap is NULL.")
		return

	timer = Timer.new()
	timer.name = "GrowthTimer"
	timer.wait_time = 1.0
	timer.timeout.connect(growth)
	self.add_child(timer)


func growth() -> void:
	if plants.is_empty():
		return

	for id in plants:
		var plant: Dictionary = plants[id]

		if plant["dead"] || plant["growed"]:
			continue

		if (
			tilemap.get_cell_source_id(tilemap.Layers.WATERING, tilemap.local_to_map(plant["position"]))
			== tilemap.SourcesAtlas.WATERINGS_FARMLANDS
		):
			plant["watering"] = true

		if !plant["dead"] && !plant["watering"]:
			#* Если культура не погибло, но при этом
			#* не имеет на своей клетке воды,
			#* то культура начинает погибать.
			if plant["mortality"] + 1 < Crops.MORTALITY:
				plant["mortality"] += 1
			else:
				plant["dead"] = true
				#! Здесь будет потом изменение спрайтов погибших растений

			continue

		if plant["rate"] + 1 >= plant["growth"]:
			if plant["current_level"] + 1 >= plant["max_level"]:
				plant["rate"] = 0
				plant["current_level"] = plant["max_level"]
				plant["growed"] = true
				plant["growed"] = true
				plant["mortality"] = 0
				plant["node"].update()
			else:
				plant["rate"] = 0
				plant["current_level"] += 1
				plant["mortality"] = 0
				plant["node"].update()
				plant["watering"] = false
				tilemap.set_cells_terrain_connect(
					tilemap.Layers.WATERING, [tilemap.local_to_map(plant["position"])], 0, -1
				)
		else:
			plant["rate"] += 1


func add_plant(data: Dictionary, pos: Vector2i) -> Node2D:
	var plant: Node2D = PLANT_NODE.instantiate()
	var sprite: Node = plant.get_node("Sprite2D")

	if sprite && sprite is Sprite2D:
		sprite.region_rect.position.x = data["coords"].x
		sprite.region_rect.position.y = data["coords"].y
		sprite.region_rect.size.x = Crops.SIZE.x
		sprite.region_rect.size.y = Crops.SIZE.y

	plant.id = data["id"]
	plant.max_level = data["level"]
	plant.position = tilemap.map_to_local(tilemap.local_to_map(pos))

	var collision: Node = plant.get_node("Area2D")
	if collision && collision is Area2D:
		collision.input_pickable = true
		collision.input_event.connect(
			func(_viewport: Node, event: InputEvent, _index: int) -> void:
				var grid: Node2D = build.buildings["Grid"] if build.buildings.has("Grid") else null
				if (
					(event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed)
					&& (grid && grid.mode == BuildManager.GridModes.DESTROY)
				):
					self.remove_plant(plant)
		)

	self.add_child(plant, true)

	plants[plant.name] = {}

	#* {
	#* 		node			<- Сам узел для манипуляции со спрайтом
	#*		position		<- Позиция на тайловой карте
	#* 		max_level		<- Максимальный уровень роста
	#* 		current_level	<- Текущий уровень роста
	#* 		growth			<- Максимальное время роста для перехода на следующий этап
	#* 		rate			<- Текущее время роста
	#*		mortality		<- Счетчик до флага "погибло"
	#*		dead			<- Флаг "погибло"
	#* 		growed			<- Флаг "созрело"
	#* }

	plants[plant.name]["node"] = plant
	plants[plant.name]["position"] = pos
	plants[plant.name]["max_level"] = data["level"]
	plants[plant.name]["current_level"] = 0
	plants[plant.name]["growth"] = data["growth"]
	plants[plant.name]["rate"] = 0
	plants[plant.name]["mortality"] = 0
	plants[plant.name]["dead"] = false
	plants[plant.name]["growed"] = false
	plants[plant.name]["watering"] = (
		true
		if (
			tilemap.get_cell_source_id(tilemap.Layers.WATERING, tilemap.local_to_map(plant.position))
			== tilemap.SourcesAtlas.WATERINGS_FARMLANDS
		)
		else false
	)

	if timer.is_stopped():
		timer.start()

	return plant


func get_plant_by_coords(coords: Vector2) -> Node2D:
	var node: Node2D = null

	if !plants.is_empty():
		for plant in plants:
			if plants[plant]["position"] == Vector2i(int(coords.x), int(coords.y)):
				node = plants[plant]["node"]

	return node


func remove_plant(node: Node2D) -> void:
	if self.plants.has(node.name):
		SoundManager.play_sound("farming/plant_destroy")
		plants.erase(node.name)
		self.remove_child(node)
		node.queue_free()

		if plants.is_empty():
			timer.stop()
