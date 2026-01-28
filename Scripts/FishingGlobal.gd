extends Node

# Fish data structure - Using YOUR exact sprite paths!
const FISH_DATA = {
	"aries": {"name": "Aries Ram Fish", "zodiac": "Aries", "sprite": "res://Sprites/Player/Fish/AriesSprite.png"},
	"taurus": {"name": "Taurus Bull Fish", "zodiac": "Taurus", "sprite": "res://Sprites/Player/Fish/TaurusSprite.png"},
	"gemini": {"name": "Gemini Twin Fish", "zodiac": "Gemini", "sprite": "res://Sprites/Player/Fish/GeminiSprite.png"},
	"cancer": {"name": "Cancer Crab Fish", "zodiac": "Cancer", "sprite": "res://Sprites/Player/Fish/CancerSprite.png"},
	"leo": {"name": "Leo Lion Fish", "zodiac": "Leo", "sprite": "res://Sprites/Player/Fish/LeoSprite.png"},
	"virgo": {"name": "Virgo Maiden Fish", "zodiac": "Virgo", "sprite": "res://Sprites/Player/Fish/VirgoSprite.png"},
	"libra": {"name": "Libra Scale Fish", "zodiac": "Libra", "sprite": "res://Sprites/Player/Fish/LibraSprite.png"},
	"scorpio": {"name": "Scorpio Scorpion Fish", "zodiac": "Scorpio", "sprite": "res://Sprites/Player/Fish/ScorpioSprite.png"},
	"sagittarius": {"name": "Sagittarius Archer Fish", "zodiac": "Sagittarius", "sprite": "res://Sprites/Player/Fish/SagittariusSprite.png"},
	"capricorn": {"name": "Capricorn Goat Fish", "zodiac": "Capricorn", "sprite": "res://Sprites/Player/Fish/CapricornSprite.png"},
	"aquarius": {"name": "Aquarius Water Fish", "zodiac": "Aquarius", "sprite": "res://Sprites/Player/Fish/AquariusSprite.png"},
	"pisces": {"name": "Pisces Fish", "zodiac": "Pisces", "sprite": "res://Sprites/Player/Fish/PiscesSprite.png"}
}

# Track which fish have been caught
var caught_fish = []

# Constellation progress (0-12)
var constellations_unlocked = 0

func _ready():
	load_game()

func catch_fish(fish_id: String):
	if fish_id not in caught_fish:
		caught_fish.append(fish_id)
		constellations_unlocked = caught_fish.size()
		save_game()
		return true  # New fish!
	return false  # Already caught

func get_random_fish() -> String:
	var fish_keys = FISH_DATA.keys()
	return fish_keys[randi() % fish_keys.size()]

func is_fish_caught(fish_id: String) -> bool:
	return fish_id in caught_fish

func get_fish_data(fish_id: String) -> Dictionary:
	return FISH_DATA.get(fish_id, {})

func get_all_fish() -> Array:
	return FISH_DATA.keys()

func reset_progress():
	caught_fish.clear()
	constellations_unlocked = 0
	save_game()

func save_game():
	var save_file = FileAccess.open("user://fishing_save.dat", FileAccess.WRITE)
	if save_file:
		save_file.store_var(caught_fish)
		save_file.close()

func load_game():
	if FileAccess.file_exists("user://fishing_save.dat"):
		var save_file = FileAccess.open("user://fishing_save.dat", FileAccess.READ)
		if save_file:
			caught_fish = save_file.get_var()
			constellations_unlocked = caught_fish.size()
			save_file.close()
