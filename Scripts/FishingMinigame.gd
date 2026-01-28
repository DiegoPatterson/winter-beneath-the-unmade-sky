extends Control

signal minigame_completed(success: bool, fish_id: String)

# Game settings
const BAR_HEIGHT = 500.0           # Height of the fishing area
const BAR_WIDTH = 80.0             # Width of the fishing bar
const PLAYER_BAR_HEIGHT = 100.0    # Height of green bar you control
const FISH_SIZE = 30.0             # Size of the fish indicator

# Movement settings
const PLAYER_BAR_SPEED = 400.0     # How fast your bar moves when holding button
const PLAYER_BAR_GRAVITY = 200.0   # How fast bar falls when not holding button
const FISH_SPEED = 150.0           # How fast fish moves
const FISH_CHANGE_INTERVAL = 1.5   # How often fish changes direction (seconds)

# Progress settings
const PROGRESS_GAIN_RATE = 30.0    # Progress per second when fish is in bar
const PROGRESS_LOSS_RATE = 20.0    # Progress lost per second when fish escapes

# Game state
var player_bar_position = 0.0      # Position of your green bar (0 = top, BAR_HEIGHT = bottom)
var player_bar_velocity = 0.0      # Current velocity of player bar
var fish_position = 0.0            # Position of the fish
var fish_target = 0.0              # Where fish wants to go
var fish_velocity = 0.0            # Current fish movement speed
var catch_progress = 0.0           # 0-100, need to reach 100 to catch
var time_since_fish_change = 0.0   # Timer for fish AI
var game_active = true
var fish_id = ""

# UI nodes
@onready var background = $Background
@onready var fishing_bar_bg = $FishingBarBackground
@onready var player_bar = $PlayerBar
@onready var fish_indicator = $FishIndicator
@onready var progress_bar = $ProgressBar
@onready var progress_label = $ProgressLabel
@onready var instruction_label = $InstructionLabel

func _ready():
	# Get random fish for this attempt
	fish_id = FishingGlobal.get_random_fish()
	
	# Initialize positions
	player_bar_position = BAR_HEIGHT / 2
	fish_position = BAR_HEIGHT / 2
	fish_target = randf_range(0, BAR_HEIGHT)
	
	# Set up UI
	setup_ui()

func setup_ui():
	# Position the fishing bar background (right side of screen)
	var screen_size = get_viewport_rect().size
	fishing_bar_bg.position = Vector2(screen_size.x - 150, (screen_size.y - BAR_HEIGHT) / 2)
	fishing_bar_bg.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	
	# Initial positions (will be updated in update_visuals)
	update_visuals()

func _process(delta):
	if not game_active:
		return
	
	# Handle player input - hold to rise, release to fall
	var is_holding = Input.is_action_pressed("ui_accept") or Input.is_action_pressed("cast") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	
	if is_holding:
		# Move bar up when holding
		player_bar_velocity = -PLAYER_BAR_SPEED
	else:
		# Bar falls with gravity when not holding
		player_bar_velocity = PLAYER_BAR_GRAVITY
	
	# Update player bar position
	player_bar_position += player_bar_velocity * delta
	player_bar_position = clamp(player_bar_position, 0, BAR_HEIGHT - PLAYER_BAR_HEIGHT)
	
	# Update fish AI
	update_fish_ai(delta)
	
	# Move fish toward target
	var fish_direction = sign(fish_target - fish_position)
	fish_velocity = fish_direction * FISH_SPEED
	fish_position += fish_velocity * delta
	fish_position = clamp(fish_position, 0, BAR_HEIGHT - FISH_SIZE)
	
	# Check if fish is inside player bar
	var fish_center = fish_position + FISH_SIZE / 2
	var player_bar_top = player_bar_position
	var player_bar_bottom = player_bar_position + PLAYER_BAR_HEIGHT
	
	var fish_in_bar = fish_center >= player_bar_top and fish_center <= player_bar_bottom
	
	if fish_in_bar:
		# Gain progress when fish is caught
		catch_progress += PROGRESS_GAIN_RATE * delta
		catch_progress = min(catch_progress, 100.0)
		# Make player bar green when catching
		player_bar.color = Color(0.2, 0.8, 0.2, 0.9)  # Bright green
	else:
		# Lose progress when fish escapes
		catch_progress -= PROGRESS_LOSS_RATE * delta
		catch_progress = max(catch_progress, 0.0)
		# Make player bar normal when not catching
		player_bar.color = Color(0.4, 0.7, 0.4, 0.8)  # Dim green
	
	# Update visuals
	update_visuals()
	
	# Check win/lose conditions
	if catch_progress >= 100.0:
		win_game()
	elif catch_progress <= 0.0 and time_since_fish_change > 2.0:
		# Only lose after a couple seconds to give player a chance
		pass  # Don't auto-lose, let them try to catch up

func update_fish_ai(delta):
	# Change fish target periodically
	time_since_fish_change += delta
	
	if time_since_fish_change >= FISH_CHANGE_INTERVAL:
		time_since_fish_change = 0.0
		
		# Pick a new random target for the fish
		# Sometimes target the opposite of where player bar is (to make it harder)
		if randf() > 0.3:
			# Random position
			fish_target = randf_range(0, BAR_HEIGHT - FISH_SIZE)
		else:
			# Try to escape from player bar
			if player_bar_position < BAR_HEIGHT / 2:
				fish_target = randf_range(BAR_HEIGHT * 0.6, BAR_HEIGHT - FISH_SIZE)
			else:
				fish_target = randf_range(0, BAR_HEIGHT * 0.4)

func update_visuals():
	var screen_size = get_viewport_rect().size
	var bar_x = screen_size.x - 150
	var bar_y = (screen_size.y - BAR_HEIGHT) / 2
	
	# Update player bar position
	if player_bar:
		player_bar.position = Vector2(bar_x, bar_y + player_bar_position)
		player_bar.size = Vector2(BAR_WIDTH, PLAYER_BAR_HEIGHT)
	
	# Update fish indicator position
	if fish_indicator:
		fish_indicator.position = Vector2(bar_x + BAR_WIDTH / 2 - FISH_SIZE / 2, bar_y + fish_position)
		fish_indicator.size = Vector2(FISH_SIZE, FISH_SIZE)
	
	# Update progress bar
	if progress_bar:
		progress_bar.value = catch_progress
	
	if progress_label:
		progress_label.text = "%d%%" % int(catch_progress)

func win_game():
	game_active = false
	print("Fish caught!")
	await get_tree().create_timer(0.5).timeout
	minigame_completed.emit(true, fish_id)

func lose_game():
	game_active = false
	print("Fish escaped!")
	await get_tree().create_timer(0.5).timeout
	minigame_completed.emit(false, fish_id)
