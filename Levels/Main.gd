extends Node2D

# Reference to player
@onready var player = $Player

# Fishing collection scene - updated to match YOUR file structure
var collection_scene = preload("res://Scenes/FishCollection.tscn")
var collection_instance = null

func _ready():
	# Connect any signals if needed
	pass

func _input(event):
	# Open fish collection with C key
	if event.is_action_pressed("ui_text_backspace") or (event is InputEventKey and event.pressed and event.keycode == KEY_C):
		toggle_fish_collection()

func toggle_fish_collection():
	if collection_instance == null:
		# Open collection
		collection_instance = collection_scene.instantiate()
		
		# Add with CanvasLayer so it appears on top
		var canvas_layer = CanvasLayer.new()
		add_child(canvas_layer)
		canvas_layer.add_child(collection_instance)
		
		# Pause game while viewing collection (optional)
		# get_tree().paused = true
		
		# Wait for it to close
		await collection_instance.tree_exited
		canvas_layer.queue_free()
		collection_instance = null
		# get_tree().paused = false
	else:
		# Close collection if already open
		if collection_instance:
			collection_instance.queue_free()
			collection_instance = null
