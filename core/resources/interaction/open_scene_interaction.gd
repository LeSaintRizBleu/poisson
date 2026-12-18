class_name OpenSceneInteraction extends StructureInteraction

@export_file("*.tscn") var scene_url: String

func interact(instance: StructureInstance) -> void:
	Context.tank_id = instance.id
	Context.type = instance.type
	instance.get_tree().change_scene_to_file(scene_url)
