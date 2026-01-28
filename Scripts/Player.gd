extends AnimatedSprite2D

@onready var animation_player = $AnimationPlayer
@onready var exclamation = $ExclamationMark  # Add this node to your player scene

# Fishing states
enum FishingState {
	IDLE,
	CASTING,
	WAITING_FOR_BITE,
	MINIGAME,
	REELING,
	SHOWING_CATCH
}

var current_state = FishingState.IDLE
# Scene paths
var minigame_scene = preload("res://Scenes/FishingMinigame.tscn")
var fish_reveal_scene = preload("res://Scenes/FishReveal.tscn")
var current_minigame = null
var current_reveal = null

func _ready():
	stop()
	frame = 0
	# Hide exclamation mark initially
	if exclamation:
		exclamation.visible = false
	# Start with idle animation if you have one
	if animation_player.has_animation("idle"):
		animation_player.play("idle")

func _input(event):
	match current_state:
		FishingState.IDLE:
			if event.is_action_pressed("cast"):
				cast_rod()
		
		FishingState.WAITING_FOR_BITE:
			if event.is_action_pressed("cancel"):
				cancel_fishing()

func cast_rod():
	current_state = FishingState.CASTING
	animation_player.play("cast")
	await animation_player.animation_finished
	
	current_state = FishingState.WAITING_FOR_BITE
	if animation_player.has_animation("idle"):
		animation_player.play("idle")
	start_waiting_for_bite()

func start_waiting_for_bite():
	var wait_time = randf_range(2.0, 5.0)
	await get_tree().create_timer(wait_time).timeout
	
	if current_state == FishingState.WAITING_FOR_BITE:
		fish_bite()

func fish_bite():
	print("Fish is biting!")
	
	# Show exclamation mark
	if exclamation:
		exclamation.visible = true
		# Make it bounce or animate
		var tween = create_tween()
		tween.tween_property(exclamation, "scale", Vector2(1.5, 1.5), 0.2)
		tween.tween_property(exclamation, "scale", Vector2(1.0, 1.0), 0.2)
	
	# Wait a moment so player can see the !
	await get_tree().create_timer(0.5).timeout
	
	# Hide exclamation mark
	if exclamation:
		exclamation.visible = false
	
	start_minigame()

func start_minigame():
	current_state = FishingState.MINIGAME
	
	# Instantiate minigame
	current_minigame = minigame_scene.instantiate()
	
	# IMPORTANT: Add as child of a CanvasLayer so it appears on top
	var canvas_layer = CanvasLayer.new()
	get_tree().root.add_child(canvas_layer)
	canvas_layer.add_child(current_minigame)
	
	# Connect to minigame completion signal
	current_minigame.minigame_completed.connect(on_minigame_complete)
	
	# When minigame closes, also remove the canvas layer
	current_minigame.tree_exited.connect(func(): canvas_layer.queue_free())

func on_minigame_complete(success: bool, fish_id: String):
	if current_minigame:
		current_minigame.queue_free()
		current_minigame = null
	
	if success:
		print("Minigame success! Reeling in...")
		reel_in(fish_id)
	else:
		print("Fish got away...")
		return_to_idle()

func reel_in(fish_id: String):
	current_state = FishingState.REELING
	animation_player.play("reel")
	await animation_player.animation_finished
	
	# Add fish to collection
	var is_new = FishingGlobal.catch_fish(fish_id)
	var fish_data = FishingGlobal.get_fish_data(fish_id)
	
	if is_new:
		print("New fish caught: ", fish_data.name)
		print("Constellations unlocked: ", FishingGlobal.constellations_unlocked, "/12")
	else:
		print("Caught: ", fish_data.name)
	
	# Show the fish reveal
	show_fish_reveal(fish_id)

func show_fish_reveal(fish_id: String):
	current_state = FishingState.SHOWING_CATCH
	
	# Create reveal display
	current_reveal = fish_reveal_scene.instantiate()
	
	# IMPORTANT: Set fish_id BEFORE adding to tree (before _ready() is called)
	current_reveal.fish_id = fish_id
	
	# Add to screen with CanvasLayer
	var canvas_layer = CanvasLayer.new()
	get_tree().root.add_child(canvas_layer)
	canvas_layer.add_child(current_reveal)
	
	# Wait for reveal to finish
	await current_reveal.finished
	
	# Clean up
	canvas_layer.queue_free()
	current_reveal = null
	
	# Return to fishing
	return_to_idle()

func cancel_fishing():
	print("Fishing cancelled")
	return_to_idle()

func return_to_idle():
	current_state = FishingState.IDLE
	frame = 0
	if animation_player.has_animation("idle"):
		animation_player.play("idle")
