extends Node

const SAVE_FILE_PATH: String = "user://saveFile.save"
var data: Dictionary = {
	"inventory": {},
	"structures": {},
	"money": 0
}

signal update_gold

func _ready() -> void:
	load_data()
	migrate_aquariums()
	clear()

func str_to_id(string: String) -> String:
	return string.to_snake_case()



func remove_aquirium(id: String) -> void:
	var aquariums: Dictionary = data["structures"]
	if not aquariums.has(id):
		print("Aquarium ID not found: " + id)
		return
	data["structures"][id] = {}


func get_structures() -> Dictionary:
	var structures: Dictionary = data["structures"]
	return structures.duplicate(true)

func add_structure(pos: Vector2, type: String) -> String:
	var structures: Dictionary = data["structures"]
	var structure_id: String = "structure_%s" % structures.size()
	structures[structure_id] = {
		"x": pos.x,
		"y": pos.y,
		"type": type
	}
	return structure_id

func remove_structure(id: String) -> void:
	var structures: Dictionary = data["structures"]
	if not structures.has(id):
		print("Structure ID not found: " + id)
		return
	data["structures"][id] = {}



func add_fish_to_aquarium(id: String, fish: String) -> void:
	var aquariums: Dictionary = data["structures"]
	if not aquariums.has(id):
		print("Aquarium ID not found: " + id)
		return
	var aquarium: Dictionary = aquariums[id]
	if not aquarium.has("fishes"):
		aquarium["fishes"] = {}
	var fishes: Dictionary = aquarium["fishes"]
	fishes[str_to_id(fish)] = fishes.get(str_to_id(fish), 0) + 1

func remove_fish_from_aquarium(id: String, fish: String) -> void:
	var aquariums: Dictionary = data["structures"]
	if not aquariums.has(id):
		print("Aquarium ID not found: " + id)
		return
	var fishes: Dictionary = data["structures"][id]["fishes"]
	if not fishes.has(str_to_id(fish)):
		print("Fish not found: " + str_to_id(fish))
		return
	fishes[str_to_id(fish)] -= 1
	if fishes[str_to_id(fish)] <= 0:
		fishes.erase(str_to_id(fish))

func get_fishes_in_aquarium(id: String) -> Dictionary:
	var aquariums: Dictionary = data["structures"]
	var aquarium: Dictionary = aquariums.get(id, {})
	var fishes: Dictionary = aquarium.get("fishes", {})
	return fishes.duplicate(true)

func get_aquarium(id: String) -> Dictionary:
	var aquariums: Dictionary = data["structures"]
	var aquarium: Dictionary = aquariums.get(id, {})
	aquarium = aquarium.duplicate(true)
	if not aquarium.has("fishes"):
		aquarium["fishes"] = {}
	return aquarium


func get_inventory() -> Dictionary:
	var inventory: Dictionary = data["inventory"]
	return inventory.duplicate(true)

func add_fish_to_inventory(fish: String) -> void:
	var inventory: Dictionary = data["inventory"]
	inventory[str_to_id(fish)] = inventory.get(str_to_id(fish), 0) + 1

func remove_fish_from_inventory(fish: String) -> void:
	var inventory: Dictionary = data["inventory"]
	if not inventory.has(str_to_id(fish)):
		print("Fish not found: " + str_to_id(fish))
		return
	inventory[str_to_id(fish)] -= 1
	if inventory[str_to_id(fish)] <= 0:
		inventory.erase(str_to_id(fish))



func load_data() -> void:
	var save_file: FileAccess = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if save_file:
		var json: JSON = JSON.new()
		var parse_error: Error = json.parse(save_file.get_as_text())
		if parse_error == OK:
			data = json.get_data()
		save_file.close()
	else:
		print("Missing save file")

func save_data() -> void:
	var save_file: FileAccess = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(data))
		save_file.close()
	else:
		print("Error saving data")

func clear() -> void:
	clear_structure()

func migrate_aquariums() -> void:
	if not data.has("aquariums"):
		return
	var structures: Dictionary = data["structures"]
	var aquariums: Dictionary = data["aquariums"]
	for aquarium: Dictionary in aquariums.values():
		if aquarium.is_empty():
			continue
		var index: int = structures.size()
		while structures.has("structure_%s" % index):
			index += 1
		structures["structure_%s" % index] = aquarium
	data.erase("aquariums")

func clear_structure() -> void:
	var current_id: int = 0
	var new_structures: Dictionary
	var structures: Dictionary = data["structures"]
	for structure: Dictionary in structures.values():
		if structure != {}:
			var structure_id: String = "structure_%s" % current_id
			new_structures[structure_id] = structure 
			current_id += 1
	data["structures"] = new_structures


func get_money() -> int:
	return data["money"]

func add_money(amount: int) -> void:
	data["money"] += amount
	update_gold.emit()
	save_data()

func sub_money(amount: int) -> void:
	data["money"] -= amount
	update_gold.emit()
	save_data()
	
func check_money(amount: int) -> bool:
	return data["money"] >= amount
	
func spend_money(amount: int) -> bool:
	if data["money"] < amount:
		return false
	data["money"] -= amount
	update_gold.emit()
	save_data()
	return true
