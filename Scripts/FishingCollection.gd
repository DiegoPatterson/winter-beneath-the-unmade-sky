extends Control

# Grid settings
const GRID_COLUMNS = 4
const CARD_SIZE = Vector2(150, 200)
const CARD_SPACING = 20

@onready var grid_container = $ScrollContainer/GridContainer

func _ready():
	setup_grid()
	populate_fish_collection()

func setup_grid():
	if grid_container:
		grid_container.columns = GRID_COLUMNS

func populate_fish_collection():
	# Clear existing children
	for child in grid_container.get_children():
		child.queue_free()
	
	# Get all fish
	var all_fish = FishingGlobal.get_all_fish()
	
	for fish_id in all_fish:
		var card = create_fish_card(fish_id)
		grid_container.add_child(card)

func create_fish_card(fish_id: String) -> Control:
	var card = Panel.new()
	card.custom_minimum_size = CARD_SIZE
	
	var vbox = VBoxContainer.new()
	card.add_child(vbox)
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 10)
	
	# Check if fish is caught
	var is_caught = FishingGlobal.is_fish_caught(fish_id)
	var fish_data = FishingGlobal.get_fish_data(fish_id)
	
	# Sprite
	var sprite = TextureRect.new()
	sprite.custom_minimum_size = Vector2(120, 120)
	sprite.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	if is_caught and fish_data.has("sprite"):
		# Load the actual fish sprite
		if ResourceLoader.exists(fish_data.sprite):
			sprite.texture = load(fish_data.sprite)
		else:
			# Fallback if sprite doesn't exist
			sprite.texture = create_placeholder_texture(Color.BLUE)
	else:
		# Show silhouette/question mark for uncaught fish
		sprite.texture = create_placeholder_texture(Color.BLACK)
	
	vbox.add_child(sprite)
	
	# Fish name
	var name_label = Label.new()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	if is_caught:
		name_label.text = fish_data.name
	else:
		name_label.text = "???"
	
	vbox.add_child(name_label)
	
	# Zodiac sign
	var zodiac_label = Label.new()
	zodiac_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zodiac_label.add_theme_font_size_override("font_size", 12)
	
	if is_caught:
		zodiac_label.text = fish_data.zodiac
	else:
		zodiac_label.text = "Not Caught"
	
	vbox.add_child(zodiac_label)
	
	# Style the card differently if not caught
	if not is_caught:
		card.modulate = Color(0.3, 0.3, 0.3, 0.8)
	
	return card

func create_placeholder_texture(color: Color) -> ImageTexture:
	var img = Image.create(100, 100, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)

func _on_close_button_pressed():
	queue_free()
