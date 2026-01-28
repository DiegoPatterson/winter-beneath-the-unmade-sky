extends Control

signal finished

# This variable will be set by the player script before _ready() is called
var fish_id: String = ""

@onready var fish_sprite = $FishSprite
@onready var fish_name_label = $FishNameLabel
@onready var zodiac_label = $ZodiacLabel
@onready var animation_player = $AnimationPlayer

func _ready():
	# Load fish data
	var fish_data = FishingGlobal.get_fish_data(fish_id)
	
	# Set up sprite
	if ResourceLoader.exists(fish_data.sprite):
		fish_sprite.texture = load(fish_data.sprite)
	
	# Set up labels
	fish_name_label.text = fish_data.name
	zodiac_label.text = fish_data.zodiac
	
	# Check if it's a new catch
	var is_new = FishingGlobal.is_fish_caught(fish_id)
	if is_new:
		fish_name_label.text = "NEW! " + fish_data.name
	
	# Play animation
	if animation_player.has_animation("reveal"):
		animation_player.play("reveal")
	else:
		# Simple fade in if no animation
		modulate = Color(1, 1, 1, 0)
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.5)
	
	# Auto-close after a few seconds or wait for input
	await get_tree().create_timer(3.0).timeout
	close()

func _input(event):
	# Allow player to close by pressing any key
	if event.is_pressed():
		close()

func close():
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.3)
	await tween.finished
	finished.emit()
	queue_free()
