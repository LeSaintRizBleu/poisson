extends MarginContainer
class_name AreaButton

@onready var label: Label = $VBoxContainer/Label
@onready var sprite: TextureRect = $VBoxContainer/TextureRect
@onready var button: Button = $VBoxContainer/Button

var catch_popup: PackedScene = preload("res://core/ui/popup/CatchPopUp.tscn")

var area: Area

func _ready() -> void:
	label.text = area.get_label()
	button.disabled = area.is_empty()

func _on_button_pressed() -> void:
	var fish: FishInfo = area.get_random_fish()
	var instance: CatchPopUp = catch_popup.instantiate()
	instance.fish_info = fish
	instance.rarity = area.rarity
	add_child(instance)
