extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const TARGET_SCENE: PackedScene = preload("res://scenes/target_dummy.tscn")
const LOOT_SCENE: PackedScene = preload("res://scenes/loot_drop.tscn")
const GATHERING_SCENE: PackedScene = preload("res://scenes/gathering_spot.tscn")
const WORLD_FIRE_SCRIPT: Script = preload("res://scripts/world_fire.gd")
const BANK_CHEST_SCENE: PackedScene = preload("res://scenes/bank_chest.tscn")
const MERCHANT_SCENE: PackedScene = preload("res://scenes/merchant_view.tscn")
const INVENTORY_SLOT_SCRIPT: Script = preload("res://scripts/inventory_slot.gd")
const ALCHEMY_WINDOW := preload("res://scripts/ui/alchemy_window.gd")
const DEATH_PROTECTION_WINDOW_SCRIPT: Script = preload("res://scripts/death_protection_window.gd")
const SPELL_SLOT_SCRIPT: Script = preload("res://scripts/spell_slot.gd")
const CLOSE_WINDOW_ICON: Texture2D = preload("res://assets/icons/navigation/close_window.png")
const DEATH_PROTECTION_ICON: Texture2D = preload("res://assets/icons/prayers/protection.png")
const RAY_LENGTH: float = 1000.0
const GROUND_COLLISION_MASK: int = 1
const UPPER_COLLISION_MASK: int = 2
const CONNECTOR_COLLISION_MASK: int = 4
const TARGET_COLLISION_MASK: int = 8
const LOOT_COLLISION_MASK: int = 16
const GATHERING_COLLISION_MASK: int = 32
const BANK_COLLISION_MASK: int = 64
const MERCHANT_COLLISION_MASK: int = 128
const ALL_WORLD_COLLISION_MASK: int = 7
const HUD_MINIMUM_SCALE: float = 0.75
const MENU_HUD_MINIMUM_SCALE: float = 0.55
const HUD_MAXIMUM_SCALE: float = 1.5
const HUD_HANDLE_HEIGHT: float = 28.0
const HUD_RESIZE_HANDLE_SIZE: float = 30.0
const MENU_TAB_BAR_GAP: float = 10.0
const INVENTORY_TOTAL_SLOTS: int = 28
const INVENTORY_PAGE_SIZE: int = INVENTORY_TOTAL_SLOTS
const MENU_HUD_BASE_SIZE: Vector2 = Vector2(520.0, 500.0)
const GAME_MESSAGE_LIMIT: int = 100
const ACTION_PULSE_SECONDS: float = 0.6
const GATHERING_PROGRESS_RESULTS: Dictionary = {
	"": true,
	"approaching": true,
	"balancing": true,
	"praying": true,
	"fishing": true,
	"fishing_unsuccessful": true,
	"cooking": true,
	"mining": true,
	"mining_unsuccessful": true,
	"woodcutting": true,
	"woodcutting_unsuccessful": true,
	"smelting": true,
	"forging": true,
}
const CONTEXT_LOOT_RADIUS_PIXELS: float = 42.0
const CONTEXT_LOOT_ITEM_LIMIT: int = 8
const TEST_SUPPLY_CHEST_PREFIX: String = "test_"
const UNCUT_GEMS: Dictionary = {
	"uncut_sapphire": "Sapphire", "uncut_emerald": "Emerald",
	"uncut_ruby": "Ruby", "uncut_diamond": "Diamond",
	"uncut_opal": "Opal", "uncut_topaz": "Topaz",
	"uncut_aquamarine": "Aquamarine",
	"uncut_amethyst": "Amethyst", "uncut_onyx": "Onyx",
}
const FIREMAKING_LOGS: Dictionary = {
	"normal_logs": true, "oak_logs": true, "willow_logs": true,
	"maple_logs": true, "yew_logs": true,
}
const ITEM_DISPLAY_NAMES: Dictionary = IconCatalog.ITEM_DISPLAY_NAMES
const CRAFTING_RECIPES: Dictionary = {
	"fishing": [
		{"id": "raw_minnow", "name": "Minnow", "level": 1, "inputs": "Pond"},
		{"id": "raw_trout", "name": "Trout", "level": 2, "inputs": "Pond"},
		{"id": "raw_salmon", "name": "Salmon", "level": 3, "inputs": "Pond"},
		{"id": "raw_tuna", "name": "Tuna", "level": 4, "inputs": "Pond"},
		{"id": "raw_lobster", "name": "Lobster", "level": 5, "inputs": "Pond"},
	],
	"prayer_altar": [
		{"id": "restore_prayer", "name": "Restore Prayer", "level": 1, "inputs": "Restore all prayer points"},
		{"id": "sacrifice_bones", "name": "Sacrifice All Bones", "level": 1, "inputs": "1 bone every 600 ms • 10 Prayer XP each"},
		{"id": "adopt_common_litany", "name": "Adopt Common Litany", "level": 1, "inputs": "Swap prayer set", "altar_recipe": "adopt_common_litany"},
		{"id": "adopt_war_covenant", "name": "Adopt War Covenant", "level": 1, "inputs": "Swap prayer set", "altar_recipe": "adopt_war_covenant"},
	],
}

const PLACEHOLDER_SKILLS: Array = [
	{"name": "Attack", "level": 1},
	{"name": "Magic", "level": 1},
	{"name": "Range", "level": 1},
	{"name": "Defence", "level": 1},
	{"name": "Strength", "level": 1},
	{"name": "Prayer", "level": 1},
	{"name": "Vitality", "level": 1},
	{"name": "Agility", "level": 1},
	{"name": "Mining", "level": 1},
	{"name": "Smithing", "level": 1},
	{"name": "Crafting", "level": 1},
	{"name": "Woodcutting", "level": 1},
	{"name": "Runecrafting", "level": 1},
	{"name": "Herblore", "level": 1},
	{"name": "Fletching", "level": 1},
	{"name": "Fishing", "level": 1},
	{"name": "Cooking", "level": 1},
	{"name": "Farming", "level": 1},
	{"name": "Thieving", "level": 1},
	{"name": "Construction", "level": 1},
]
const ACTIVE_SKILL_IDS: Dictionary = {
	"Attack": "attack",
	"Strength": "strength",
	"Defence": "defence",
	"Range": "range",
	"Magic": "magic",
	"Agility": "agility",
	"Fishing": "fishing",
	"Cooking": "cooking",
	"Mining": "mining",
	"Smithing": "smithing",
	"Woodcutting": "woodcutting",
	"Herblore": "herblore",
	"Fletching": "fletching",
	"Prayer": "prayer",
	"Runecrafting": "runecrafting",
	"Vitality": "vitality",
}
const ACTIVE_SKILL_NAMES: Dictionary = {
	"attack": "Attack",
	"strength": "Strength",
	"defence": "Defence",
	"range": "Range",
	"magic": "Magic",
	"agility": "Agility",
	"fishing": "Fishing",
	"cooking": "Cooking",
	"mining": "Mining",
	"smithing": "Smithing",
	"woodcutting": "Woodcutting",
	"herblore": "Herblore",
	"fletching": "Fletching",
	"prayer": "Prayer",
	"runecrafting": "Runecrafting",
	"vitality": "Vitality",
}
const HUD_TAB_HOTKEYS: Dictionary = {
	"Styles": 1,
	"Skills": 2,
	"Inventory": 3,
	"Equipment": 4,
	"Magic": 5,
	"Prayer": 6,
}

const SWORD_ICON: Texture2D = IconCatalog.SWORD
const BOW_ICON: Texture2D = IconCatalog.BOW
const MACE_ICON: Texture2D = IconCatalog.MACE
const BATTLE_AXE_ICON: Texture2D = IconCatalog.BATTLE_AXE
const STAFF_ICON: Texture2D = IconCatalog.STAFF
const EMPTY_SLOT_ICON: Texture2D = IconCatalog.EMPTY_SLOT
const TAB_STYLES_ICON: Texture2D = IconCatalog.TAB_STYLES
const TAB_INVENTORY_ICON: Texture2D = IconCatalog.TAB_INVENTORY
const TAB_SKILLS_ICON: Texture2D = IconCatalog.TAB_SKILLS
const TAB_EQUIPMENT_ICON: Texture2D = IconCatalog.TAB_EQUIPMENT
const TAB_MAGIC_ICON: Texture2D = IconCatalog.TAB_MAGIC
const TAB_PRAYER_ICON: Texture2D = IconCatalog.TAB_PRAYER
const TAB_SETTINGS_ICON: Texture2D = IconCatalog.TAB_SETTINGS
const TAB_ACCOUNT_ICON: Texture2D = IconCatalog.TAB_ACCOUNT


const COMBAT_STYLES: Dictionary = {
	"unarmed": [
		{"id": "crush", "name": "Punch", "training": "Attack"},
		{"id": "heavy_crush", "name": "Heavy Punch", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"iron_sword": [
		{"id": "stab", "name": "Stab", "training": "Attack"},
		{"id": "slash", "name": "Slash", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"bronze_sword": [
		{"id": "stab", "name": "Stab", "training": "Attack"},
		{"id": "slash", "name": "Slash", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"steel_sword": [
		{"id": "stab", "name": "Stab", "training": "Attack"},
		{"id": "slash", "name": "Slash", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"mithril_sword": [
		{"id": "stab", "name": "Stab", "training": "Attack"},
		{"id": "slash", "name": "Slash", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"adamantite_sword": [
		{"id": "stab", "name": "Stab", "training": "Attack"},
		{"id": "slash", "name": "Slash", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"bronze_dagger": [
		{"id": "stab", "name": "Quick Stab", "training": "Attack"},
		{"id": "heavy_stab", "name": "Forceful Stab", "training": "Strength"},
		{"id": "defensive", "name": "Defensive Stab", "training": "Defence"},
	],
	"mace": [
		{"id": "crush", "name": "Crush", "training": "Attack"},
		{"id": "heavy_crush", "name": "Heavy Crush", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"battle_axe": [
		{"id": "slash", "name": "Measured Slash", "training": "Attack"},
		{"id": "heavy_crush", "name": "Heavy Crush", "training": "Strength"},
		{"id": "defensive", "name": "Defensive", "training": "Defence"},
	],
	"spear": [
		{"id": "stab", "name": "Stab", "training": "Attack"},
		{"id": "heavy_stab", "name": "Forceful Stab", "training": "Strength"},
		{"id": "defensive", "name": "Defensive Stab", "training": "Defence"},
	],
	"halberd": [
		{"id": "slash", "name": "Cleave", "training": "Strength"},
		{"id": "stab", "name": "Thrust", "training": "Attack"},
		{"id": "defensive", "name": "Defensive Cleave", "training": "Defence"},
	],
	"shortbow": [
		{"id": "rapid", "name": "Rapid", "training": "Range"},
		{"id": "accurate", "name": "Accurate", "training": "Range"},
		{"id": "long_range", "name": "Long Range", "training": "Range"},
	],
	"one_handed_crossbow": [
		{"id": "rapid", "name": "Rapid", "training": "Range"},
		{"id": "accurate", "name": "Accurate", "training": "Range"},
		{"id": "long_range", "name": "Long Range", "training": "Range"},
	],
	"mages_staff": [
		{"id": "rapid", "name": "Rapid", "training": "Magic"},
		{"id": "accurate", "name": "Accurate", "training": "Magic"},
		{"id": "long_range", "name": "Long Range", "training": "Magic"},
	],
	"apprentice_wand": [
		{"id": "rapid", "name": "Rapid", "training": "Magic"},
		{"id": "accurate", "name": "Accurate", "training": "Magic"},
		{"id": "long_range", "name": "Long Range", "training": "Magic"},
	],
	"moonspun_wand": [
		{"id": "rapid", "name": "Rapid", "training": "Magic"},
		{"id": "accurate", "name": "Accurate", "training": "Magic"},
		{"id": "long_range", "name": "Long Range", "training": "Magic"},
	],
	"enchanted_staff": [
		{"id": "rapid", "name": "Rapid", "training": "Magic"},
		{"id": "accurate", "name": "Accurate", "training": "Magic"},
		{"id": "long_range", "name": "Long Range", "training": "Magic"},
	],
	"stardew_staff": [
		{"id": "rapid", "name": "Rapid", "training": "Magic"},
		{"id": "accurate", "name": "Accurate", "training": "Magic"},
		{"id": "long_range", "name": "Long Range", "training": "Magic"},
	],
}
const EQUIPMENT_ICONS: Dictionary = IconCatalog.WEAPONS
const ARMOUR_SLOTS: Dictionary = {
	"bronze_helm": "head",
	"bronze_platebody": "body",
	"iron_dirk": "left_hand", "hide_buckler": "left_hand", "silver_focus": "left_hand",
	"bronze_shield": "left_hand", "bronze_legs": "legs", "bronze_gloves": "hands", "bronze_boots": "feet",
	"iron_helm": "head",
	"iron_platebody": "body",
	"iron_shield": "left_hand", "iron_legs": "legs", "iron_gloves": "hands", "iron_boots": "feet",
	"steel_helm": "head",
	"steel_platebody": "body",
	"steel_shield": "left_hand", "steel_legs": "legs", "steel_gloves": "hands", "steel_boots": "feet",
	"mithril_helm": "head",
	"mithril_platebody": "body",
	"mithril_shield": "left_hand", "mithril_legs": "legs", "mithril_gloves": "hands", "mithril_boots": "feet",
	"adamantite_helm": "head",
	"adamantite_platebody": "body",
	"adamantite_shield": "left_hand", "adamantite_legs": "legs", "adamantite_gloves": "hands", "adamantite_boots": "feet",
	"training_helm": "head",
	"training_plate": "body",
	"swift_helm": "head",
	"swift_body": "body",
	"swift_boots": "feet",
	"apprentice_hood": "head", "apprentice_robe_top": "body", "apprentice_gloves": "hands", "apprentice_bottoms": "legs", "apprentice_boots": "feet",
	"mages_hood": "head", "mages_robe_top": "body", "mages_gloves": "hands", "mages_bottoms": "legs", "mages_boots": "feet",
	"moonspun_hood": "head", "moonspun_robe_top": "body", "moonspun_gloves": "hands", "moonspun_bottoms": "legs", "moonspun_boots": "feet",
	"enchanted_hood": "head", "enchanted_robe_top": "body", "enchanted_gloves": "hands", "enchanted_bottoms": "legs", "enchanted_boots": "feet",
	"stardew_hood": "head", "stardew_robe_top": "body", "stardew_gloves": "hands", "stardew_bottoms": "legs", "stardew_boots": "feet",
	"novice_ranger_hood": "head", "novice_ranger_body": "body", "novice_ranger_gloves": "hands", "novice_ranger_legs": "legs", "novice_ranger_boots": "feet",
	"scout_hood": "head", "scout_body": "body", "scout_gloves": "hands", "scout_legs": "legs", "scout_boots": "feet",
	"tracker_hood": "head", "tracker_body": "body", "tracker_gloves": "hands", "tracker_legs": "legs", "tracker_boots": "feet",
	"hunter_hood": "head", "hunter_body": "body", "hunter_gloves": "hands", "hunter_legs": "legs", "hunter_boots": "feet",
	"marksman_hood": "head", "marksman_body": "body", "marksman_gloves": "hands", "marksman_legs": "legs", "marksman_boots": "feet",
	"vanguard_cape": "cape", "wayfarer_cape": "cape", "arcanist_cape": "cape",
	"ruby_amulet": "neck",
	"emerald_amulet": "neck",
	"sapphire_amulet": "neck",
	"amulet_of_fury": "neck",
	"diamond_amulet": "neck",
	"ruby_ring": "ring", "emerald_ring": "ring",
	"sapphire_ring": "ring", "diamond_ring": "ring",
	"ring_of_might": "ring", "ring_of_marksmanship": "ring", "ring_of_sorcery": "ring",
	"tyrants_ring": "ring",
	"ranged_tyrants_ring": "ring", "mage_tyrants_ring": "ring",
}
const REINFORCEMENT_TIERS: Dictionary = {
	"bronze": {"bar": "bronze_bar", "bar_name": "Bronze Bars", "level": 2, "items": ["bronze_dagger", "bronze_sword", "bronze_helm", "bronze_platebody", "bronze_shield", "bronze_legs", "bronze_gloves", "bronze_boots"]},
	"iron": {"bar": "iron_bar", "bar_name": "Iron Bars", "level": 5, "items": ["iron_dagger", "iron_sword", "iron_helm", "iron_platebody", "iron_shield", "iron_legs", "iron_gloves", "iron_boots"]},
	"steel": {"bar": "steel_bar", "bar_name": "Steel Bars", "level": 7, "items": ["steel_dagger", "steel_helm", "steel_platebody", "steel_shield", "steel_legs", "steel_gloves", "steel_boots"]},
	"mithril": {"bar": "mithril_bar", "bar_name": "Mithril Bars", "level": 8, "items": ["mithril_dagger", "mithril_sword", "mithril_helm", "mithril_platebody", "mithril_shield", "mithril_legs", "mithril_gloves", "mithril_boots"]},
	"adamantite": {"bar": "adamantite_bar", "bar_name": "Adamantite Bars", "level": 11, "items": ["adamantite_dagger", "adamantite_helm", "adamantite_platebody", "adamantite_shield", "adamantite_legs", "adamantite_gloves", "adamantite_boots"]},
}
const MAXIMUM_REINFORCEMENT: int = 5
const AMMUNITION_ITEMS: Dictionary = {
	"bronze_arrow": true, "iron_arrow": true, "steel_arrow": true,
	"mithril_arrow": true, "adamantite_arrow": true,
	"bronze_bolt": true, "iron_bolt": true, "steel_bolt": true,
	"mithril_bolt": true, "adamantite_bolt": true,
}
const RUNE_ITEMS: Dictionary = {
	"air_rune": true, "water_rune": true, "earth_rune": true,
	"fire_rune": true, "holy_rune": true, "shadow_rune": true,
	"focus_rune": true, "wrath_rune": true, "hex_rune": true,
	"nature_rune": true, "aether_rune": true, "spirit_rune": true,
	"vital_rune": true,
}
const EQUIPMENT_REQUIREMENTS: Dictionary = {
	"iron_dirk": "Attack level 5",
	"bronze_dagger": "Attack level 1", "iron_dagger": "Attack level 5", "steel_dagger": "Attack level 10", "mithril_dagger": "Attack level 15", "adamantite_dagger": "Attack level 20",
	"bronze_sword": "Attack level 1", "iron_sword": "Attack level 5",
	"steel_sword": "Attack level 10",
	"mithril_sword": "Attack level 15",
	"adamantite_sword": "Attack level 20",
	"mace": "Attack level 5",
	"battle_axe": "Attack level 10",
	"shortbow": "Range level 1", "oak_shortbow": "Range level 5", "willow_shortbow": "Range level 10",
	"maple_shortbow": "Range level 15", "yew_shortbow": "Range level 20",
	"apprentice_wand": "Magic level 1", "mages_staff": "Magic level 5", "moonspun_wand": "Magic level 10",
	"enchanted_staff": "Magic level 15", "stardew_staff": "Magic level 20",
	"bronze_helm": "Defence level 1", "bronze_platebody": "Defence level 1",
	"bronze_shield": "Defence level 1", "bronze_legs": "Defence level 1", "bronze_gloves": "Defence level 1", "bronze_boots": "Defence level 1",
	"iron_helm": "Defence level 5",
	"iron_platebody": "Defence level 5",
	"iron_shield": "Defence level 5", "iron_legs": "Defence level 5", "iron_gloves": "Defence level 5", "iron_boots": "Defence level 5",
	"steel_helm": "Defence level 10", "steel_platebody": "Defence level 10",
	"steel_shield": "Defence level 10", "steel_legs": "Defence level 10", "steel_gloves": "Defence level 10", "steel_boots": "Defence level 10",
	"mithril_helm": "Defence level 15",
	"mithril_platebody": "Defence level 15",
	"mithril_shield": "Defence level 15", "mithril_legs": "Defence level 15", "mithril_gloves": "Defence level 15", "mithril_boots": "Defence level 15",
	"adamantite_helm": "Defence level 20", "adamantite_platebody": "Defence level 20",
	"adamantite_shield": "Defence level 20", "adamantite_legs": "Defence level 20", "adamantite_gloves": "Defence level 20", "adamantite_boots": "Defence level 20",
	"bronze_arrow": "Range level 1", "bronze_bolt": "Range level 1",
	"iron_arrow": "Range level 5", "iron_bolt": "Range level 5",
	"steel_arrow": "Range level 10", "steel_bolt": "Range level 10",
	"mithril_arrow": "Range level 15", "mithril_bolt": "Range level 15",
	"adamantite_arrow": "Range level 20", "adamantite_bolt": "Range level 20",
	"bronze_pickaxe": "Mining level 1", "iron_pickaxe": "Mining level 5", "steel_pickaxe": "Mining level 10", "mithril_pickaxe": "Mining level 15",
	"bronze_axe": "Woodcutting level 1", "iron_axe": "Woodcutting level 5", "steel_axe": "Woodcutting level 10", "mithril_axe": "Woodcutting level 15",
	"swift_helm": "Defence level 5",
	"swift_body": "Defence level 5",
	"swift_boots": "Defence level 5",
	"mages_hood": "Magic level 5", "mages_robe_top": "Magic level 5", "mages_gloves": "Magic level 5", "mages_bottoms": "Magic level 5", "mages_boots": "Magic level 5",
	"moonspun_hood": "Magic level 10", "moonspun_robe_top": "Magic level 10", "moonspun_gloves": "Magic level 10", "moonspun_bottoms": "Magic level 10", "moonspun_boots": "Magic level 10",
	"enchanted_hood": "Magic level 15", "enchanted_robe_top": "Magic level 15", "enchanted_gloves": "Magic level 15", "enchanted_bottoms": "Magic level 15", "enchanted_boots": "Magic level 15",
	"stardew_hood": "Magic level 20", "stardew_robe_top": "Magic level 20", "stardew_gloves": "Magic level 20", "stardew_bottoms": "Magic level 20", "stardew_boots": "Magic level 20",
}
const CONSUMABLE_ITEMS: Dictionary = {
	"greater_melee_potion": {"boost": "Attack, Strength, and Defence: +7 + 15% of base level for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
	"greater_ranging_potion": {"boost": "Range: +7 + 15% of base level for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
	"greater_magic_potion": {"boost": "Magic: +7 + 15% of base level for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
	"mending_draught": {"effect": "Restores 1% of maximum HP every 6 seconds for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
	"surefoot_tonic": {"effect": "Halves the movement penalty of your current Slow for its remaining duration", "stack_limit": 5, "cooldown_group": "potion"},
	"gatherers_tonic": {"effect": "+5 percentage points to gathering success for 3 minutes, up to the resource cap", "stack_limit": 5, "cooldown_group": "potion"},
	"cooked_minnow": {"healing": 8, "stack_limit": 5, "cooldown_group": "food"},
	"cooked_trout": {"healing": 12, "stack_limit": 5, "cooldown_group": "food"},
	"cooked_salmon": {"healing": 16, "stack_limit": 5, "cooldown_group": "food"},
	"cooked_tuna": {"healing": 20, "stack_limit": 5, "cooldown_group": "food"},
	"cooked_lobster": {"healing": 25, "stack_limit": 5, "cooldown_group": "food"},
	"prayer_potion": {"prayer_restore": 25, "stack_limit": 5, "cooldown_group": "potion"},
	"minor_healing_potion": {"healing": 15, "stack_limit": 5, "cooldown_group": "potion"},
	"murky_brew": {"healing": 5, "stack_limit": 5, "cooldown_group": "potion"},
	"melee_potion": {"boost": "Attack, Strength, and Defence: +4 + 10% of base level for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
	"ranging_potion": {"boost": "Range: +4 + 10% of base level for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
	"magic_potion": {"boost": "Magic: +4 + 10% of base level for 5 minutes", "stack_limit": 5, "cooldown_group": "potion"},
}
const BREWING_INGREDIENTS: Dictionary = {
	"bloodfern": {"name": "Bloodfern", "role": "Herb"},
	"swiftleaf": {"name": "Swiftleaf", "role": "Herb"},
	"stormsage": {"name": "Stormsage", "role": "Herb"},
	"vial_of_water": {"name": "Vial of Water", "role": "Base"},
	"dawnpetal": {"name": "Dawnpetal", "role": "Herb"},
	"nightbloom": {"name": "Nightbloom", "role": "Herb"},
	"sacred_dust": {"name": "Sacred Dust", "role": "Secondary"},
	"fish_oil": {"name": "Fish Oil", "role": "Secondary"},
}
const KNOWN_BREWS: Dictionary = {
	"bloodfern+sacred_dust+vial_of_water": "Greater Melee Potion",
	"fish_oil+swiftleaf+vial_of_water": "Greater Ranging Potion",
	"sacred_dust+stormsage+vial_of_water": "Greater Magic Potion",
	"dawnpetal+vial_of_water": "Minor Healing Potion",
	"dawnpetal+sacred_dust+vial_of_water": "Prayer Potion",
	"nightbloom+sacred_dust+vial_of_water": "Melee Potion",
	"dawnpetal+fish_oil+vial_of_water": "Ranging Potion",
	"nightbloom+vial_of_water": "Magic Potion",
}
const ITEM_ICONS: Dictionary = IconCatalog.ITEMS
const EQUIPMENT_SLOT_ICONS: Dictionary = IconCatalog.EQUIPMENT_SLOTS
const SKILL_ICONS: Dictionary = IconCatalog.SKILLS

@onready var camera_rig: GuidedCamera = $CameraRig
@onready var camera: Camera3D = $CameraRig/Yaw/Pitch/Camera3D
@onready var ground: PrototypeTerrain = $Ground
@onready var network: NetworkClient = $NetworkClient
@onready var account_api: AccountAPIClient = $AccountAPIClient
@onready var sound_effects: SoundEffects = $SoundEffects
@onready var smithing_window: Window = $SmithingWindow
@onready var smelting_window: Window = $SmeltingWindow
@onready var cooking_window: Window = $CookingWindow
@onready var brewing_window: Window = $BrewingWindow
@onready var fletching_window: Window = $FletchingWindow
@onready var players: Node3D = $Players
@onready var targets: Node3D = $Targets
@onready var drops: Node3D = $Drops
@onready var fires: Node3D = $Fires
@onready var gathering_spots: Node3D = $GatheringSpots
@onready var bank_chests: Node3D = $BankChests
@onready var merchants: Node3D = $Merchants
@onready var merchant_window: MerchantWindow = $MerchantWindow
@onready var account_window: AccountWindow = $AccountWindow
@onready var auth_gate: AuthGate = $UI/AuthGate
@onready var status_label: Label = $UI/Margin/Status
@onready var diagnostics_label: Label = $UI/DiagnosticsMargin/Diagnostics
@onready var xp_tracker_hud: XPTracker = $UI/XPTrackerHUD
@onready var minimap_hud: Control = $UI/MinimapHUD
@onready var hud_edit_hint: Label = $UI/HudEditHint
@onready var chat_hud: PanelContainer = $UI/ChatHUD
@onready var game_message_log: RichTextLabel = $UI/ChatHUD/Margin/VBox/Messages
@onready var game_chat_tab: Button = $UI/ChatHUD/Margin/VBox/Channels/Game
@onready var local_chat_tab: Button = $UI/ChatHUD/Margin/VBox/Channels/Local
@onready var chat_input: LineEdit = $UI/ChatHUD/Margin/VBox/InputRow/ChatInput
@onready var chat_send_button: Button = $UI/ChatHUD/Margin/VBox/InputRow/Send
@onready var player_vitals_hud: PanelContainer = $UI/PlayerVitalsHUD
@onready var combat_boost_hud: PanelContainer = $UI/CombatBoostHUD
@onready var combat_boost_row: HBoxContainer = $UI/CombatBoostHUD/Margin/Boosts
@onready var player_details_hud: PanelContainer = $UI/PlayerDetailsHUD
@onready var combat_hud: PanelContainer = $UI/CombatHUD
@onready var inventory_hud: PanelContainer = $UI/InventoryHUD
@onready var skills_hud: PanelContainer = $UI/SkillsHUD
@onready var equipment_hud: PanelContainer = $UI/EquipmentHUD
@onready var magic_hud: PanelContainer = $UI/MagicHUD
@onready var prayer_hud: PanelContainer = $UI/PrayerHUD
@onready var styles_hud: PanelContainer = $UI/StylesHUD
@onready var settings_hud: PanelContainer = $UI/SettingsHUD
@onready var inventory_settings_button: Button = $UI/InventoryHUD/Margin/VBox/UtilityTabs/Margin/Row/Settings
@onready var settings_inventory_tab_button: Button = $UI/SettingsHUD/Margin/VBox/TabRow/Inventory
@onready var settings_skills_tab_button: Button = $UI/SettingsHUD/Margin/VBox/TabRow/Skills
@onready var settings_equipment_tab_button: Button = $UI/SettingsHUD/Margin/VBox/TabRow/Equipment
@onready var settings_magic_tab_button: Button = $UI/SettingsHUD/Margin/VBox/TabRow/Magic
@onready var settings_prayer_tab_button: Button = $UI/SettingsHUD/Margin/VBox/TabRow/Prayer
@onready var settings_styles_tab_button: Button = $UI/SettingsHUD/Margin/VBox/TabRow/Styles
@onready var settings_diagnostics_toggle: CheckButton = $UI/SettingsHUD/Margin/VBox/ShowDiagnostics
@onready var settings_xp_tracker_toggle: CheckButton = $UI/SettingsHUD/Margin/VBox/ShowXPTracker
@onready var settings_disable_xp_toggle: CheckButton = $UI/SettingsHUD/Margin/VBox/DisableXP
@onready var settings_music_slider: HSlider = $UI/SettingsHUD/Margin/VBox/MusicVolume/Slider
@onready var settings_music_value: Label = $UI/SettingsHUD/Margin/VBox/MusicVolume/Value
@onready var settings_effects_slider: HSlider = $UI/SettingsHUD/Margin/VBox/EffectsVolume/Slider
@onready var settings_effects_value: Label = $UI/SettingsHUD/Margin/VBox/EffectsVolume/Value
@onready var settings_edit_hud_button: Button = $UI/SettingsHUD/Margin/VBox/EditHUD
@onready var settings_reset_hud_button: Button = $UI/SettingsHUD/Margin/VBox/ResetHUD
@onready var menu_tabs_hud: PanelContainer = $UI/MenuTabsHUD
@onready var menu_utility_tabs_hud: PanelContainer = $UI/MenuUtilityTabsHUD
@onready var menu_styles_tab: Button = $UI/MenuTabsHUD/Margin/Row/Styles
@onready var menu_skills_tab: Button = $UI/MenuTabsHUD/Margin/Row/Skills
@onready var menu_inventory_tab: Button = $UI/MenuTabsHUD/Margin/Row/Inventory
@onready var menu_equipment_tab: Button = $UI/MenuTabsHUD/Margin/Row/Equipment
@onready var menu_magic_tab: Button = $UI/MenuTabsHUD/Margin/Row/Magic
@onready var menu_prayer_tab: Button = $UI/MenuTabsHUD/Margin/Row/Prayer
@onready var menu_settings_tab: Button = $UI/MenuUtilityTabsHUD/Margin/Row/Settings
@onready var menu_account_tab: Button = $UI/MenuUtilityTabsHUD/Margin/Row/Account
@onready var bank_hud: PanelContainer = $UI/BankHUD
@onready var bank_header: HBoxContainer = $UI/BankHUD/Margin/VBox/Header
@onready var bank_title: Label = $UI/BankHUD/Margin/VBox/Header/Title
@onready var bank_hint: Label = $UI/BankHUD/Margin/VBox/Hint
@onready var bank_close_button: Button = $UI/BankHUD/Margin/VBox/Header/Close
@onready var bank_summary: Label = $UI/BankHUD/Margin/VBox/Summary
@onready var bank_expand_button: Button = $UI/BankHUD/Margin/VBox/Expand
@onready var bank_grid: GridContainer = $UI/BankHUD/Margin/VBox/ContentScroll/Grid
@onready var combat_tab_button: Button = $UI/CombatHUD/Margin/VBox/TabRow/Combat
@onready var inventory_tab_button: Button = $UI/CombatHUD/Margin/VBox/TabRow/Inventory
@onready var combat_skills_tab_button: Button = $UI/CombatHUD/Margin/VBox/TabRow/Skills
@onready var combat_equipment_tab_button: Button = $UI/CombatHUD/Margin/VBox/TabRow/Equipment
@onready var combat_magic_tab_button: Button = $UI/CombatHUD/Margin/VBox/TabRow/Magic
@onready var combat_styles_tab_button: Button = $UI/CombatHUD/Margin/VBox/TabRow/Styles
@onready var inventory_combat_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Combat
@onready var inventory_active_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Inventory
@onready var inventory_skills_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Skills
@onready var inventory_equipment_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Equipment
@onready var inventory_magic_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Magic
@onready var inventory_prayer_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Prayer
@onready var inventory_styles_tab_button: Button = $UI/InventoryHUD/Margin/VBox/TabRow/Styles
@onready var inventory_summary: Label = $UI/InventoryHUD/Margin/VBox/Summary
@onready var inventory_previous_page_button: Button = $UI/InventoryHUD/Margin/VBox/PageRow/Previous
@onready var inventory_page_label: Label = $UI/InventoryHUD/Margin/VBox/PageRow/Label
@onready var inventory_next_page_button: Button = $UI/InventoryHUD/Margin/VBox/PageRow/Next
@onready var inventory_grid: GridContainer = $UI/InventoryHUD/Margin/VBox/ContentScroll/Grid
@onready var skills_combat_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Combat
@onready var skills_inventory_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Inventory
@onready var skills_active_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Skills
@onready var skills_equipment_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Equipment
@onready var skills_magic_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Magic
@onready var skills_prayer_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Prayer
@onready var skills_styles_tab_button: Button = $UI/SkillsHUD/Margin/VBox/TabRow/Styles
@onready var skills_summary: Label = $UI/SkillsHUD/Margin/VBox/Summary
@onready var skills_grid: GridContainer = $UI/SkillsHUD/Margin/VBox/ContentScroll/Grid
@onready var equipment_combat_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Combat
@onready var equipment_inventory_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Inventory
@onready var equipment_skills_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Skills
@onready var equipment_active_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Equipment
@onready var equipment_magic_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Magic
@onready var equipment_prayer_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Prayer
@onready var equipment_styles_tab_button: Button = $UI/EquipmentHUD/Margin/VBox/TabRow/Styles
@onready var equipment_grid: GridContainer = $UI/EquipmentHUD/Margin/VBox/ContentScroll/Center/Grid
@onready var detailed_stats_button: Button = $UI/EquipmentHUD/Margin/VBox/Actions/DetailedStats
@onready var death_protection_button: Button = $UI/EquipmentHUD/Margin/VBox/Actions/DeathProtection
@onready var combat_stats_hud: PanelContainer = $UI/CombatStatsHUD
@onready var combat_stats_label: RichTextLabel = $UI/CombatStatsHUD/Margin/VBox/Stats
@onready var combat_stats_close_button: Button = $UI/CombatStatsHUD/Margin/VBox/Header/Close
@onready var combat_stats_offence_button: Button = $UI/CombatStatsHUD/Margin/VBox/PageRow/Offence
@onready var combat_stats_defence_button: Button = $UI/CombatStatsHUD/Margin/VBox/PageRow/Defence
@onready var combat_stats_effects_button: Button = $UI/CombatStatsHUD/Margin/VBox/PageRow/Effects
@onready var magic_combat_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Combat
@onready var magic_inventory_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Inventory
@onready var magic_skills_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Skills
@onready var magic_equipment_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Equipment
@onready var magic_active_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Magic
@onready var magic_prayer_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Prayer
@onready var magic_styles_tab_button: Button = $UI/MagicHUD/Margin/VBox/TabRow/Styles
@onready var magic_grid: GridContainer = $UI/MagicHUD/Margin/VBox/ContentScroll/Grid
@onready var prayer_inventory_tab_button: Button = $UI/PrayerHUD/Margin/VBox/TabRow/Inventory
@onready var prayer_skills_tab_button: Button = $UI/PrayerHUD/Margin/VBox/TabRow/Skills
@onready var prayer_equipment_tab_button: Button = $UI/PrayerHUD/Margin/VBox/TabRow/Equipment
@onready var prayer_magic_tab_button: Button = $UI/PrayerHUD/Margin/VBox/TabRow/Magic
@onready var prayer_active_tab_button: Button = $UI/PrayerHUD/Margin/VBox/TabRow/Prayer
@onready var prayer_styles_tab_button: Button = $UI/PrayerHUD/Margin/VBox/TabRow/Styles
@onready var prayer_grid: GridContainer = $UI/PrayerHUD/Margin/VBox/ContentScroll/Grid
@onready var prayer_set_label: Label = $UI/PrayerHUD/Margin/VBox/PrayerSet
@onready var styles_combat_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Combat
@onready var styles_inventory_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Inventory
@onready var styles_skills_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Skills
@onready var styles_equipment_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Equipment
@onready var styles_magic_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Magic
@onready var styles_prayer_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Prayer
@onready var styles_active_tab_button: Button = $UI/StylesHUD/Margin/VBox/TabRow/Styles
@onready var styles_grid: GridContainer = $UI/StylesHUD/Margin/VBox/ContentScroll/Grid
@onready var target_hud: PanelContainer = $UI/TargetHUD
@onready var player_health_bar: ProgressBar = $UI/PlayerVitalsHUD/Margin/VBox/Health
@onready var player_health_label: Label = $UI/PlayerVitalsHUD/Margin/VBox/Header/HealthLabel
@onready var player_details_button: Button = $UI/PlayerVitalsHUD/Margin/VBox/Header/Details
@onready var player_prayer_bar: ProgressBar = $UI/PlayerVitalsHUD/Margin/VBox/Prayer
@onready var player_prayer_label: Label = $UI/PlayerVitalsHUD/Margin/VBox/PrayerLabel
@onready var player_details_combat_level: Label = $UI/PlayerDetailsHUD/Margin/VBox/Grid/CombatLevel
@onready var player_details_accuracy: Label = $UI/PlayerDetailsHUD/Margin/VBox/Grid/Accuracy
@onready var player_details_damage: Label = $UI/PlayerDetailsHUD/Margin/VBox/Grid/Damage
@onready var player_details_dodge: Label = $UI/PlayerDetailsHUD/Margin/VBox/Grid/Dodge
@onready var target_health_bar: ProgressBar = $UI/TargetHUD/Margin/VBox/Health
@onready var target_health_value: Label = $UI/TargetHUD/Margin/VBox/Health/Value
@onready var target_health_label: Label = $UI/TargetHUD/Margin/VBox/Header/HealthLabel
@onready var attack_ready_indicator: Label = $UI/TargetHUD/Margin/VBox/Header/AttackReady
@onready var aggro_icon: TextureRect = $UI/TargetHUD/Margin/VBox/Header/AggroIcon
@onready var target_details_button: Button = $UI/TargetHUD/Margin/VBox/Header/Details
@onready var target_details_hud: PanelContainer = $UI/TargetDetailsHUD
@onready var target_details_title: Label = $UI/TargetDetailsHUD/Margin/VBox/Title
@onready var target_details_target_accuracy: Label = $UI/TargetDetailsHUD/Margin/VBox/Grid/TargetAccuracy
@onready var target_details_target_damage: Label = $UI/TargetDetailsHUD/Margin/VBox/Grid/TargetDamage
@onready var target_details_attack_type: Label = $UI/TargetDetailsHUD/Margin/VBox/Grid/TargetAttackType
@onready var combat_state_label: Label = $UI/CombatHUD/Margin/VBox/CombatState
@onready var cooldown_label: Label = $UI/CombatHUD/Margin/VBox/CooldownLabel
@onready var cooldown_bar: ProgressBar = $UI/CombatHUD/Margin/VBox/Cooldown
@onready var sword_button: Button = $UI/CombatHUD/Margin/VBox/WeaponRow/Sword
@onready var dagger_button: Button = $UI/CombatHUD/Margin/VBox/WeaponRow/Dagger
@onready var bow_button: Button = $UI/CombatHUD/Margin/VBox/WeaponRow/Bow
@onready var disengage_button: Button = $UI/CombatHUD/Margin/VBox/WeaponRow/Disengage
@onready var interaction_click_marker: Control = $UI/InteractionClickMarker
@onready var upper_level: FloorVisibility = $UpperLevel

var _local_player_id: String = ""
var _local_navigation_kind: String = "unknown"
var _local_navigation_id: String = ""
var _next_sequence: int = 1
var _next_action_sequence: int = 1
var _next_equipment_sequence: int = 1
var _next_pickup_sequence: int = 1
var _next_drop_sequence: int = 1
var _next_inventory_move_sequence: int = 1
var _next_death_protection_sequence: int = 1
var _next_consume_sequence: int = 1
var _next_gather_sequence: int = 1
var _next_bank_sequence: int = 1
var _next_chat_sequence: int = 1
var _last_action_sequence: int = 0
var _last_action_result: String = "none"
var _combat_supply_warning: String = ""
var _combat_target: String = ""
var _next_attack_pulse: int = 0
var _auto_approaching: bool = false
var _action_pulse: int = 0
var _last_consume_sequence: int = 0
var _next_food_consume_pulse: int = 0
var _next_potion_consume_pulse: int = 0
var _queued_consume_item: String = ""
var _queued_consume_slot: int = -1
var _last_gather_sequence: int = 0
var _gathering_spot: String = ""
var _gathering_result: String = ""
var _next_gather_pulse: int = 0
var _audio_initialized: bool = false
var _gathering_revision: int = -1
var _gathering_views: Dictionary = {}
var _gathering_states: Dictionary = {}
var _bank_chest_views: Dictionary = {}
var _bank_chest_states: Dictionary = {}
var _merchant_views: Dictionary = {}
var _merchant_states: Dictionary = {}
var _active_merchant_id: String = ""
var _pending_merchant_id: String = ""
var _next_merchant_sequence: int = 1
var _last_merchant_sequence: int = 0
var _bank_items: Array = []
var _bank_capacity: int = 100
var _bank_next_expansion_cost: int = 1000
var _bank_revision: int = -1
var _bank_signature: String = ""
var _active_bank_chest_id: String = ""
var _pending_bank_chest_id: String = ""
var _bank_withdraw_controls: BankWithdrawControls
var _bank_window: BankWindow
var _bank_dragging: bool = false
var _bank_drag_pointer_start: Vector2 = Vector2.ZERO
var _bank_drag_position_start: Vector2 = Vector2.ZERO
var _bank_has_user_position: bool = false
var _ammunition_pouch_items: Array = []
var _ammunition_pouch_capacity: int = 10
var _ammunition_pouch_unlocked: int = 2
var _ammunition_pouch_signature: String = ""
var _ammunition_pouch_revision: int = -1
var _next_ammunition_sequence: int = 1
var _ammunition_pouch_window: Window
var _ammunition_pouch_grid: GridContainer
var _ammunition_pouch_summary: Label
var _ring_rack_items: Array = []
var _ring_rack_capacity: int = 4
var _ring_rack_signature: String = ""
var _ring_rack_revision: int = -1
var _next_ring_sequence: int = 1
var _ring_rack_window: Window
var _ring_rack_grid: GridContainer
var _ring_rack_summary: Label
var _rune_pouch_items: Array = []
var _rune_pouch_capacity: int = 9
var _rune_pouch_unlocked: int = 2
var _rune_pouch_signature: String = ""
var _rune_pouch_revision: int = -1
var _next_rune_sequence: int = 1
var _rune_pouch_window: Window
var _rune_pouch_grid: GridContainer
var _rune_pouch_summary: Label
var _target_views: Dictionary = {}
var _target_states: Dictionary = {}
var _drop_views: Dictionary = {}
var _drop_states: Dictionary = {}
var _fire_views: Dictionary = {}
var _next_fire_sequence: int = 1
var _use_slot: int = -1
var _use_item_id: String = ""
var _use_instance_id: String = ""
var _player_health: int = 100
var _player_maximum_health: int = 100
var _player_health_initialized: bool = false
var _player_prayer: int = 100
var _player_maximum_prayer: int = 100
var _active_prayers: Array[String] = []
var _prayer_feedback_initialized: bool = false
var _active_combat_boosts: Array = []
var _combat_boosts_revision: int = -1
var _combat_boost_feedback_initialized: bool = false
var _combat_boost_widgets: Dictionary = {}
var _active_prayer_set: String = "common_litany"
var _last_prayer_sequence: int = 0
var _next_prayer_sequence: int = 1
var _queued_prayer_id: String = ""
var _queued_prayer_active: bool = false
var _alchemy_window: ALCHEMY_WINDOW
var _next_alchemy_sequence := 1
var _alchemy_awaiting := 0
var _alchemy_remaining := 0
var _alchemy_result := ""
var _next_gem_cut_sequence: int = 1
var _selected_spell: String = ""
var _last_spell_sequence: int = 0
var _next_spell_sequence: int = 1
var _queued_spell: String = ""
var _spell_selection_pending: bool = false
var _player_defeated: bool = false
var _local_player_stunned: bool = false
var _local_player_rooted: bool = false
var _local_player_silenced: bool = false
var _player_respawn_at_pulse: int = 0
var _player_dodge_rate: float = 0.1
var _equipped_weapon: String = "unarmed"
var _equipped_weapon_instance_id: String = ""
var _equipped_weapon_reinforcement: int = 0
var _equipment_revision: int = -1
var _last_equipment_sequence: int = 0
var _queued_item: String = ""
var _queued_instance_id: String = ""
var _queued_unequip: bool = false
var _queued_drop_after_unequip: String = ""
var _equipped_armour: Dictionary = {}
var _equipped_armour_instances: Dictionary = {}
var _equipped_armour_reinforcements: Dictionary = {}
var _equipped_spellbook: String = ""
var _active_spellbook: String = ""
var _combat_style: String = "crush"
var _last_combat_style_sequence: int = 0
var _next_combat_style_sequence: int = 1
var _queued_combat_style: String = ""
var _inventory_capacity: int = 16
var _inventory_items: Array = []
var _inventory_signature: String = ""
var _inventory_revision: int = -1
var _protected_equipment: Array[String] = []
var _protected_inventory_slots: Array[int] = []
var _death_protection_window: Node
var _skill_progress: Dictionary = {
	"attack": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"strength": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"defence": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"range": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"magic": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"agility": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"fishing": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"cooking": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"mining": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"smithing": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"woodcutting": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"herblore": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"fletching": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"prayer": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"runecrafting": {"experience": 0, "level": 1, "current": 0, "next": 41},
	"vitality": {"experience": 0, "level": 1, "current": 0, "next": 41},
}
var _skills_revision: int = -1
var _skill_tiles: Dictionary = {}
var _skill_details_window: Window
var _skill_details_icon: TextureRect
var _skill_details_title: Label
var _skill_details_level: Label
var _skill_details_progress: ProgressBar
var _skill_details_xp: Label
var _skill_details_description: RichTextLabel
var _skill_details_tabs: VBoxContainer
var _skill_details_action: Button
var _skill_context_menu: PopupMenu
var _skill_context_name: String = ""
var _skill_context_id: String = ""
var _debug_skill_window: DebugSkillWindow
var _next_debug_skill_sequence: int = 1
var _next_logout_sequence: int = 1
var _account_email: String = ""
var _open_skill_name: String = ""
var _open_skill_id: String = ""
var _selected_skill_guide_category: String = ""
var _skill_guide_entries: Array[Dictionary] = []
var _combat_stats: Dictionary = {}
var _combat_matchup: Dictionary = {}
var _player_combat_level: int = 1
var _player_in_pvp_zone: bool = false
var _pvp_zone_initialized: bool = false
var _experience_locked: bool = false
var _last_experience_lock_sequence: int = 0
var _next_experience_lock_sequence: int = 1
var _combat_stats_page: String = "offence"
var _player_views: Dictionary = {}
var _remote_player_states: Dictionary = {}
var _last_combat_event_id: int = 0
var _combat_events_initialized: bool = false
var _pending_click: Vector2
var _has_pending_click: bool = false
var _world_context_menu: PopupPanel
var _world_context_rows: VBoxContainer
var _context_menu_actions: Dictionary = {}
var _crafting_menu: PopupMenu
var _crafting_menu_actions: Dictionary = {}
var _selected_station_id: String = ""
var _selected_station_position: Vector3 = Vector3.ZERO
var _last_gather_request_spot_id: String = ""
var _pending_crafting_station_id: String = ""
var _pending_crafting_station: String = ""
var _pending_crafting_position: Vector3 = Vector3.ZERO
var _pending_crafting_range: float = 0.0
var _active_crafting_station_id: String = ""
var _active_crafting_position: Vector3 = Vector3.ZERO
var _active_crafting_range: float = 0.0
var _next_brew_sequence: int = 1
var _brew_pending: bool = false
var _brew_remaining: int = 0
var _next_brew_pulse: int = 0
var _last_brew_sequence: int = 0
var _brewing_result_text: String = ""
var _brewing_revision: int = -1
var _brewing_ui: BrewingWindow
var _next_fletch_sequence: int = 1
var _last_fletch_sequence: int = 0
var _fletch_pending: bool = false
var _fletch_remaining: int = 0
var _next_fletch_pulse: int = 0
var _fletching_result_text: String = ""
var _fletching_revision: int = -1
var _fletching_ui: FletchingWindow
var _inventory_window: InventoryWindow
var _inventory_context_menu: InventoryContextMenu
var _production_windows: ProductionWindows
var _production_recipes: Dictionary = {}
var _spellbooks: Dictionary = {}
var _spellbook_items: Dictionary = {}
var _spells: Array[Dictionary] = []
var _prayers: Array[Dictionary] = []
var _prayer_sets: Dictionary = {}
var _hud_groups: Dictionary = {}
var _hud_handles: Dictionary = {}
var _hud_edit_mode: bool = false
var _target_hud_active: bool = false
var _player_details_open: bool = false
var _target_details_open: bool = false
var _target_health_fill_style: StyleBoxFlat
var _combat_debug_hud_visible: bool = false
var _hud_drag_group: String = ""
var _hud_scale_group: String = ""
var _hud_pointer_start: Vector2 = Vector2.ZERO
var _hud_position_start: Vector2 = Vector2.ZERO
var _hud_scale_start: float = 1.0
var _hud_resize_corner: Vector2 = Vector2.ONE
var _hud_resize_base_size: Vector2 = Vector2.ONE
var _hud_resize_top_extent: float = 0.0
var _hud_resize_opposite: Vector2 = Vector2.ZERO
var _attack_range_indicator: Node3D
var _attack_range_fill: MeshInstance3D
var _displayed_attack_range: float = -1.0
var _game_messages: Array[Dictionary] = []
var _local_chat_messages: Array[Dictionary] = []
var _selected_chat_channel: String = "game"
var _last_network_error_code: String = ""
var _last_network_error_message: String = ""
var _xp_tracker_initialized: bool = false
var _minimap_refresh_elapsed: float = 0.0
var _hud_layout_path: String = ClientProfile.config_path("hud_layout.cfg")
var _client_settings_path: String = ClientProfile.config_path("client_settings.cfg")


func _ready() -> void:
	var profile_name: String = ClientProfile.selected_name()
	if profile_name != ClientProfile.DEFAULT_NAME:
		DisplayServer.window_set_title("%s — %s" % [
			str(ProjectSettings.get_setting("application/config/name", "Game")),
			profile_name,
		])
	InterfaceStyle.configure_panel(bank_hud)
	InterfaceStyle.configure_panel(combat_stats_hud)
	_production_windows = ProductionWindows.new()
	add_child(_production_windows)
	_production_windows.configure(
		smithing_window, smelting_window, cooking_window,
		ITEM_ICONS, ITEM_DISPLAY_NAMES, EMPTY_SLOT_ICON,
		REINFORCEMENT_TIERS, ARMOUR_SLOTS, EQUIPMENT_ICONS,
	)
	_production_windows.production_requested.connect(_on_production_requested)
	_world_context_menu = PopupPanel.new()
	_world_context_menu.name = "WorldContextMenu"
	var context_panel_style := StyleBoxFlat.new()
	context_panel_style.bg_color = Color(0.22, 0.23, 0.38, 1.0)
	context_panel_style.border_color = Color(0.48, 0.46, 0.72, 1.0)
	context_panel_style.set_border_width_all(2)
	context_panel_style.set_corner_radius_all(8)
	_world_context_menu.add_theme_stylebox_override("panel", context_panel_style)
	add_child(_world_context_menu)
	var context_margin := MarginContainer.new()
	context_margin.add_theme_constant_override("margin_left", 6)
	context_margin.add_theme_constant_override("margin_top", 6)
	context_margin.add_theme_constant_override("margin_right", 6)
	context_margin.add_theme_constant_override("margin_bottom", 6)
	_world_context_menu.add_child(context_margin)
	_world_context_rows = VBoxContainer.new()
	_world_context_rows.add_theme_constant_override("separation", 6)
	context_margin.add_child(_world_context_rows)
	_crafting_menu = PopupMenu.new()
	_crafting_menu.name = "CraftingMenu"
	InterfaceStyle.configure_popup_menu(_crafting_menu)
	add_child(_crafting_menu)
	_crafting_menu.id_pressed.connect(_on_crafting_recipe_selected)
	_brewing_ui = BrewingWindow.new()
	add_child(_brewing_ui)
	_brewing_ui.configure(
		brewing_window, BREWING_INGREDIENTS, KNOWN_BREWS, ITEM_ICONS, EMPTY_SLOT_ICON,
	)
	_brewing_ui.brewing_requested.connect(_request_brew)
	_fletching_ui = FletchingWindow.new()
	add_child(_fletching_ui)
	_fletching_ui.configure(fletching_window, ITEM_ICONS, ITEM_DISPLAY_NAMES, EMPTY_SLOT_ICON)
	_fletching_ui.fletching_requested.connect(_request_fletch)
	_bank_withdraw_controls = BankWithdrawControls.new()
	add_child(_bank_withdraw_controls)
	_bank_withdraw_controls.withdrawal_requested.connect(_request_bank_withdraw)
	_bank_window = BankWindow.new()
	add_child(_bank_window)
	_bank_window.configure(
		bank_hud, bank_title, bank_hint, bank_summary, bank_expand_button, bank_grid,
		ITEM_ICONS, EMPTY_SLOT_ICON, ARMOUR_SLOTS,
	)
	_bank_window.withdrawal_requested.connect(_request_bank_withdraw)
	_bank_window.item_context_requested.connect(_bank_withdraw_controls.open_context_menu)
	_bank_window.deposit_all_requested.connect(_request_bank_deposit_all)
	_bank_window.expansion_requested.connect(_request_bank_expansion)
	_bank_window.supply_requested.connect(_take_test_supply)
	_inventory_window = InventoryWindow.new()
	add_child(_inventory_window)
	_inventory_window.configure(
		inventory_summary, inventory_previous_page_button, inventory_page_label,
		inventory_next_page_button, inventory_grid, EMPTY_SLOT_ICON,
		INVENTORY_TOTAL_SLOTS, INVENTORY_PAGE_SIZE,
	)
	_alchemy_window = ALCHEMY_WINDOW.new()
	add_child(_alchemy_window)
	_alchemy_window.cast_requested.connect(_request_alchemy)
	_inventory_window.item_pressed.connect(_on_inventory_slot_pressed)
	_inventory_window.swap_requested.connect(_request_inventory_swap)
	_inventory_window.context_requested.connect(_open_inventory_context_menu)
	_inventory_context_menu = InventoryContextMenu.new()
	add_child(_inventory_context_menu)
	_inventory_context_menu.action_requested.connect(_on_inventory_context_action)
	_inventory_context_menu.sell_requested.connect(_request_merchant_sale)
	_death_protection_window = DEATH_PROTECTION_WINDOW_SCRIPT.new()
	add_child(_death_protection_window)
	_death_protection_window.configure(ITEM_ICONS, ITEM_DISPLAY_NAMES, EMPTY_SLOT_ICON)
	_death_protection_window.selection_requested.connect(_request_death_protection)
	_death_protection_window.feedback_requested.connect(_on_death_protection_feedback)
	_style_interface_close_button(bank_close_button)
	bank_close_button.pressed.connect(_close_bank)
	bank_header.gui_input.connect(_on_bank_header_input)
	bank_header.mouse_default_cursor_shape = Control.CURSOR_MOVE
	bank_title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	merchant_window.buy_requested.connect(_request_merchant_purchase)
	merchant_window.value_inspected.connect(_on_merchant_value_inspected)
	merchant_window.visibility_changed.connect(_on_merchant_visibility_changed)
	account_window.session_action_requested.connect(_request_account_session_action)
	menu_account_tab.pressed.connect(_toggle_account_tab)
	account_window.visibility_changed.connect(_on_account_window_visibility_changed)
	_style_interface_close_button(account_window.close_button)
	auth_gate.login_requested.connect(_request_startup_login)
	auth_gate.registration_requested.connect(_request_startup_registration)
	auth_gate.guest_requested.connect(_request_development_guest)
	auth_gate.retry_connection_requested.connect(_retry_startup_connection)
	auth_gate.reconnect_session_requested.connect(_reconnect_replaced_session)
	account_api.authentication_succeeded.connect(_on_startup_authentication_succeeded)
	account_api.request_failed.connect(_on_startup_authentication_failed)
	_setup_ammunition_pouch_window()
	_setup_ring_rack_window()
	_setup_rune_pouch_window()
	network.status_changed.connect(_on_status_changed)
	network.welcome_received.connect(_on_welcome_received)
	network.production_recipes_received.connect(_on_production_recipes_received)
	network.spell_catalog_received.connect(_on_spell_catalog_received)
	network.prayer_catalog_received.connect(_on_prayer_catalog_received)
	network.skill_guide_received.connect(_on_skill_guide_received)
	network.snapshot_received.connect(_on_snapshot_received)
	network.chat_message_received.connect(_on_chat_message_received)
	network.server_error.connect(_on_server_error)
	network.account_session_received.connect(_on_account_session_received)
	network.account_login_required.connect(_on_account_login_required)
	network.account_logged_out.connect(_on_account_logged_out)
	network.client_update_required.connect(_on_client_update_required)
	network.session_replaced.connect(_on_session_replaced)
	_style_chat_channel_tab(game_chat_tab)
	_style_chat_channel_tab(local_chat_tab)
	game_chat_tab.pressed.connect(_select_chat_channel.bind("game"))
	local_chat_tab.pressed.connect(_select_chat_channel.bind("local"))
	chat_send_button.pressed.connect(_on_chat_send_pressed)
	chat_input.text_submitted.connect(_submit_local_chat)
	chat_input.focus_mode = Control.FOCUS_NONE
	sword_button.pressed.connect(_request_equip.bind("iron_sword"))
	dagger_button.pressed.connect(_request_equip.bind("bronze_dagger"))
	bow_button.pressed.connect(_request_equip.bind("shortbow"))
	disengage_button.pressed.connect(_request_disengage)
	player_details_button.toggled.connect(_on_player_details_toggled)
	target_details_button.toggled.connect(_on_target_details_toggled)
	_target_health_fill_style = target_health_bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	target_health_bar.add_theme_stylebox_override("fill", _target_health_fill_style)
	aggro_icon.texture = IconCatalog.centered_icon(EQUIPMENT_ICONS.get("iron_sword") as Texture2D)
	menu_styles_tab.pressed.connect(_show_styles_tab)
	menu_skills_tab.pressed.connect(_show_skills_tab)
	menu_inventory_tab.pressed.connect(_show_inventory_tab)
	menu_equipment_tab.pressed.connect(_show_equipment_tab)
	menu_magic_tab.pressed.connect(_show_magic_tab)
	menu_prayer_tab.pressed.connect(_show_prayer_tab)
	menu_settings_tab.pressed.connect(_show_settings_tab)
	combat_tab_button.pressed.connect(_show_combat_tab)
	inventory_tab_button.pressed.connect(_show_inventory_tab)
	combat_skills_tab_button.pressed.connect(_show_skills_tab)
	combat_equipment_tab_button.pressed.connect(_show_equipment_tab)
	combat_magic_tab_button.pressed.connect(_show_magic_tab)
	combat_styles_tab_button.pressed.connect(_show_styles_tab)
	inventory_combat_tab_button.pressed.connect(_show_combat_tab)
	inventory_active_tab_button.pressed.connect(_show_inventory_tab)
	inventory_skills_tab_button.pressed.connect(_show_skills_tab)
	inventory_equipment_tab_button.pressed.connect(_show_equipment_tab)
	inventory_magic_tab_button.pressed.connect(_show_magic_tab)
	inventory_prayer_tab_button.pressed.connect(_show_prayer_tab)
	inventory_styles_tab_button.pressed.connect(_show_styles_tab)
	skills_combat_tab_button.pressed.connect(_show_combat_tab)
	skills_inventory_tab_button.pressed.connect(_show_inventory_tab)
	skills_active_tab_button.pressed.connect(_show_skills_tab)
	skills_equipment_tab_button.pressed.connect(_show_equipment_tab)
	skills_magic_tab_button.pressed.connect(_show_magic_tab)
	skills_prayer_tab_button.pressed.connect(_show_prayer_tab)
	skills_styles_tab_button.pressed.connect(_show_styles_tab)
	equipment_combat_tab_button.pressed.connect(_show_combat_tab)
	equipment_inventory_tab_button.pressed.connect(_show_inventory_tab)
	equipment_skills_tab_button.pressed.connect(_show_skills_tab)
	equipment_active_tab_button.pressed.connect(_show_equipment_tab)
	equipment_magic_tab_button.pressed.connect(_show_magic_tab)
	equipment_prayer_tab_button.pressed.connect(_show_prayer_tab)
	equipment_styles_tab_button.pressed.connect(_show_styles_tab)
	detailed_stats_button.pressed.connect(_show_detailed_combat_stats)
	death_protection_button.pressed.connect(_show_death_protection)
	_style_interface_close_button(combat_stats_close_button)
	combat_stats_close_button.pressed.connect(_hide_detailed_combat_stats)
	combat_stats_offence_button.pressed.connect(_show_combat_stats_page.bind("offence"))
	combat_stats_defence_button.pressed.connect(_show_combat_stats_page.bind("defence"))
	combat_stats_effects_button.pressed.connect(_show_combat_stats_page.bind("effects"))
	magic_combat_tab_button.pressed.connect(_show_combat_tab)
	magic_inventory_tab_button.pressed.connect(_show_inventory_tab)
	magic_skills_tab_button.pressed.connect(_show_skills_tab)
	magic_equipment_tab_button.pressed.connect(_show_equipment_tab)
	magic_active_tab_button.pressed.connect(_show_magic_tab)
	magic_prayer_tab_button.pressed.connect(_show_prayer_tab)
	magic_styles_tab_button.pressed.connect(_show_styles_tab)
	prayer_inventory_tab_button.pressed.connect(_show_inventory_tab)
	prayer_skills_tab_button.pressed.connect(_show_skills_tab)
	prayer_equipment_tab_button.pressed.connect(_show_equipment_tab)
	prayer_magic_tab_button.pressed.connect(_show_magic_tab)
	prayer_active_tab_button.pressed.connect(_show_prayer_tab)
	prayer_styles_tab_button.pressed.connect(_show_styles_tab)
	styles_combat_tab_button.pressed.connect(_show_combat_tab)
	styles_inventory_tab_button.pressed.connect(_show_inventory_tab)
	styles_skills_tab_button.pressed.connect(_show_skills_tab)
	styles_equipment_tab_button.pressed.connect(_show_equipment_tab)
	styles_magic_tab_button.pressed.connect(_show_magic_tab)
	styles_prayer_tab_button.pressed.connect(_show_prayer_tab)
	styles_active_tab_button.pressed.connect(_show_styles_tab)
	_load_client_settings()
	inventory_settings_button.pressed.connect(_show_settings_tab)
	settings_inventory_tab_button.pressed.connect(_show_inventory_tab)
	settings_skills_tab_button.pressed.connect(_show_skills_tab)
	settings_equipment_tab_button.pressed.connect(_show_equipment_tab)
	settings_magic_tab_button.pressed.connect(_show_magic_tab)
	settings_prayer_tab_button.pressed.connect(_show_prayer_tab)
	settings_styles_tab_button.pressed.connect(_show_styles_tab)
	settings_diagnostics_toggle.toggled.connect(_on_diagnostics_toggled)
	settings_xp_tracker_toggle.toggled.connect(_on_xp_tracker_toggled)
	settings_disable_xp_toggle.toggled.connect(_on_experience_lock_toggled)
	settings_music_slider.value_changed.connect(_on_music_volume_changed)
	settings_effects_slider.value_changed.connect(_on_effects_volume_changed)
	settings_edit_hud_button.pressed.connect(_begin_hud_editing_from_settings)
	settings_reset_hud_button.pressed.connect(_reset_hud_layout_from_settings)
	for settings_button: Button in [inventory_settings_button, $UI/SettingsHUD/Margin/VBox/UtilityTabs/Margin/Row/Settings]:
		settings_button.icon = TAB_SETTINGS_ICON
		settings_button.expand_icon = true
		settings_button.add_theme_constant_override("icon_max_width", 42)
	_configure_player_menu()
	_configure_detailed_stats_button()
	_configure_death_protection_button()
	_update_combat_hud()
	_update_inventory_hud()
	_setup_skill_details_interface()
	_setup_debug_skill_interface()
	_populate_placeholder_skills()
	_populate_placeholder_spells()
	_populate_placeholder_prayers()
	_update_combat_styles_hud()
	_update_equipment_hud()
	_append_game_message("Welcome. Game messages will appear here.")
	_setup_hud_layout.call_deferred()
	account_api.configure(network.server_url)
	auth_gate.configure(network.allows_development_guest(), network.has_guest_identity())
	if network.requires_authentication():
		auth_gate.show_login()
	else:
		auth_gate.show_connecting("Restoring your session…")


func _unhandled_input(event: InputEvent) -> void:
	if auth_gate.visible:
		return
	if chat_input.has_focus():
		if event is InputEventKey:
			var chat_key_event := event as InputEventKey
			if chat_key_event.pressed and chat_key_event.keycode == KEY_ESCAPE:
				_set_chat_input_active(false)
				get_viewport().set_input_as_handled()
			return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_F10:
				if key_event.shift_pressed:
					_reset_hud_layout()
				else:
					_set_hud_edit_mode(not _hud_edit_mode)
				get_viewport().set_input_as_handled()
				return
			if key_event.keycode == KEY_F9:
				_toggle_combat_debug_hud()
				get_viewport().set_input_as_handled()
				return
			if not key_event.ctrl_pressed and not key_event.alt_pressed and not key_event.meta_pressed:
				var hotkey_tab: int = key_event.keycode - KEY_1 + 1
				if hotkey_tab >= 1 and hotkey_tab <= 6:
					_show_hud_tab_hotkey(hotkey_tab)
					get_viewport().set_input_as_handled()
					return
			match key_event.keycode:
				KEY_ESCAPE:
					if _inventory_context_menu != null and _inventory_context_menu.close_overlay():
						get_viewport().set_input_as_handled()
						return
					if _production_windows != null and _production_windows.close_overlays():
						get_viewport().set_input_as_handled()
						return
					if _hud_edit_mode:
						_set_hud_edit_mode(false)
						get_viewport().set_input_as_handled()
						return
					if _use_slot >= 0:
						_clear_item_use()
						get_viewport().set_input_as_handled()
						return
					if _debug_skill_window != null and _debug_skill_window.visible:
						_debug_skill_window.hide()
						get_viewport().set_input_as_handled()
						return
					if _skill_details_window != null and _skill_details_window.visible:
						_skill_details_window.hide()
						get_viewport().set_input_as_handled()
						return
					if _bank_withdraw_controls != null and _bank_withdraw_controls.close_overlays():
						get_viewport().set_input_as_handled()
						return
					if _brewing_ui != null and _brewing_ui.close_overlays():
						get_viewport().set_input_as_handled()
						return
					if _fletching_ui != null and _fletching_ui.close_overlays():
						get_viewport().set_input_as_handled()
						return
					if cooking_window.visible:
						cooking_window.hide()
						get_viewport().set_input_as_handled()
						return
					if smelting_window.visible:
						smelting_window.hide()
						get_viewport().set_input_as_handled()
						return
					if fletching_window.visible:
						fletching_window.hide()
						get_viewport().set_input_as_handled()
						return
					if brewing_window.visible:
						brewing_window.hide()
						get_viewport().set_input_as_handled()
						return
					if smithing_window.visible:
						smithing_window.hide()
						get_viewport().set_input_as_handled()
						return
					if settings_hud.visible:
						_show_inventory_tab()
						get_viewport().set_input_as_handled()
						return
					if _ammunition_pouch_window != null and _ammunition_pouch_window.visible:
						_close_ammunition_pouch()
						get_viewport().set_input_as_handled()
						return
					if _ring_rack_window != null and _ring_rack_window.visible:
						_close_ring_rack()
						get_viewport().set_input_as_handled()
						return
					if _rune_pouch_window != null and _rune_pouch_window.visible:
						_close_rune_pouch()
						get_viewport().set_input_as_handled()
						return
					if combat_stats_hud.visible:
						_hide_detailed_combat_stats()
						get_viewport().set_input_as_handled()
						return
					if merchant_window.visible or not _active_merchant_id.is_empty():
						_close_merchant()
						get_viewport().set_input_as_handled()
						return
					if bank_hud.visible or not _active_bank_chest_id.is_empty():
						_close_bank()
						get_viewport().set_input_as_handled()
						return
					_request_disengage()
					get_viewport().set_input_as_handled()
		return
	if _hud_edit_mode:
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventMouseButton:
		return
	var mouse_event := event as InputEventMouseButton
	if not mouse_event.pressed:
		return
	if _player_defeated:
		return
	if mouse_event.button_index == MOUSE_BUTTON_RIGHT:
		_open_world_context_menu(mouse_event.position)
		get_viewport().set_input_as_handled()
		return
	if mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return

	_pending_click = mouse_event.position
	_has_pending_click = true


func _setup_debug_skill_interface() -> void:
	_debug_skill_window = DebugSkillWindow.new()
	add_child(_debug_skill_window)
	_debug_skill_window.set_level_requested.connect(_request_debug_skill_level)
	_debug_skill_window.set_experience_requested.connect(_request_debug_skill_experience)


func _open_debug_skill_window() -> void:
	_debug_skill_window.show_for_skills(_skill_progress)


func _request_debug_skill_level(skill_id: String, level: int) -> void:
	if network.send_debug_set_skill(_next_debug_skill_sequence, skill_id, level):
		_next_debug_skill_sequence += 1
		status_label.text = "Set %s to level %d" % [skill_id.capitalize(), level]


func _request_debug_skill_experience(skill_id: String, experience: int) -> void:
	if network.send_debug_set_skill(_next_debug_skill_sequence, skill_id, 1, experience, true):
		_next_debug_skill_sequence += 1
		status_label.text = "Set %s to %d XP" % [skill_id.capitalize(), experience]


func _process(delta: float) -> void:
	_minimap_refresh_elapsed += delta
	if _minimap_refresh_elapsed < 0.1:
		return
	_minimap_refresh_elapsed = 0.0
	_refresh_minimap()


func _refresh_minimap() -> void:
	if auth_gate.visible or _local_player_id.is_empty():
		minimap_hud.visible = false
		return
	var local_view := _player_views.get(_local_player_id) as PlayerView
	if local_view == null or not is_instance_valid(local_view):
		minimap_hud.visible = false
		return

	var markers: Array[Dictionary] = []
	_append_minimap_markers(_player_views, "player", markers, _local_player_id)
	_append_minimap_markers(_target_views, "target", markers)
	_append_minimap_markers(_drop_views, "drop", markers)
	_append_minimap_markers(_fire_views, "fire", markers)
	_append_minimap_markers(_gathering_views, "resource", markers)
	_append_minimap_markers(_bank_chest_views, "bank", markers)
	_append_minimap_markers(_merchant_views, "merchant", markers)

	minimap_hud.call(
		"set_world_state",
		local_view.global_position,
		local_view.minimap_facing(),
		markers,
	)
	minimap_hud.visible = true


func _append_minimap_markers(
	views: Dictionary,
	kind: String,
	markers: Array[Dictionary],
	excluded_id: String = "",
) -> void:
	for id_value: Variant in views.keys():
		if str(id_value) == excluded_id:
			continue
		var view := views.get(id_value) as Node3D
		if view == null or not is_instance_valid(view) or not view.visible:
			continue
		markers.append({"position": view.global_position, "kind": kind})


func _physics_process(_delta: float) -> void:
	if auth_gate.visible:
		_has_pending_click = false
		return
	if not _has_pending_click:
		return
	_has_pending_click = false

	if _use_slot >= 0:
		_use_item_on_world(_pending_click)
		return

	var ray_origin: Vector3 = camera.project_ray_origin(_pending_click)
	var ray_end: Vector3 = ray_origin + camera.project_ray_normal(_pending_click) * RAY_LENGTH
	var target_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	target_query.collision_mask = TARGET_COLLISION_MASK
	var target_result: Dictionary = get_world_3d().direct_space_state.intersect_ray(target_query)
	if not target_result.is_empty():
		var target_body := target_result.get("collider") as CollisionObject3D
		if target_body != null and target_body.has_meta(&"combat_target_id"):
			var target_id: String = str(target_body.get_meta(&"combat_target_id"))
			if _request_engage_target(target_id, target_body.global_position):
				_play_interaction_click_feedback(_pending_click)
			return

	var merchant_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	merchant_query.collision_mask = MERCHANT_COLLISION_MASK
	var merchant_result: Dictionary = get_world_3d().direct_space_state.intersect_ray(merchant_query)
	if not merchant_result.is_empty():
		var merchant_body := merchant_result.get("collider") as CollisionObject3D
		if merchant_body != null and merchant_body.has_meta(&"merchant_id"):
			var merchant_id: String = str(merchant_body.get_meta(&"merchant_id"))
			if _request_open_merchant(
				merchant_id,
				merchant_body.global_position,
				float(merchant_body.get_meta(&"merchant_range", 3.0)),
			):
				_play_interaction_click_feedback(_pending_click)
			return

	var bank_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	bank_query.collision_mask = BANK_COLLISION_MASK
	var bank_result: Dictionary = get_world_3d().direct_space_state.intersect_ray(bank_query)
	if not bank_result.is_empty():
		var bank_body := bank_result.get("collider") as CollisionObject3D
		if bank_body != null and bank_body.has_meta(&"bank_chest_id"):
			var bank_chest_id: String = str(bank_body.get_meta(&"bank_chest_id"))
			if _request_open_bank(bank_chest_id, bank_body.global_position, float(bank_body.get_meta(&"bank_range", 2.5))):
				_play_interaction_click_feedback(_pending_click)
			return

	var gathering_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	gathering_query.collision_mask = GATHERING_COLLISION_MASK
	var gathering_result: Dictionary = get_world_3d().direct_space_state.intersect_ray(gathering_query)
	if not gathering_result.is_empty():
		var gathering_body := gathering_result.get("collider") as CollisionObject3D
		if gathering_body != null and gathering_body.has_meta(&"gathering_spot_id"):
			var spot_id: String = str(gathering_body.get_meta(&"gathering_spot_id"))
			var spot_state: Dictionary = _gathering_states.get(spot_id, {}) as Dictionary
			var station: String = str(spot_state.get("station", ""))
			if station == "fishing":
				if _request_gather(spot_id, gathering_body.global_position, str(spot_state.get("recipe_id", ""))):
					_play_interaction_click_feedback(_pending_click)
			elif station == "prayer_altar":
				if _request_gather(spot_id, gathering_body.global_position, "restore_prayer"):
					_play_interaction_click_feedback(_pending_click)
			elif _has_crafting_station(station):
				_play_interaction_click_feedback(_pending_click)
				_open_crafting_menu(spot_id, gathering_body.global_position, station, _pending_click)
			else:
				if _request_gather(spot_id, gathering_body.global_position):
					_play_interaction_click_feedback(_pending_click)
			return

	var loot_result: Dictionary = _top_loot_hit(ray_origin, ray_end)
	if not loot_result.is_empty():
		var loot_body := loot_result.get("collider") as CollisionObject3D
		if loot_body != null and loot_body.has_meta(&"drop_id"):
			var drop_id: String = str(loot_body.get_meta(&"drop_id"))
			if _request_pickup_drop(drop_id, loot_body.global_position):
				_play_interaction_click_feedback(_pending_click)
			return

	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	# Movement clicks can intentionally target a different navigation layer.
	# The authoritative pathfinder will route through the ramp when, for
	# example, an upper-level player clicks visible ground below.
	query.collision_mask = ALL_WORLD_COLLISION_MASK
	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return

	var clicked_body := result.get("collider") as CollisionObject3D
	var destination: Vector3 = result["position"]
	if _local_player_stunned or _local_player_rooted:
		_show_status_blocked_feedback("stunned" if _local_player_stunned else "rooted")
		return
	if bank_hud.visible or not _pending_bank_chest_id.is_empty() or not _active_bank_chest_id.is_empty():
		_close_bank()
	var sequence: int = _next_sequence
	if network.send_move(sequence, destination):
		_pending_crafting_station_id = ""
		_close_active_crafting_station()
		_next_sequence += 1
		if not _combat_target.is_empty() or _last_action_sequence < _next_action_sequence - 1:
			_request_disengage()
		var local_view: PlayerView = _player_views.get(_local_player_id)
		if local_view != null and _can_predict_directly(local_view, destination, clicked_body):
			if clicked_body.name == &"GroundBody":
				local_view.predict_path(ground.surface_path(local_view.global_position, destination))
			else:
				local_view.predict_move(destination)
		_play_movement_click_feedback(_pending_click)


func _request_engage_target(target_id: String, _target_position: Vector3) -> bool:
	if target_id.is_empty() or _player_defeated:
		return false
	if _local_player_stunned:
		_show_status_blocked_feedback("stunned")
		return false
	if network.send_engage_target(_next_action_sequence, target_id):
		_pending_crafting_station_id = ""
		_next_action_sequence += 1
		var local_view: PlayerView = _player_views.get(_local_player_id)
		if local_view != null:
			local_view.stop_prediction()
		_update_combat_hud()
		return true
	return false


func _request_pickup_drop(drop_id: String, _drop_position: Vector3) -> bool:
	if drop_id.is_empty() or _player_defeated:
		return false
	if _local_player_stunned or _local_player_rooted:
		_show_status_blocked_feedback("stunned" if _local_player_stunned else "rooted")
		return false
	if network.send_pickup_item(_next_pickup_sequence, drop_id):
		_pending_crafting_station_id = ""
		_next_pickup_sequence += 1
		var local_view: PlayerView = _player_views.get(_local_player_id)
		if local_view != null:
			local_view.stop_prediction()
		if not _combat_target.is_empty() or _last_action_sequence < _next_action_sequence - 1:
			_request_disengage()
		return true
	return false


func _request_gather(spot_id: String, _spot_position: Vector3, recipe_id: String = "", instance_id: String = "", quantity: int = 0) -> bool:
	if spot_id.is_empty() or _player_defeated:
		return false
	if _local_player_stunned:
		_show_status_blocked_feedback("stunned")
		return false
	if network.send_gather(_next_gather_sequence, spot_id, recipe_id, instance_id, quantity):
		_pending_crafting_station_id = ""
		_last_gather_request_spot_id = spot_id
		_next_gather_sequence += 1
		var local_view: PlayerView = _player_views.get(_local_player_id)
		if local_view != null:
			local_view.stop_prediction()
		return true
	return false


func _request_open_bank(chest_id: String, chest_position: Vector3, interaction_range: float) -> bool:
	if chest_id.is_empty() or _player_defeated:
		return false
	_pending_bank_chest_id = chest_id
	var local_view: PlayerView = _player_views.get(_local_player_id)
	if local_view != null and local_view.global_position.distance_to(chest_position) <= interaction_range:
		_open_bank(chest_id)
		return true
	if network.send_move(_next_sequence, chest_position):
		_next_sequence += 1
		status_label.text = "Walking to the bank chest…"
		if not _combat_target.is_empty() or _last_action_sequence < _next_action_sequence - 1:
			_request_disengage()
		return true
	return false


func _request_open_merchant(merchant_id: String, merchant_position: Vector3, interaction_range: float) -> bool:
	if merchant_id.is_empty() or _player_defeated:
		return false
	_pending_merchant_id = merchant_id
	var local_view: PlayerView = _player_views.get(_local_player_id)
	if local_view != null and local_view.global_position.distance_to(merchant_position) <= interaction_range:
		_open_merchant(merchant_id)
		return true
	if network.send_move(_next_sequence, merchant_position):
		_next_sequence += 1
		status_label.text = "Walking to the shopkeeper…"
		if not _combat_target.is_empty() or _last_action_sequence < _next_action_sequence - 1:
			_request_disengage()
		return true
	return false


func _open_merchant(merchant_id: String) -> void:
	_clear_item_use()
	_active_merchant_id = merchant_id
	_pending_merchant_id = ""
	camera_rig.set_zoom_blocked(true)
	_show_inventory_tab()
	var merchant_state: Dictionary = _merchant_states.get(merchant_id, {}) as Dictionary
	var stock: Variant = merchant_state.get("stock", [])
	merchant_window.open_stock(stock as Array if typeof(stock) == TYPE_ARRAY else [])
	_update_inventory_hud()
	status_label.text = "Shop opened"


func _close_merchant() -> void:
	_active_merchant_id = ""
	_pending_merchant_id = ""
	merchant_window.hide()
	camera_rig.set_zoom_blocked(false)
	_update_inventory_hud()


func _on_merchant_visibility_changed() -> void:
	if not merchant_window.visible and not _active_merchant_id.is_empty():
		_close_merchant()


func _on_merchant_value_inspected(item_id: String, unit_price: int, stock_quantity: int) -> void:
	var item_name: String = str(ITEM_DISPLAY_NAMES.get(item_id, item_id.replace("_", " ").capitalize()))
	var message := "%s • %d coins each • %d in stock" % [item_name, unit_price, stock_quantity]
	status_label.text = message
	_append_game_message(message)


func _update_merchant_proximity(player_position: Vector3) -> void:
	var merchant_id: String = _active_merchant_id if not _active_merchant_id.is_empty() else _pending_merchant_id
	if merchant_id.is_empty():
		return
	var state: Dictionary = _merchant_states.get(merchant_id, {}) as Dictionary
	var position_data: Variant = state.get("position", {})
	if typeof(position_data) != TYPE_DICTIONARY:
		_close_merchant()
		return
	var coordinates := position_data as Dictionary
	var merchant_position := Vector3(
		float(coordinates.get("x", 0.0)),
		float(coordinates.get("y", 0.0)),
		float(coordinates.get("z", 0.0)),
	)
	if player_position.distance_to(merchant_position) <= float(state.get("range", 3.0)):
		if _active_merchant_id.is_empty():
			_open_merchant(merchant_id)
	elif not _active_merchant_id.is_empty():
		_close_merchant()


func _request_merchant_sale(inventory_slot: int, quantity: int = 1) -> void:
	if _active_merchant_id.is_empty() or _player_defeated:
		return
	if network.send_merchant_sell(_next_merchant_sequence, inventory_slot, quantity):
		_next_merchant_sequence += 1
		status_label.text = "Selling %d item%s…" % [quantity, "" if quantity == 1 else "s"]


func _request_merchant_purchase(item_id: String, instance_id: String, quantity: int = 1) -> void:
	if _active_merchant_id.is_empty() or _player_defeated:
		return
	if network.send_merchant_buy(_next_merchant_sequence, item_id, instance_id, quantity):
		_next_merchant_sequence += 1
		status_label.text = "Buying %d item%s…" % [quantity, "" if quantity == 1 else "s"]


func _open_bank(chest_id: String) -> void:
	if chest_id != _active_bank_chest_id:
		sound_effects.play_cue(&"chest_open")
	_clear_item_use()
	_active_bank_chest_id = chest_id
	_pending_bank_chest_id = ""
	camera_rig.set_zoom_blocked(true)
	if _is_test_supply_chest(chest_id):
		_show_inventory_tab()
		_update_test_supply_hud(true)
		_position_bank_beside_inventory()
		_update_inventory_hud()
		status_label.text = "Test supply chest opened"
		return
	_show_inventory_tab()
	_bank_window.show_personal(
		_bank_items, _bank_capacity, _bank_next_expansion_cost, _inventory_quantity("coins"),
	)
	_position_bank_beside_inventory()
	_update_inventory_hud()
	status_label.text = "Bank opened"


func _is_test_supply_chest(chest_id: String) -> bool:
	return chest_id.begins_with(TEST_SUPPLY_CHEST_PREFIX) and chest_id.ends_with("_chest")


func _close_bank() -> void:
	_active_bank_chest_id = ""
	_pending_bank_chest_id = ""
	bank_hud.visible = false
	camera_rig.set_zoom_blocked(false)
	if _bank_withdraw_controls != null:
		_bank_withdraw_controls.dismiss()
	_bank_dragging = false


func _on_bank_header_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	var mouse_event := event as InputEventMouseButton
	if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
		return
	_bank_dragging = true
	_bank_has_user_position = true
	_bank_drag_pointer_start = get_viewport().get_mouse_position()
	_bank_drag_position_start = bank_hud.global_position
	if _bank_withdraw_controls != null:
		_bank_withdraw_controls.dismiss()
	bank_header.accept_event()


func _input(event: InputEvent) -> void:
	if auth_gate.visible:
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_TAB:
			_set_chat_input_active(not chat_input.has_focus())
			get_viewport().set_input_as_handled()
			return
	if not _bank_dragging:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and not mouse_event.pressed:
			_bank_dragging = false
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var pointer_delta := get_viewport().get_mouse_position() - _bank_drag_pointer_start
		_set_bank_screen_position(_bank_drag_position_start + pointer_delta)
		get_viewport().set_input_as_handled()


func _position_bank_beside_inventory() -> void:
	if _bank_has_user_position:
		_set_bank_screen_position(bank_hud.global_position)
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var bank_position := Vector2(
		inventory_hud.global_position.x - bank_hud.size.x - 16.0,
		(viewport_size.y - bank_hud.size.y) * 0.5,
	)
	_set_bank_screen_position(bank_position)


func _set_bank_screen_position(requested_position: Vector2) -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var maximum_position := Vector2(
		maxf(0.0, viewport_size.x - bank_hud.size.x),
		maxf(0.0, viewport_size.y - bank_hud.size.y),
	)
	bank_hud.global_position = requested_position.clamp(Vector2.ZERO, maximum_position)


func _update_bank_proximity(player_position: Vector3) -> void:
	if not _combat_target.is_empty():
		if bank_hud.visible or not _pending_bank_chest_id.is_empty() or not _active_bank_chest_id.is_empty():
			_close_bank()
		return
	var chest_id: String = _active_bank_chest_id if not _active_bank_chest_id.is_empty() else _pending_bank_chest_id
	if chest_id.is_empty():
		return
	var chest: Dictionary = _bank_chest_states.get(chest_id, {}) as Dictionary
	var chest_position_value: Variant = chest.get("position", {})
	if typeof(chest_position_value) != TYPE_DICTIONARY:
		_close_bank()
		return
	var coordinates: Dictionary = chest_position_value
	var chest_position := Vector3(
		float(coordinates.get("x", 0.0)),
		float(coordinates.get("y", 0.0)),
		float(coordinates.get("z", 0.0)),
	)
	var interaction_range: float = float(chest.get("range", 2.5))
	if player_position.distance_to(chest_position) <= interaction_range:
		if _active_bank_chest_id.is_empty():
			_open_bank(chest_id)
	elif not _active_bank_chest_id.is_empty():
		_close_bank()


func _test_supply_items() -> Array[Dictionary]:
	var supplies: Array[Dictionary] = []
	var chest: Dictionary = _bank_chest_states.get(_active_bank_chest_id, {}) as Dictionary
	var chest_position_data: Variant = chest.get("position", {})
	if typeof(chest_position_data) != TYPE_DICTIONARY:
		return supplies
	var chest_coordinates := chest_position_data as Dictionary
	var chest_position := Vector3(
		float(chest_coordinates.get("x", 0.0)),
		float(chest_coordinates.get("y", 0.0)),
		float(chest_coordinates.get("z", 0.0)),
	)
	for drop_id: String in _drop_states.keys():
		var state: Dictionary = _drop_states.get(drop_id, {}) as Dictionary
		var position_data: Variant = state.get("position", {})
		if typeof(position_data) != TYPE_DICTIONARY:
			continue
		var coordinates := position_data as Dictionary
		var position := Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		)
		if position.distance_to(chest_position) > 0.1:
			continue
		supplies.append({
			"drop_id": drop_id,
			"item_id": str(state.get("item_id", "item")),
			"quantity": int(state.get("quantity", 1)),
		})
	supplies.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("item_id", "")) < str(right.get("item_id", ""))
	)
	return supplies


func _update_test_supply_hud(force: bool = false) -> void:
	if not _is_test_supply_chest(_active_bank_chest_id):
		return
	if not bank_hud.visible and not force:
		return
	var chest: Dictionary = _bank_chest_states.get(_active_bank_chest_id, {}) as Dictionary
	var supplies := _test_supply_items()
	_bank_window.show_test_supply(
		_active_bank_chest_id, str(chest.get("name", "Test Supply Chest")), supplies, force,
	)


func _take_test_supply(drop_id: String) -> void:
	var drop_view := _drop_views.get(drop_id) as LootDrop
	if drop_view == null or not is_instance_valid(drop_view):
		status_label.text = "That test supply is no longer available"
		return
	_request_pickup_drop(drop_id, drop_view.global_position)


func _open_crafting_menu(spot_id: String, spot_position: Vector3, station: String, screen_position: Vector2) -> void:
	_selected_station_id = spot_id
	_selected_station_position = spot_position
	if station in ["cooking", "smelting", "forging", "debug_skills"]:
		var local_view: PlayerView = _player_views.get(_local_player_id)
		var interaction_range: float = float(
			(_gathering_states.get(spot_id, {}) as Dictionary).get("range", 2.5)
		)
		if local_view != null and local_view.global_position.distance_to(spot_position) > interaction_range:
			_pending_crafting_station_id = spot_id
			_pending_crafting_station = station
			_pending_crafting_position = spot_position
			_pending_crafting_range = interaction_range
			var offset: Vector3 = local_view.global_position - spot_position
			offset.y = 0.0
			if offset.is_zero_approx():
				offset = Vector3.RIGHT
			var destination: Vector3 = spot_position + offset.normalized() * maxf(0.1, interaction_range - 0.3)
			destination.y = spot_position.y
			if network.send_move(_next_sequence, destination):
				_next_sequence += 1
				status_label.text = "Walking to the %s…" % _crafting_station_name(station)
			else:
				_pending_crafting_station_id = ""
			return
		_pending_crafting_station_id = ""
		_open_crafting_station_window(station)
		return
	_crafting_menu.clear()
	_crafting_menu_actions.clear()
	var recipes: Array = _recipes_for_station(station)
	var altar_recipe: String = str((_gathering_states.get(spot_id, {}) as Dictionary).get("recipe_id", ""))
	for recipe_index: int in recipes.size():
		var recipe: Dictionary = recipes[recipe_index]
		var required_altar_recipe: String = str(recipe.get("altar_recipe", ""))
		if not required_altar_recipe.is_empty() and required_altar_recipe != altar_recipe:
			continue
		_crafting_menu.add_item(
			"%s  •  %s  •  Lv %d" % [recipe["name"], recipe["inputs"], recipe["level"]],
			recipe_index,
		)
		_crafting_menu_actions[recipe_index] = {"recipe_id": str(recipe["id"]), "instance_id": ""}
	_crafting_menu.position = Vector2i(screen_position)
	_crafting_menu.popup()


func _crafting_station_name(station: String) -> String:
	match station:
		"forging": return "anvil"
		"smelting": return "furnace"
		"debug_skills": return "test skill shrine"
		_: return "cooking range"


func _open_crafting_station_window(station: String) -> void:
	if station in ["cooking", "smelting", "forging"]:
		_active_crafting_station_id = _selected_station_id
		_active_crafting_position = _selected_station_position
		_active_crafting_range = float(
			(_gathering_states.get(_selected_station_id, {}) as Dictionary).get("range", 2.5)
		)
	match station:
		"forging": _open_smithing_window()
		"smelting": _open_smelting_window()
		"cooking": _open_cooking_window()
		"debug_skills": _open_debug_skill_window()


func _update_crafting_station_proximity(player_position: Vector3) -> void:
	if not _active_crafting_station_id.is_empty():
		if _production_windows == null or not _production_windows.has_visible_station():
			_clear_active_crafting_station()
		elif player_position.distance_to(_active_crafting_position) > _active_crafting_range:
			_close_active_crafting_station()
	if _pending_crafting_station_id.is_empty():
		return
	if player_position.distance_to(_pending_crafting_position) > _pending_crafting_range:
		return
	var station: String = _pending_crafting_station
	_pending_crafting_station_id = ""
	_pending_crafting_station = ""
	var local_view: PlayerView = _player_views.get(_local_player_id)
	if local_view != null:
		local_view.stop_prediction()
	if network.send_move(_next_sequence, player_position):
		_next_sequence += 1
	_open_crafting_station_window(station)


func _close_active_crafting_station() -> void:
	if _production_windows != null:
		_production_windows.close_stations()
	_clear_active_crafting_station()


func _clear_active_crafting_station() -> void:
	_active_crafting_station_id = ""
	_active_crafting_position = Vector3.ZERO
	_active_crafting_range = 0.0


func _open_cooking_window() -> void:
	_sync_production_windows()
	_production_windows.show_station("cooking")


func _open_smelting_window() -> void:
	_sync_production_windows()
	_production_windows.show_station("smelting")


func _open_smithing_window() -> void:
	_sync_production_windows()
	_production_windows.show_station("forging")


func _sync_production_windows() -> void:
	var recipes := _production_recipes.duplicate(true)
	for station: String in ["cooking", "smelting", "forging"]:
		if not recipes.has(station):
			recipes[station] = _recipes_for_station(station)
	_production_windows.update_data(recipes, _skill_progress, _inventory_items)


func _on_production_requested(_station: String, recipe_id: String, instance_id: String, quantity: int) -> void:
	_request_gather(_selected_station_id, _selected_station_position, recipe_id, instance_id, quantity)


func _recipes_for_station(station: String) -> Array:
	var authoritative: Variant = _production_recipes.get(station, [])
	if typeof(authoritative) == TYPE_ARRAY and not (authoritative as Array).is_empty():
		return authoritative as Array
	var local_recipes: Variant = CRAFTING_RECIPES.get(station, [])
	return local_recipes as Array if typeof(local_recipes) == TYPE_ARRAY else []


func _has_crafting_station(station: String) -> bool:
	return station == "debug_skills" or _production_recipes.has(station) or CRAFTING_RECIPES.has(station)


func _format_recipe_costs(costs: Array, separator: String) -> String:
	var labels: PackedStringArray = []
	for cost_data: Variant in costs:
		if typeof(cost_data) != TYPE_DICTIONARY:
			continue
		var cost := cost_data as Dictionary
		var item_id: String = str(cost.get("item_id", ""))
		var quantity: int = int(cost.get("quantity", 0))
		if item_id.is_empty() or quantity < 1:
			continue
		var item_name: String = str(ITEM_DISPLAY_NAMES.get(item_id, item_id.replace("_", " ").capitalize()))
		labels.append("%d %s" % [quantity, item_name])
	return separator.join(labels)


func _maximum_production_batches(costs: Array) -> int:
	if costs.is_empty():
		return 0
	var maximum: int = 2_147_483_647
	for cost_data: Variant in costs:
		if typeof(cost_data) != TYPE_DICTIONARY:
			return 0
		var cost := cost_data as Dictionary
		var item_id: String = str(cost.get("item_id", ""))
		var quantity: int = int(cost.get("quantity", 0))
		if item_id.is_empty() or quantity < 1:
			return 0
		maximum = mini(maximum, floori(float(_inventory_quantity(item_id)) / float(quantity)))
	return maximum


func _open_brewing_window(starting_item_id: String = "") -> void:
	_sync_brewing_ui()
	_brewing_ui.show_for_item(starting_item_id)


func _sync_brewing_ui() -> void:
	if _brewing_ui != null:
		_brewing_ui.update_data(_inventory_items, _brew_pending, _brew_remaining)


func _request_brew(item_ids: Array[String], quantity: int, maximum_available: int) -> void:
	if _brew_pending:
		return
	if network.send_brew(_next_brew_sequence, item_ids, quantity):
		_next_brew_sequence += 1
		_brew_pending = true
		_brew_remaining = mini(maximum_available, 10) if quantity == 0 else quantity
		_sync_brewing_ui()


func _open_fletching_window(starting_item_id: String = "") -> void:
	_sync_fletching_ui()
	_fletching_ui.show_for_item(starting_item_id)


func _is_fletching_input(item_id: String) -> bool:
	return _fletching_ui != null and _fletching_ui.is_item_input(item_id)


func _sync_fletching_ui() -> void:
	if _fletching_ui == null:
		return
	var fletching_level: int = int((_skill_progress.get("fletching", {}) as Dictionary).get("level", 1))
	_fletching_ui.update_data(
		_recipes_for_station("fletching"),
		_inventory_items,
		fletching_level,
		_fletch_pending,
		_fletch_remaining,
	)


func _play_fletching_completion_feedback(item_id: String) -> String:
	var recipe: Dictionary = _fletching_ui.recipe_for_reward(item_id)
	if recipe.is_empty():
		return ""
	var quantity: int = int(recipe.get("reward_quantity", 1))
	var item_name: String = str(ITEM_DISPLAY_NAMES.get(item_id, item_id.replace("_", " ").capitalize()))
	if item_id == "arrow_shafts" or item_id.begins_with("unstrung_"):
		sound_effects.play_action(&"fletching_cut")
	elif item_id.ends_with("shortbow"):
		sound_effects.play_action(&"fletching_string")
	else:
		sound_effects.play_action(&"fletching_assemble")
	return "Produced %d %s" % [quantity, item_name]


func _request_fletch(recipe_id: String, quantity: int, maximum_available: int) -> void:
	if _fletch_pending:
		return
	if network.send_fletch(_next_fletch_sequence, recipe_id, quantity):
		_next_fletch_sequence += 1
		_fletch_pending = true
		_fletch_remaining = mini(maximum_available, 10) if quantity == 0 else quantity
		_sync_fletching_ui()


func _on_crafting_recipe_selected(menu_id: int) -> void:
	var action: Dictionary = _crafting_menu_actions.get(menu_id, {}) as Dictionary
	var recipe_id: String = str(action.get("recipe_id", ""))
	var instance_id: String = str(action.get("instance_id", ""))
	if recipe_id.is_empty() or _selected_station_id.is_empty():
		return
	_request_gather(_selected_station_id, _selected_station_position, recipe_id, instance_id)


func _open_world_context_menu(screen_position: Vector2) -> void:
	_clear_item_use()
	for child: Node in _world_context_rows.get_children():
		_world_context_rows.remove_child(child)
		child.queue_free()
	_context_menu_actions.clear()
	var next_menu_id: int = 0
	var merchant_hit: Dictionary = _merchant_at_screen_position(screen_position)
	if not merchant_hit.is_empty():
		var merchant_id: String = str(merchant_hit.get("merchant_id", ""))
		var merchant_state: Dictionary = _merchant_states.get(merchant_id, {}) as Dictionary
		_add_world_context_action("Trade", str(merchant_state.get("name", "Shopkeeper")), next_menu_id)
		_context_menu_actions[next_menu_id] = {
			"type": "open_merchant",
			"merchant_id": merchant_id,
			"position": merchant_hit.get("position", Vector3.ZERO),
			"range": float(merchant_hit.get("range", 3.0)),
		}
		next_menu_id += 1
	var bank_hit: Dictionary = _bank_at_screen_position(screen_position)
	if not bank_hit.is_empty():
		var chest_id: String = str(bank_hit.get("chest_id", ""))
		var chest_state: Dictionary = _bank_chest_states.get(chest_id, {}) as Dictionary
		var chest_name: String = str(chest_state.get("name", "Chest"))
		_add_world_context_action("Open", chest_name, next_menu_id)
		_context_menu_actions[next_menu_id] = {
			"type": "open_chest",
			"chest_id": chest_id,
			"position": bank_hit.get("position", Vector3.ZERO),
			"range": float(bank_hit.get("range", 2.5)),
		}
		next_menu_id += 1

	var gathering_hit: Dictionary = _gathering_at_screen_position(screen_position)
	if str(gathering_hit.get("station", "")) == "prayer_altar":
		if next_menu_id > 0:
			_add_world_context_separator()
		var spot_id: String = str(gathering_hit.get("spot_id", ""))
		var spot_position: Vector3 = gathering_hit.get("position", Vector3.ZERO) as Vector3
		var altar_recipe: String = str((_gathering_states.get(spot_id, {}) as Dictionary).get("recipe_id", ""))
		var altar_actions: Array[Dictionary] = [
			{"verb": "Restore", "target": "Prayer", "recipe_id": "restore_prayer"},
			{"verb": "Sacrifice", "target": "All Bones", "recipe_id": "sacrifice_bones"},
		]
		if altar_recipe == "adopt_common_litany":
			altar_actions.append({"verb": "Adopt", "target": "Common Litany", "recipe_id": altar_recipe})
		elif altar_recipe == "adopt_war_covenant":
			altar_actions.append({"verb": "Adopt", "target": "War Covenant", "recipe_id": altar_recipe})
		for altar_action: Dictionary in altar_actions:
			_add_world_context_action(str(altar_action["verb"]), str(altar_action["target"]), next_menu_id)
			_context_menu_actions[next_menu_id] = {
				"type": "altar",
				"spot_id": spot_id,
				"position": spot_position,
				"recipe_id": str(altar_action["recipe_id"]),
			}
			next_menu_id += 1
	elif not gathering_hit.is_empty():
		if next_menu_id > 0:
			_add_world_context_separator()
		var spot_name: String = str(gathering_hit.get("name", "Resource"))
		var skill: String = str(gathering_hit.get("skill", ""))
		var station: String = str(gathering_hit.get("station", ""))
		if station == "runecrafting":
			var rune_target: String = spot_name.trim_suffix(" Altar")
			if rune_target.ends_with(" Rune"):
				rune_target += "s"
			var batch_options: Array[Dictionary] = [
				{"verb": "Craft 1", "quantity": 1},
				{"verb": "Craft X", "quantity": -1},
				{"verb": "Craft All", "quantity": 0},
			]
			for option: Dictionary in batch_options:
				_add_world_context_action(str(option["verb"]), rune_target, next_menu_id)
				_context_menu_actions[next_menu_id] = {
					"type": "production_batch",
					"station": station,
					"spot_id": str(gathering_hit.get("spot_id", "")),
					"position": gathering_hit.get("position", Vector3.ZERO),
					"recipe_id": str(gathering_hit.get("recipe_id", "")),
					"quantity": int(option["quantity"]),
				}
				next_menu_id += 1
		else:
			var action_verb: String
			var action_target: String
			match station:
				"smelting": action_verb = "Smelt"; action_target = spot_name
				"forging": action_verb = "Smith"; action_target = spot_name
				"cooking": action_verb = "Cook"; action_target = spot_name
				"fishing": action_verb = "Fish"; action_target = spot_name
				_:
					match skill:
						"mining": action_verb = "Mine"; action_target = spot_name
						"woodcutting": action_verb = "Chop down"; action_target = spot_name
						"agility": action_verb = "Cross"; action_target = spot_name
						_: action_verb = "Use"; action_target = spot_name
			_add_world_context_action(action_verb, action_target, next_menu_id)
			_context_menu_actions[next_menu_id] = {
			"type": "station" if _has_crafting_station(station) and station != "fishing" else "gather",
				"spot_id": str(gathering_hit.get("spot_id", "")),
				"position": gathering_hit.get("position", Vector3.ZERO),
				"station": station,
				"recipe_id": str(gathering_hit.get("recipe_id", "")),
				"screen_position": screen_position,
			}
			next_menu_id += 1

	var target_id: String = _target_id_at_screen_position(screen_position)
	if not target_id.is_empty():
		if next_menu_id > 0:
			_add_world_context_separator()
		var target_state: Dictionary = _target_states.get(target_id, {})
		var target_name: String = str(target_state.get(
			"name", "Player" if _remote_player_states.has(target_id) else target_id.capitalize(),
		))
		_add_world_context_action("Attack", target_name, next_menu_id)
		_context_menu_actions[next_menu_id] = {"type": "attack", "target_id": target_id}
		next_menu_id += 1

	var loot_candidates: Array[Dictionary] = _loot_near_screen_position(screen_position)
	if next_menu_id > 0 and not loot_candidates.is_empty():
		_add_world_context_separator()
	var visible_loot_count: int = mini(loot_candidates.size(), CONTEXT_LOOT_ITEM_LIMIT)
	for loot_index: int in range(visible_loot_count):
		var candidate: Dictionary = loot_candidates[loot_index]
		var quantity: int = int(candidate.get("quantity", 1))
		var item_name: String = IconCatalog.item_display_name(str(candidate.get("item_id", "Item")))
		var target_label: String = item_name
		if quantity > 1:
			target_label += " ×%d" % quantity
		_add_world_context_action("Take", target_label, next_menu_id)
		_context_menu_actions[next_menu_id] = {
			"type": "take",
			"drop_id": str(candidate.get("drop_id", "")),
		}
		next_menu_id += 1

	if _context_menu_actions.is_empty():
		return
	var menu_height: int = 24 + maxi(0, _world_context_rows.get_child_count() - 1) * 6
	for child: Control in _world_context_rows.get_children():
		menu_height += 10 if child is HSeparator else 48
	_world_context_menu.popup(Rect2i(Vector2i(screen_position), Vector2i(280, menu_height)))


func _add_world_context_action(verb: String, target: String, menu_id: int, row_width: float = 260.0) -> void:
	var row := Button.new()
	row.custom_minimum_size = Vector2(row_width, 44)
	row.focus_mode = Control.FOCUS_NONE
	row.text = ""
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0, 0, 0, 0)
	normal_style.content_margin_left = 16
	normal_style.content_margin_top = 8
	normal_style.content_margin_right = 16
	normal_style.content_margin_bottom = 8
	row.add_theme_stylebox_override("normal", normal_style)
	row.add_theme_stylebox_override("focus", normal_style)
	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(1.0, 1.0, 1.0, 0.08)
	row.add_theme_stylebox_override("hover", hover_style)
	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(1.0, 0.78, 0.22, 0.12)
	row.add_theme_stylebox_override("pressed", pressed_style)
	row.pressed.connect(_on_world_context_action.bind(menu_id))
	var labels := HBoxContainer.new()
	labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	labels.offset_left = 16
	labels.offset_top = 8
	labels.offset_right = -16
	labels.offset_bottom = -8
	labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_theme_constant_override("separation", 5)
	row.add_child(labels)
	var verb_label := Label.new()
	verb_label.text = verb
	verb_label.add_theme_color_override("font_color", Color(0.9, 0.68, 0.16, 1.0))
	verb_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_child(verb_label)
	var target_label := Label.new()
	target_label.text = target
	target_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	target_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	target_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.add_child(target_label)
	_world_context_rows.add_child(row)


func _add_world_context_separator() -> void:
	var separator := HSeparator.new()
	separator.custom_minimum_size.y = 6
	separator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_context_rows.add_child(separator)


func _bank_at_screen_position(screen_position: Vector2) -> Dictionary:
	var ray_origin: Vector3 = camera.project_ray_origin(screen_position)
	var ray_end: Vector3 = ray_origin + camera.project_ray_normal(screen_position) * RAY_LENGTH
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collision_mask = BANK_COLLISION_MASK
	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return {}
	var body := result.get("collider") as CollisionObject3D
	if body == null or not body.has_meta(&"bank_chest_id"):
		return {}
	return {
		"chest_id": str(body.get_meta(&"bank_chest_id")),
		"position": body.global_position,
		"range": float(body.get_meta(&"bank_range", 2.5)),
	}


func _merchant_at_screen_position(screen_position: Vector2) -> Dictionary:
	var ray_origin: Vector3 = camera.project_ray_origin(screen_position)
	var ray_end: Vector3 = ray_origin + camera.project_ray_normal(screen_position) * RAY_LENGTH
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collision_mask = MERCHANT_COLLISION_MASK
	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return {}
	var body := result.get("collider") as CollisionObject3D
	if body == null or not body.has_meta(&"merchant_id"):
		return {}
	return {
		"merchant_id": str(body.get_meta(&"merchant_id")),
		"position": body.global_position,
		"range": float(body.get_meta(&"merchant_range", 3.0)),
	}


func _gathering_at_screen_position(screen_position: Vector2) -> Dictionary:
	var ray_origin: Vector3 = camera.project_ray_origin(screen_position)
	var ray_end: Vector3 = ray_origin + camera.project_ray_normal(screen_position) * RAY_LENGTH
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collision_mask = GATHERING_COLLISION_MASK
	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return {}
	var body := result.get("collider") as CollisionObject3D
	if body == null or not body.has_meta(&"gathering_spot_id"):
		return {}
	var spot_id: String = str(body.get_meta(&"gathering_spot_id"))
	var spot_state: Dictionary = _gathering_states.get(spot_id, {}) as Dictionary
	return {
		"spot_id": spot_id,
		"position": body.global_position,
		"station": str(spot_state.get("station", "")),
		"skill": str(spot_state.get("skill", "")),
		"name": str(spot_state.get("name", spot_id.capitalize())),
		"recipe_id": str(spot_state.get("recipe_id", "")),
	}


func _target_id_at_screen_position(screen_position: Vector2) -> String:
	var ray_origin: Vector3 = camera.project_ray_origin(screen_position)
	var ray_end: Vector3 = ray_origin + camera.project_ray_normal(screen_position) * RAY_LENGTH
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collision_mask = TARGET_COLLISION_MASK
	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return ""
	var body := result.get("collider") as CollisionObject3D
	if body == null or not body.has_meta(&"combat_target_id"):
		return ""
	return str(body.get_meta(&"combat_target_id"))


func _loot_near_screen_position(screen_position: Vector2) -> Array[Dictionary]:
	var candidates: Array[Dictionary] = []
	for drop_id: String in _drop_views.keys():
		var view := _drop_views.get(drop_id) as LootDrop
		if view == null or not is_instance_valid(view) or camera.is_position_behind(view.global_position):
			continue
		var state: Dictionary = _drop_states.get(drop_id, {})
		if bool(state.get("infinite", false)):
			continue
		var projected_position: Vector2 = camera.unproject_position(view.global_position + Vector3.UP * 0.35)
		var screen_distance: float = projected_position.distance_to(screen_position)
		if screen_distance > CONTEXT_LOOT_RADIUS_PIXELS:
			continue
		candidates.append({
			"drop_id": drop_id,
			"item_id": str(state.get("item_id", "item")),
			"quantity": int(state.get("quantity", 1)),
			"screen_distance": screen_distance,
		})
	candidates.sort_custom(_context_loot_candidate_before)
	return candidates


func _context_loot_candidate_before(left: Dictionary, right: Dictionary) -> bool:
	var left_distance: float = float(left.get("screen_distance", INF))
	var right_distance: float = float(right.get("screen_distance", INF))
	if not is_equal_approx(left_distance, right_distance):
		return left_distance < right_distance
	var left_id: String = str(left.get("drop_id", ""))
	var right_id: String = str(right.get("drop_id", ""))
	if _drop_sequence(left_id) != _drop_sequence(right_id):
		return _drop_sequence(left_id) > _drop_sequence(right_id)
	var left_name: String = str(left.get("item_id", ""))
	var right_name: String = str(right.get("item_id", ""))
	if left_name != right_name:
		return left_name < right_name
	return left_id > right_id


func _on_world_context_action(menu_id: int) -> void:
	_world_context_menu.hide()
	var action: Dictionary = _context_menu_actions.get(menu_id, {})
	match str(action.get("type", "")):
		"open_merchant":
			_request_open_merchant(
				str(action.get("merchant_id", "")),
				action.get("position", Vector3.ZERO) as Vector3,
				float(action.get("range", 3.0)),
			)
		"open_chest":
			_request_open_bank(
				str(action.get("chest_id", "")),
				action.get("position", Vector3.ZERO) as Vector3,
				float(action.get("range", 2.5)),
			)
		"altar":
			_request_gather(
				str(action.get("spot_id", "")),
				action.get("position", Vector3.ZERO) as Vector3,
				str(action.get("recipe_id", "")),
			)
		"station":
			_open_crafting_menu(
				str(action.get("spot_id", "")),
				action.get("position", Vector3.ZERO) as Vector3,
				str(action.get("station", "")),
				action.get("screen_position", Vector2.ZERO) as Vector2,
			)
		"gather":
			_request_gather(
				str(action.get("spot_id", "")),
				action.get("position", Vector3.ZERO) as Vector3,
				str(action.get("recipe_id", "")),
			)
		"production_batch":
			_selected_station_id = str(action.get("spot_id", ""))
			_selected_station_position = action.get("position", Vector3.ZERO) as Vector3
			var quantity: int = int(action.get("quantity", 0))
			_production_windows.request_batch(
				str(action.get("station", "")),
				str(action.get("recipe_id", "")),
				quantity,
			)
		"attack":
			var target_id: String = str(action.get("target_id", ""))
			var target_view := _target_views.get(target_id) as TargetDummy
			if target_view != null and is_instance_valid(target_view):
				_request_engage_target(target_id, target_view.global_position)
		"take":
			var drop_id: String = str(action.get("drop_id", ""))
			var drop_view := _drop_views.get(drop_id) as LootDrop
			if drop_view != null and is_instance_valid(drop_view):
				_request_pickup_drop(drop_id, drop_view.global_position)
func _open_inventory_context_menu(slot: int, screen_position: Vector2) -> void:
	if _player_defeated or bank_hud.visible or (
		_ammunition_pouch_window != null and _ammunition_pouch_window.visible
	) or (
		_rune_pouch_window != null and _rune_pouch_window.visible
	):
		return
	var item := _inventory_item_at_slot(slot)
	if item.is_empty():
		return
	var item_id: String = str(item.get("item_id", ""))
	var quantity: int = int(item.get("quantity", 1))
	var item_name: String = str(ITEM_DISPLAY_NAMES.get(item_id, item_id.capitalize()))
	var inventory_action: String = _inventory_action_for_item(item_id)
	var consumable: Dictionary = CONSUMABLE_ITEMS.get(item_id, {}) as Dictionary
	var sell_price: int = int(item.get("sell_price", 0)) if not _active_merchant_id.is_empty() else 0
	_inventory_context_menu.open_menu(
		slot, screen_position, item_name, quantity, inventory_action,
		consumable.get("cooldown_group", "") == "food", sell_price,
		_active_spellbook == "standard" and int(item.get("alchemy_coins", 0)) > 0 and not _protected_inventory_slots.has(slot),
	)


func _on_inventory_context_action(inventory_slot: int, action_kind: String) -> void:
	var item := _inventory_item_at_slot(inventory_slot)
	if item.is_empty() or _player_defeated:
		return
	var item_id: String = str(item.get("item_id", ""))
	var instance_id: String = str(item.get("instance_id", ""))
	_clear_item_use()
	if action_kind == "alchemy":
		_open_alchemy()
		_alchemy_window.select_slot(inventory_slot)
		return
	if action_kind == InventoryContextMenu.ACTION_USE:
		_select_item_for_use(item_id, instance_id, inventory_slot)
		return
	if action_kind == InventoryContextMenu.ACTION_DROP:
		_request_drop_item(item_id, instance_id, inventory_slot)
		return
	if action_kind == InventoryContextMenu.ACTION_PRIMARY:
		_on_inventory_item_pressed(
			item_id, instance_id, _inventory_action_for_item(item_id), inventory_slot,
		)


func _top_loot_hit(ray_origin: Vector3, ray_end: Vector3) -> Dictionary:
	var excluded: Array[RID] = []
	var best_hit: Dictionary = {}
	var best_distance_squared: float = INF
	var best_drop_id: String = ""
	for _index: int in range(32):
		var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
		query.collision_mask = LOOT_COLLISION_MASK
		query.exclude = excluded
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			break
		var body := hit.get("collider") as CollisionObject3D
		if body == null:
			break
		excluded.append(body.get_rid())
		if not body.has_meta(&"drop_id"):
			continue
		var hit_position: Vector3 = hit.get("position", body.global_position)
		var distance_squared: float = ray_origin.distance_squared_to(hit_position)
		var drop_id: String = str(body.get_meta(&"drop_id"))
		if distance_squared < best_distance_squared or (
			is_equal_approx(distance_squared, best_distance_squared) and _drop_is_newer(drop_id, best_drop_id)
		):
			best_hit = hit
			best_distance_squared = distance_squared
			best_drop_id = drop_id
	return best_hit


func _can_predict_directly(
	local_view: PlayerView,
	destination: Vector3,
	clicked_body: CollisionObject3D,
) -> bool:
	if clicked_body == null:
		return false
	if clicked_body.name != &"GroundBody" and clicked_body.name != &"UpperFloorBody":
		return false

	var clearance := Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(
		local_view.global_position + clearance,
		destination + clearance,
	)
	query.collision_mask = _active_collision_mask()
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _play_interaction_click_feedback(screen_position: Vector2) -> void:
	interaction_click_marker.play_at(screen_position, Color(0.78, 0.32, 1.0))


func _play_movement_click_feedback(screen_position: Vector2) -> void:
	interaction_click_marker.play_at(screen_position, Color(1.0, 0.78, 0.08))


func _request_equip(item_id: String, instance_id: String = "") -> void:
	if _player_defeated:
		return
	var equipment_pending: bool = _last_equipment_sequence < _next_equipment_sequence - 1
	if equipment_pending:
		return
	if _is_item_equipped(item_id, instance_id):
		_request_unequip(item_id, instance_id)
		return
	if network.send_equip_item(_next_equipment_sequence, item_id, instance_id):
		_queued_item = item_id
		_queued_instance_id = instance_id
		_queued_unequip = false
		_next_equipment_sequence += 1
		_update_combat_hud()
		_update_inventory_hud()


func _request_unequip(item_id: String, instance_id: String = "") -> bool:
	if _player_defeated or not _is_item_equipped(item_id, instance_id):
		return false
	var equipment_pending: bool = _last_equipment_sequence < _next_equipment_sequence - 1
	if equipment_pending:
		return false
	if network.send_unequip_item(_next_equipment_sequence, item_id, instance_id):
		_queued_item = item_id
		_queued_instance_id = instance_id
		_queued_unequip = true
		_next_equipment_sequence += 1
		_update_combat_hud()
		_update_inventory_hud()
		_update_equipment_hud()
		return true
	return false


func _is_item_equipped(item_id: String, instance_id: String = "") -> bool:
	if item_id == _equipped_weapon:
		return instance_id.is_empty() or instance_id == _equipped_weapon_instance_id
	if item_id == _equipped_spellbook:
		return true
	if str(ARMOUR_SLOTS.get(item_id, "")) == "ring":
		for payload: Variant in _ring_rack_items:
			if typeof(payload) != TYPE_DICTIONARY:
				continue
			var ring: Dictionary = payload as Dictionary
			if str(ring.get("item_id", "")) == item_id and (
				instance_id.is_empty() or str(ring.get("instance_id", "")) == instance_id
			):
				return true
		return false
	var armour_slot: String = str(ARMOUR_SLOTS.get(item_id, ""))
	return not armour_slot.is_empty() and str(_equipped_armour.get(armour_slot, "")) == item_id and (
		instance_id.is_empty() or instance_id == str(_equipped_armour_instances.get(armour_slot, ""))
	)


func _inventory_action_for_item(item_id: String) -> String:
	if AMMUNITION_ITEMS.has(item_id):
		return "ammunition"
	if RUNE_ITEMS.has(item_id):
		return "rune"
	if item_id == "tinderbox":
		return "use"
	if str(ARMOUR_SLOTS.get(item_id, "")) == "ring":
		return "ring"
	if EQUIPMENT_ICONS.has(item_id) or ARMOUR_SLOTS.has(item_id) or _spellbook_items.has(item_id):
		return "equip"
	if CONSUMABLE_ITEMS.has(item_id):
		return "consume"
	if BREWING_INGREDIENTS.has(item_id):
		return "brew"
	if _is_fletching_input(item_id):
		return "fletch"
	if UNCUT_GEMS.has(item_id):
		return "cut_gem"
	return "use"


func _on_inventory_item_pressed(
	item_id: String,
	instance_id: String,
	action: String,
	inventory_slot: int = -1,
) -> void:
	if _player_defeated:
		return
	if bank_hud.visible:
		return
	if Input.is_key_pressed(KEY_SHIFT):
		_clear_item_use()
		var equipment_pending: bool = _last_equipment_sequence < _next_equipment_sequence - 1
		if equipment_pending and _queued_item == item_id:
			return
		if _is_item_equipped(item_id, instance_id):
			if not _spellbook_items.has(item_id):
				return
			if _request_unequip(item_id, instance_id):
				_queued_drop_after_unequip = item_id
		else:
			_request_drop_item(item_id, instance_id, inventory_slot)
		return
	if _use_slot >= 0:
		var source := _use_item_id
		var same_slot := _use_slot == inventory_slot
		_clear_item_use()
		if not same_slot:
			_use_inventory_pair(source, item_id)
		return
		return
	match action:
		"ammunition":
			if inventory_slot >= 0:
				_request_ammunition_deposit(inventory_slot)
		"rune":
			if inventory_slot >= 0:
				_request_rune_deposit(inventory_slot)
		"equip": _request_equip(item_id, instance_id)
		"ring": _request_ring_deposit(item_id, instance_id)
		"consume": _request_consume_item(item_id, inventory_slot)
		"brew": _open_brewing_window(item_id)
		"fletch": _open_fletching_window(item_id)
		"cut_gem": _request_cut_gem(item_id)
		"use": _select_item_for_use(item_id, instance_id, inventory_slot)


func _select_item_for_use(item_id: String, instance_id: String, slot: int) -> void:
	_use_item_id = item_id
	_use_instance_id = instance_id
	_use_slot = slot
	status_label.text = "Use %s on…" % IconCatalog.item_display_name(item_id)
	_update_inventory_hud()


func _clear_item_use() -> void:
	if _use_slot < 0:
		return
	_use_slot = -1
	_use_item_id = ""
	_use_instance_id = ""
	if status_label.text.begins_with("Use ") and status_label.text.ends_with(" on…"):
		status_label.text = ""
	_update_inventory_hud()


func _use_inventory_pair(source: String, target: String) -> void:
	if source == "tinderbox" or target == "tinderbox":
		var log_id := target if source == "tinderbox" else source
		if FIREMAKING_LOGS.has(log_id):
			_request_light_fire(log_id)
			return
	if source == "chisel" or target == "chisel":
		var gem_id := target if source == "chisel" else source
		if UNCUT_GEMS.has(gem_id):
			_request_cut_gem(gem_id)
			return
	if BREWING_INGREDIENTS.has(source) and BREWING_INGREDIENTS.has(target):
		_sync_brewing_ui()
		_brewing_ui.show_for_item(source, target)
	elif source != target and not _fletching_ui.available_recipe_ids_for_item(source, target).is_empty():
		_fletching_ui.show_for_item(source, target)
	else:
		_append_game_message("You can't use those items together.")


func _use_item_on_world(screen_position: Vector2) -> void:
	var source := _use_item_id
	_clear_item_use()
	var hit := _gathering_at_screen_position(screen_position)
	var station := str(hit.get("station", ""))
	if station == "prayer_altar" and source == "bones":
		if _request_gather(str(hit.spot_id), hit.position, "sacrifice_bones"):
			_play_interaction_click_feedback(screen_position)
		return
	if station in ["cooking", "smelting", "forging"]:
		for recipe: Dictionary in _recipes_for_station(station):
			for cost: Dictionary in recipe.get("costs", []):
				if str(cost.get("item_id", "")) == source:
					_open_crafting_menu(str(hit.spot_id), hit.position, station, screen_position)
					_play_interaction_click_feedback(screen_position)
					return
	_append_game_message("You can't use that item there.")


func _request_light_fire(log_item: String) -> void:
	if network.send_light_fire(_next_fire_sequence, log_item):
		_next_fire_sequence += 1
		status_label.text = "Lighting a fire…"


func _request_drop_item(item_id: String, instance_id: String = "", inventory_slot: int = -1) -> void:
	if item_id.is_empty() or _player_defeated or _is_item_equipped(item_id, instance_id):
		return
	if network.send_drop_item(_next_drop_sequence, item_id, instance_id, inventory_slot):
		_next_drop_sequence += 1


func _request_consume_item(item_id: String, inventory_slot: int) -> void:
	if (
		_player_defeated
		or inventory_slot < 0
		or not CONSUMABLE_ITEMS.has(item_id)
		or not _queued_consume_item.is_empty()
	):
		return
	var consumable: Dictionary = CONSUMABLE_ITEMS[item_id] as Dictionary
	var restores_health: bool = int(consumable.get("healing", 0)) > 0
	var restores_prayer: bool = int(consumable.get("prayer_restore", 0)) > 0
	var applies_boost: bool = not str(consumable.get("boost", "")).is_empty()
	var can_benefit: bool = (
		restores_health and _player_health < _player_maximum_health
	) or (
		restores_prayer and _player_prayer < _player_maximum_prayer
	) or applies_boost or consumable.has("effect")
	if not can_benefit:
		status_label.text = "You are already at full %s" % ("prayer" if restores_prayer else "health")
		return
	var cooldown_group: String = str(consumable.get("cooldown_group", "food"))
	var next_consume_pulse: int = _consume_cooldown_pulse(item_id)
	if _action_pulse < next_consume_pulse:
		status_label.text = "%s cooldown: %d pulse(s) remaining" % [
			cooldown_group.capitalize(), next_consume_pulse - _action_pulse,
		]
		return
	if network.send_consume_item(_next_consume_sequence, item_id, inventory_slot):
		_queued_consume_item = item_id
		_queued_consume_slot = inventory_slot
		_next_consume_sequence += 1
		_update_inventory_hud()


func _consume_cooldown_pulse(item_id: String) -> int:
	var consumable: Dictionary = CONSUMABLE_ITEMS.get(item_id, {}) as Dictionary
	if str(consumable.get("cooldown_group", "food")) == "potion":
		return _next_potion_consume_pulse
	return _next_food_consume_pulse


func _request_inventory_swap(from_slot: int, to_slot: int) -> void:
	if _player_defeated or from_slot == to_slot:
		return
	if network.send_move_inventory_item(_next_inventory_move_sequence, from_slot, to_slot):
		_clear_item_use()
		_next_inventory_move_sequence += 1


func _request_combat_style(combat_style: String) -> void:
	if _player_defeated:
		return
	var style_pending: bool = _last_combat_style_sequence < _next_combat_style_sequence - 1
	if combat_style == _queued_combat_style:
		_update_combat_styles_hud()
		return
	if combat_style == _combat_style and not style_pending:
		_update_combat_styles_hud()
		return
	if network.send_combat_style(_next_combat_style_sequence, combat_style):
		_queued_combat_style = combat_style
		_next_combat_style_sequence += 1
		_update_combat_styles_hud()


func _request_prayer(prayer_id: String) -> void:
	if _player_defeated:
		return
	var active: bool = _active_prayers.has(prayer_id)
	if _queued_prayer_id == prayer_id:
		active = _queued_prayer_active
	var desired_active: bool = not active
	if desired_active and _player_prayer <= 0:
		return
	if network.send_prayer(_next_prayer_sequence, prayer_id, desired_active):
		_queued_prayer_id = prayer_id
		_queued_prayer_active = desired_active
		_next_prayer_sequence += 1
		_update_prayer_hud()


func _open_alchemy() -> void:
	_alchemy_window.popup_centered()
	_refresh_alchemy()


func _refresh_alchemy() -> void:
	if _alchemy_window.visible:
		_alchemy_window.refresh(_inventory_items, _protected_inventory_slots, _available_rune_quantity("focus_rune"), _alchemy_remaining, _alchemy_awaiting > 0)


func _request_alchemy(item: Dictionary, quantity: int, automatic: bool) -> void:
	if network.send_alchemy(_next_alchemy_sequence, item, quantity, automatic):
		_alchemy_awaiting = _next_alchemy_sequence
		_next_alchemy_sequence += 1
		_refresh_alchemy()


func _request_cut_gem(item_id: String) -> void:
	if network.send_cut_gem(_next_gem_cut_sequence, item_id):
		_next_gem_cut_sequence += 1
		status_label.text = "Cutting %s…" % str(UNCUT_GEMS.get(item_id, "gem"))


func _request_spell(spell_id: String) -> void:
	if _player_defeated:
		return
	if _spell_selection_pending:
		_update_magic_hud()
		return
	var desired_spell: String = "" if spell_id == _selected_spell else spell_id
	if _local_player_silenced and not desired_spell.is_empty():
		_show_status_blocked_feedback("silenced")
		return
	if network.send_spell(_next_spell_sequence, desired_spell):
		_queued_spell = desired_spell
		_spell_selection_pending = true
		_next_spell_sequence += 1
		_update_magic_hud()


func _request_disengage() -> void:
	if _player_defeated:
		return
	if network.send_disengage(_next_action_sequence):
		_next_action_sequence += 1
		_update_combat_hud()


func _active_collision_mask() -> int:
	if _local_navigation_kind == "layer":
		match _local_navigation_id:
			"ground":
				return GROUND_COLLISION_MASK | CONNECTOR_COLLISION_MASK
			"upper":
				return UPPER_COLLISION_MASK | CONNECTOR_COLLISION_MASK
	elif _local_navigation_kind == "connector":
		return ALL_WORLD_COLLISION_MASK
	return ALL_WORLD_COLLISION_MASK


func _append_game_message(message: String, is_error: bool = false) -> void:
	var clean_message: String = message.strip_edges()
	if clean_message.is_empty():
		return
	_game_messages.append({"text": clean_message, "error": is_error})
	while _game_messages.size() > GAME_MESSAGE_LIMIT:
		_game_messages.pop_front()
	if _selected_chat_channel == "game":
		_render_chat_messages()


func _select_chat_channel(channel: String) -> void:
	_selected_chat_channel = channel
	game_chat_tab.set_pressed_no_signal(channel == "game")
	local_chat_tab.set_pressed_no_signal(channel == "local")
	_render_chat_messages()


func _style_chat_channel_tab(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.27, 0.29, 0.38, 0.98)
	normal.border_color = Color(0.43, 0.45, 0.58, 0.95)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.34, 0.37, 0.47, 1.0)
	hover.border_color = Color(0.58, 0.61, 0.74, 1.0)
	var selected := normal.duplicate() as StyleBoxFlat
	selected.bg_color = Color(0.19, 0.48, 0.31, 1.0)
	selected.border_color = Color(0.42, 0.86, 0.57, 1.0)
	selected.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover_pressed", selected)
	button.add_theme_color_override("font_color", Color(0.9, 0.92, 0.96))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)


func _set_chat_input_active(active: bool) -> void:
	if active:
		_select_chat_channel("local")
		chat_input.focus_mode = Control.FOCUS_ALL
		chat_input.grab_focus()
		chat_input.caret_column = chat_input.text.length()
		return
	chat_input.release_focus()
	chat_input.focus_mode = Control.FOCUS_NONE


func _submit_local_chat(message: String) -> void:
	var clean_message: String = message.strip_edges()
	if clean_message.is_empty():
		return
	if network.send_chat(_next_chat_sequence, "local", clean_message):
		_next_chat_sequence += 1
		chat_input.clear()
		_select_chat_channel("local")


func _on_chat_send_pressed() -> void:
	_submit_local_chat(chat_input.text)


func _on_chat_message_received(message: Dictionary) -> void:
	if str(message.get("channel", "")) != "local":
		return
	_local_chat_messages.append(message.duplicate(true))
	while _local_chat_messages.size() > GAME_MESSAGE_LIMIT:
		_local_chat_messages.pop_front()
	if _selected_chat_channel == "local":
		_render_chat_messages()


func _render_chat_messages() -> void:
	game_message_log.clear()
	if _selected_chat_channel == "local":
		for entry: Dictionary in _local_chat_messages:
			game_message_log.push_color(Color(0.66, 0.82, 1.0))
			game_message_log.add_text("%s: " % str(entry.get("sender_name", "Player")))
			game_message_log.pop()
			game_message_log.add_text(str(entry.get("text", "")) + "\n")
	else:
		for entry: Dictionary in _game_messages:
			game_message_log.push_color(Color(0.95, 0.72, 0.2))
			game_message_log.add_text("[Game] ")
			game_message_log.pop()
			if bool(entry.get("error", false)):
				game_message_log.push_color(Color(1.0, 0.3, 0.3))
			game_message_log.add_text(str(entry.get("text", "")) + "\n")
			if bool(entry.get("error", false)):
				game_message_log.pop()
	game_message_log.scroll_to_line(maxi(0, game_message_log.get_line_count() - 1))


func _on_status_changed(status: String) -> void:
	status_label.text = status
	var normalized_status: String = status.to_lower()
	if auth_gate.is_connection_pending():
		if normalized_status.begins_with("connecting") or normalized_status.begins_with("connected"):
			auth_gate.show_connection_status(status, false)
		elif normalized_status.begins_with("reconnecting"):
			auth_gate.show_connection_status(
				"The game server is unavailable. %s." % status, true, true,
			)
		elif normalized_status.contains("disconnected") or normalized_status.contains("failed"):
			auth_gate.show_connection_status(
				"The game server is unavailable. Check that it is running, then retry.",
				true,
				true,
			)
	if normalized_status.contains("disconnected") or normalized_status.contains("failed"):
		_audio_initialized = false
		sound_effects.reset_world_audio()
		_alchemy_window.hide()
		_clear_item_use()
		_append_game_message(status, true)


func _open_account_window() -> void:
	account_window.open(network.has_account_session(), _account_email)


func _toggle_account_tab() -> void:
	if account_window.visible:
		account_window.hide()
		return
	_open_account_window()


func _on_account_window_visibility_changed() -> void:
	menu_account_tab.set_pressed_no_signal(account_window.visible)


func _request_account_session_action() -> void:
	if network.has_account_session():
		if network.logout_account(_next_logout_sequence):
			_next_logout_sequence += 1
		else:
			account_window.show_feedback("Could not log out while disconnected.", true)
		return
	account_window.hide()
	network.return_to_account_gate()


func _request_startup_login(identifier: String, password: String) -> void:
	account_api.login(identifier, password)


func _request_startup_registration(character_name: String, email: String, password: String, link_guest: bool) -> void:
	var guest_token: String = network.guest_token_for_registration() if link_guest else ""
	account_api.register(character_name, email, password, guest_token)


func _request_development_guest() -> void:
	if network.connect_as_development_guest():
		auth_gate.show_connecting("Connecting as a development guest…")
	else:
		auth_gate.show_error("Development guest play is only available locally.")


func _retry_startup_connection() -> void:
	if network.retry_connection():
		auth_gate.show_connecting("Retrying connection…")
	else:
		auth_gate.show_login("Log in or create an account to continue.")


func _reconnect_replaced_session() -> void:
	if network.reconnect_replaced_session():
		auth_gate.show_connecting("Reconnecting this character…")
	else:
		auth_gate.show_login("Log in again to continue.")


func _on_startup_authentication_succeeded(
	_player_id: String,
	email: String,
	session_token: String,
) -> void:
	if network.use_account_session(session_token, email):
		auth_gate.show_connecting()
	else:
		auth_gate.show_error("The account session could not be used.")


func _on_startup_authentication_failed(message: String) -> void:
	auth_gate.show_error(message)


func _on_account_session_received(email: String) -> void:
	_account_email = email
	account_window.set_session(true, email)
	_append_game_message("Account recovery is active for this character.")


func _on_account_login_required(message: String) -> void:
	auth_gate.configure(network.allows_development_guest(), network.has_guest_identity())
	auth_gate.show_login(message)
	account_window.hide()


func _on_account_logged_out() -> void:
	_account_email = ""
	account_window.set_session(false)
	_append_game_message("Logged out of the account on this device.")


func _on_client_update_required(message: String) -> void:
	auth_gate.show_update_required(message)
	account_window.hide()


func _on_session_replaced(message: String) -> void:
	_clear_item_use()
	auth_gate.show_session_replaced(message)
	account_window.hide()


func _on_production_recipes_received(recipes: Array) -> void:
	var grouped: Dictionary = {}
	for payload: Variant in recipes:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var recipe := (payload as Dictionary).duplicate(true)
		var station: String = str(recipe.get("station", ""))
		var recipe_id: String = str(recipe.get("id", ""))
		var costs: Variant = recipe.get("costs", [])
		if station.is_empty() or recipe_id.is_empty() or typeof(costs) != TYPE_ARRAY:
			continue
		var station_recipes: Array = grouped.get(station, []) as Array
		station_recipes.append(recipe)
		grouped[station] = station_recipes
	_production_recipes = grouped
	_sync_fletching_ui()
	_sync_production_windows()


func _on_spell_catalog_received(books: Array, spells: Array) -> void:
	_spellbooks.clear()
	_spellbook_items.clear()
	_spells.clear()
	for payload: Variant in books:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var book := (payload as Dictionary).duplicate(true)
		var book_id: String = str(book.get("id", ""))
		if book_id.is_empty():
			continue
		_spellbooks[book_id] = book
		var equipment_item_id: String = str(book.get("equipment_item_id", ""))
		if not equipment_item_id.is_empty():
			_spellbook_items[equipment_item_id] = book_id
	for payload: Variant in spells:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var spell := (payload as Dictionary).duplicate(true)
		var spell_id: String = str(spell.get("id", ""))
		var book_id: String = str(spell.get("book_id", ""))
		var icon_id: String = str(spell.get("icon_id", spell_id))
		if spell_id.is_empty() or not _spellbooks.has(book_id):
			continue
		spell["icon"] = IconCatalog.SPELL_ICONS.get(icon_id, EMPTY_SLOT_ICON)
		_spells.append(spell)
	_update_magic_hud()


func _on_prayer_catalog_received(prayers: Array, prayer_sets: Array) -> void:
	_prayers.clear()
	_prayer_sets.clear()
	for payload: Variant in prayer_sets:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var prayer_set := (payload as Dictionary).duplicate(true)
		var set_id: String = str(prayer_set.get("id", ""))
		var prayer_ids: Variant = prayer_set.get("prayer_ids", [])
		if set_id.is_empty() or typeof(prayer_ids) != TYPE_ARRAY:
			continue
		_prayer_sets[set_id] = prayer_set
	for payload: Variant in prayers:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var prayer := (payload as Dictionary).duplicate(true)
		var prayer_id: String = str(prayer.get("id", ""))
		if prayer_id.is_empty() or str(prayer.get("name", "")).is_empty():
			continue
		prayer["icon"] = IconCatalog.PRAYER_ICONS.get(prayer_id, EMPTY_SLOT_ICON)
		_prayers.append(prayer)
	_update_prayer_hud()


func _on_skill_guide_received(entries: Array) -> void:
	_skill_guide_entries.clear()
	for payload: Variant in entries:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var entry := (payload as Dictionary).duplicate(true)
		if str(entry.get("skill", "")).is_empty() or int(entry.get("required_level", 0)) < 1:
			continue
		_skill_guide_entries.append(entry)
	if _skill_details_window != null and _skill_details_window.visible:
		_refresh_skill_details_interface()


func _on_welcome_received(player_id: String) -> void:
	_audio_initialized = false
	sound_effects.reset_world_audio()
	_death_protection_window.set_pending(false)
	_combat_supply_warning = ""
	_alchemy_window.hide()
	_alchemy_awaiting = 0
	_alchemy_result = ""
	_clear_item_use()
	_local_player_id = player_id
	_remote_player_states.clear()
	auth_gate.dismiss()
	status_label.text = "Connected as %s — click a walkable surface to move" % player_id
	_append_game_message("Connected as %s." % player_id)
	for id: String in _player_views:
		var view: PlayerView = _player_views[id]
		view.set_local_player(id == _local_player_id)
		if id == _local_player_id:
			camera_rig.follow(view)
			_ensure_attack_range_indicator(view)


func _on_snapshot_received(snapshot: Dictionary) -> void:
	var snapshot_tick: int = int(snapshot.get("tick", 0))
	var previous_food_cooldown: int = maxi(0, _next_food_consume_pulse - _action_pulse)
	var previous_potion_cooldown: int = maxi(0, _next_potion_consume_pulse - _action_pulse)
	_action_pulse = int(snapshot.get("action_pulse", 0))
	_sync_snapshot_world(snapshot)
	var full_reconciliation: bool = bool(snapshot.get("full_reconciliation", false))
	var player_payloads: Array = _materialize_player_payloads(snapshot, full_reconciliation)

	var active_ids: Dictionary = {}
	for payload: Variant in player_payloads:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var player_data: Dictionary = payload
		var id: String = str(player_data.get("id", ""))
		var position_data: Variant = player_data.get("position")
		if id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue

		var position := _snapshot_vector(position_data as Dictionary)
		var path := _snapshot_path(player_data.get("path", []))
		var view := _ensure_snapshot_player_view(id)
		view.set_combat_target_id(id)

		var acknowledged_sequence: int = int(player_data.get("last_command_sequence", 0))
		if id == _local_player_id:
			_synchronize_command_sequences(player_data)
		var server_driven_path: bool = (
			bool(player_data.get("auto_approaching", false))
			or bool(player_data.get("auto_picking_up", false))
			or not str(player_data.get("gathering_spot", _gathering_spot)).is_empty()
		)
		var correction: float = view.apply_authoritative_state(
			position,
			path,
			float(player_data.get("speed", 6.0)),
			acknowledged_sequence,
			_next_sequence - 1,
			server_driven_path,
		)
		view.set_weapon(str(player_data.get("equipped_weapon", "iron_sword")))
		var world_armour_data: Variant = player_data.get("equipped_armour", {})
		if typeof(world_armour_data) == TYPE_DICTIONARY:
			view.set_armour(world_armour_data as Dictionary)
		view.set_defeated(bool(player_data.get("defeated", false)))
		var active_statuses: Array = []
		var active_statuses_data: Variant = player_data.get("active_statuses", [])
		if typeof(active_statuses_data) == TYPE_ARRAY:
			active_statuses = active_statuses_data as Array
		view.set_active_statuses(active_statuses, _action_pulse)
		if id != _local_player_id:
			_remote_player_states[id] = player_data.duplicate(true)
		if id == _local_player_id:
			_local_player_stunned = _has_active_status(active_statuses, "stun", _action_pulse)
			_local_player_rooted = _has_active_status(active_statuses, "root", _action_pulse)
			_local_player_silenced = _has_active_status(active_statuses, "silence", _action_pulse)
			var inventory_selection_changed: bool = false
			var combat_style_changed: bool = false
			var prayer_changed: bool = false
			_last_action_sequence = int(player_data.get("last_action_sequence", 0))
			_last_action_result = str(player_data.get("last_action_result", "none"))
			_combat_target = str(player_data.get("combat_target", ""))
			_next_attack_pulse = int(player_data.get("next_attack_pulse", 0))
			_auto_approaching = bool(player_data.get("auto_approaching", false))
			var updated_health: int = int(player_data.get("health", _player_health))
			if _player_health_initialized and updated_health > _player_health and _player_health > 0:
				view.play_heal(updated_health - _player_health)
			_player_health = updated_health
			_player_health_initialized = true
			_player_maximum_health = int(player_data.get("maximum_health", _player_maximum_health))
			_player_combat_level = int(player_data.get("combat_level", _player_combat_level))
			var in_pvp_zone: bool = bool(player_data.get("in_pvp_zone", false))
			if _pvp_zone_initialized and in_pvp_zone != _player_in_pvp_zone:
				_append_game_message(
					"You entered the PvP field. Unprotected items drop on death."
					if in_pvp_zone
					else "You left the PvP field.",
					in_pvp_zone,
				)
			_player_in_pvp_zone = in_pvp_zone
			_pvp_zone_initialized = true
			_experience_locked = bool(player_data.get("experience_locked", false))
			_last_experience_lock_sequence = int(player_data.get(
				"last_experience_lock_sequence", _last_experience_lock_sequence,
			))
			_next_experience_lock_sequence = maxi(
				_next_experience_lock_sequence, _last_experience_lock_sequence + 1,
			)
			settings_disable_xp_toggle.set_pressed_no_signal(_experience_locked)
			var prayer_points: int = int(player_data.get("prayer", 0))
			if prayer_points != _player_prayer:
				_player_prayer = prayer_points
				prayer_changed = true
			_player_maximum_prayer = int(player_data.get("maximum_prayer", _player_maximum_prayer))
			var active_prayer_set: String = str(player_data.get("active_prayer_set", _active_prayer_set))
			if active_prayer_set != _active_prayer_set:
				_active_prayer_set = active_prayer_set
				prayer_changed = true
			var active_prayers_data: Variant = player_data.get("active_prayers", [])
			if typeof(active_prayers_data) == TYPE_ARRAY:
				var active_prayers: Array[String] = []
				for prayer_id_data: Variant in active_prayers_data as Array:
					active_prayers.append(str(prayer_id_data))
				if active_prayers != _active_prayers:
					if _audio_initialized and _prayer_feedback_initialized:
						if active_prayers.size() > _active_prayers.size():
							view.play_status_feedback("PRAYER ON", Color(1.0, 0.82, 0.22))
							sound_effects.play_feedback(&"prayer_on")
						elif active_prayers.size() < _active_prayers.size():
							view.play_status_feedback("PRAYER OFF", Color(0.72, 0.76, 0.82))
					_active_prayers = active_prayers
					prayer_changed = true
				_prayer_feedback_initialized = true
			var combat_boosts_data: Variant = player_data.get("active_combat_boosts", null)
			if player_data.has("active_combat_boosts") and typeof(combat_boosts_data) == TYPE_ARRAY:
				var combat_boosts: Array = (combat_boosts_data as Array).duplicate(true)
				if combat_boosts != _active_combat_boosts:
					if _audio_initialized and _combat_boost_feedback_initialized:
						if combat_boosts.size() > _active_combat_boosts.size():
							sound_effects.play_feedback(&"boost")
						elif combat_boosts.size() == _active_combat_boosts.size() and not combat_boosts.is_empty():
							sound_effects.play_feedback(&"boost")
					_active_combat_boosts = combat_boosts
				_combat_boost_feedback_initialized = true
				_combat_boosts_revision = int(player_data.get(
					"combat_boosts_revision", _combat_boosts_revision,
				))
				_update_combat_boost_hud()
			_last_prayer_sequence = int(player_data.get("last_prayer_sequence", 0))
			if _last_prayer_sequence >= _next_prayer_sequence - 1 and not _queued_prayer_id.is_empty():
				_queued_prayer_id = ""
				prayer_changed = true
			var selected_spell: String = str(player_data.get("selected_spell", ""))
			if selected_spell != _selected_spell:
				_selected_spell = selected_spell
				_update_magic_hud()
			_last_spell_sequence = int(player_data.get("last_spell_sequence", 0))
			if _spell_selection_pending and _last_spell_sequence >= _next_spell_sequence - 1:
				_spell_selection_pending = false
				_queued_spell = ""
				_update_magic_hud()
			var player_defeated: bool = bool(player_data.get("defeated", false))
			if player_defeated != _player_defeated:
				if _audio_initialized:
					sound_effects.play_cue(&"player_defeat" if player_defeated else &"player_respawn")
				_player_defeated = player_defeated
				prayer_changed = true
				_update_magic_hud()
				if player_defeated:
					_clear_item_use()
					var dropped_count: int = 0
					if _last_action_result.begins_with("defeated:"):
						dropped_count = int(_last_action_result.trim_prefix("defeated:"))
					_append_game_message(
						"You were defeated. %d unprotected item stack%s dropped." % [
							dropped_count, "" if dropped_count == 1 else "s",
						],
						true,
					)
					if _death_protection_window != null:
						_death_protection_window.close()
			_player_respawn_at_pulse = int(player_data.get("respawn_at_pulse", 0))
			_player_dodge_rate = float(player_data.get("dodge_rate", 0.0))
			var combat_stats_data: Variant = player_data.get("combat_stats", {})
			if typeof(combat_stats_data) == TYPE_DICTIONARY and combat_stats_data != _combat_stats:
				_combat_stats = (combat_stats_data as Dictionary).duplicate(true)
				_update_detailed_combat_stats()
			var combat_matchup_data: Variant = player_data.get("combat_matchup", null)
			if player_data.has("combat_matchup") and typeof(combat_matchup_data) == TYPE_DICTIONARY:
				_combat_matchup = (combat_matchup_data as Dictionary).duplicate(true)
			_apply_local_storage_snapshot(player_data, position)
			inventory_selection_changed = (
				_apply_local_production_progress_snapshot(player_data) or inventory_selection_changed
			)
			if (
				maxi(0, _next_food_consume_pulse - _action_pulse) != previous_food_cooldown
				or maxi(0, _next_potion_consume_pulse - _action_pulse) != previous_potion_cooldown
			):
				inventory_selection_changed = true
			var gathering_revision: int = int(player_data.get("gathering_revision", _gathering_revision))
			var gathering_changed: bool = full_reconciliation or gathering_revision != _gathering_revision
			_last_gather_sequence = int(player_data.get(
				"last_gather_sequence", 0 if gathering_changed else _last_gather_sequence,
			))
			_next_gather_sequence = maxi(_next_gather_sequence, _last_gather_sequence + 1)
			var previous_gathering_spot: String = _gathering_spot
			_gathering_spot = str(player_data.get(
				"gathering_spot", "" if gathering_changed else _gathering_spot,
			))
			_next_gather_pulse = int(player_data.get(
				"next_gather_pulse", 0 if gathering_changed else _next_gather_pulse,
			))
			var gathering_result_text: String = str(player_data.get(
				"gathering_result", "" if gathering_changed else _gathering_result,
			))
			if _audio_initialized and gathering_revision != _gathering_revision:
				_play_gathering_sound(gathering_result_text)
			_gathering_revision = gathering_revision
			if gathering_result_text != _gathering_result:
				var previous_gathering_result: String = _gathering_result
				_gathering_result = gathering_result_text
				match _gathering_result:
					"":
						if not previous_gathering_result.is_empty():
							status_label.text = "Gathering stopped"
					"approaching":
						status_label.text = "Walking to the resource…"
					"balancing":
						status_label.text = "Crossing the balance beam…"
					"completed_agility_obstacle":
						status_label.text = "Balance beam completed • Agility XP gained"
					"praying":
						status_label.text = "Praying at the altar…"
					"prayer_restored":
						status_label.text = "Prayer points fully restored"
					"prayer_set_common_litany":
						status_label.text = "Prayer set changed to Common Litany"
					"prayer_set_war_covenant":
						status_label.text = "Prayer set changed to War Covenant"
					"sacrificed_bone":
						status_label.text = "Sacrificing bones… • 10 Prayer XP"
					"missing_bones":
						status_label.text = "You need bones to make that sacrifice"
					"sacrificed_all_bones":
						status_label.text = "All bones sacrificed • Prayer XP gained"
					"fishing":
						status_label.text = "Fishing…"
					"fishing_unsuccessful":
						status_label.text = "Nothing bites this attempt • Fishing continues…"
					"missing_fishing_rod":
						status_label.text = "Fishing stopped: a Fishing Rod is required"
					"missing_lobster_cage":
						status_label.text = "Fishing stopped: a Lobster Cage is required"
					"caught_raw_minnow":
						status_label.text = "Caught a Raw Minnow • Fishing continues…"
					"cooking":
						status_label.text = "Cooking…"
					"cooked_minnow":
						status_label.text = (
							"Cooking batch complete • Cooked a Minnow"
							if _gathering_spot.is_empty()
							else "Cooked a Minnow • Cooking continues…"
						)
					"burnt_fish":
						status_label.text = (
							"Cooking batch complete • Burnt the fish"
							if _gathering_spot.is_empty()
							else "Burnt the fish • Cooking continues…"
						)
					"missing_raw_minnow":
						status_label.text = "Cooking stopped: no Raw Minnows"
					"mining":
						status_label.text = "Mining…"
					"mining_unsuccessful":
						status_label.text = "No ore gained this attempt • Mining continues…"
					"mined_copper_ore":
						status_label.text = "Mined Copper Ore • Mining continues…"
					"mined_tin_ore":
						status_label.text = "Mined Tin Ore • Mining continues…"
					"mined_iron_ore":
						status_label.text = "Mined Iron Ore • Mining continues…"
					"mined_coal":
						status_label.text = "Mined Coal • Mining continues…"
					"mined_mithril_ore":
						status_label.text = "Mined Mithril Ore • Mining continues…"
					"mined_gold_ore":
						status_label.text = "Mined Gold Ore • Mining continues…"
					"mined_silver_ore":
						status_label.text = "Mined Silver Ore • Mining continues…"
					"mined_clay":
						status_label.text = "Mined Clay • Mining continues…"
					"mined_adamantite_ore":
						status_label.text = "Mined Adamantite Ore • Mining continues…"
					"woodcutting":
						status_label.text = "Chopping…"
					"woodcutting_unsuccessful":
						status_label.text = "No logs gained this attempt • Woodcutting continues…"
					"chopped_normal_logs":
						status_label.text = "Chopped Normal Logs • Woodcutting continues…"
					"chopped_oak_logs":
						status_label.text = "Chopped Oak Logs • Woodcutting continues…"
					"missing_axe":
						status_label.text = "Woodcutting stopped: an axe is required"
					"tree_depleted":
						status_label.text = "Woodcutting stopped: the tree is depleted"
					"fishing_spot_depleted":
						status_label.text = "Fishing stopped: this spot needs time to recover"
					"smelting":
						status_label.text = "Smelting…"
					"smelted_bronze_bar":
						status_label.text = (
							"Smelting batch complete • Smelted a Bronze Bar"
							if _gathering_spot.is_empty()
							else "Smelted a Bronze Bar • Smithing continues…"
						)
					"smelted_iron_bar":
						status_label.text = (
							"Smelting batch complete • Smelted an Iron Bar"
							if _gathering_spot.is_empty()
							else "Smelted an Iron Bar • Smithing continues…"
						)
					"smelted_mithril_bar":
						status_label.text = (
							"Smelting batch complete • Smelted a Mithril Bar"
							if _gathering_spot.is_empty()
							else "Smelted a Mithril Bar • Smithing continues…"
						)
					"missing_smelting_inputs":
						status_label.text = "Smithing stopped: required ores are missing"
					"forging":
						status_label.text = "Forging…"
					"forged_bronze_sword":
						status_label.text = "Forged a Bronze Sword • Smithing continues…"
					"forged_bronze_helm":
						status_label.text = "Forged a Bronze Helm • Smithing continues…"
					"forged_bronze_pickaxe":
						status_label.text = "Forged a Bronze Pickaxe • Smithing continues…"
					"forged_iron_arrow_tips":
						status_label.text = "Forged 20 Iron Arrow Tips • Smithing continues…"
					"missing_forging_inputs":
						status_label.text = "Smithing stopped: required bars are missing"
					"reinforcement_failed":
						status_label.text = "Upgrade stopped: item or bars are unavailable"
					"missing_pickaxe":
						status_label.text = "Mining stopped: a pickaxe is required"
					"vein_depleted":
						status_label.text = "Mining stopped: the vein is depleted"
					"inventory_full":
						status_label.text = "Gathering stopped: inventory is full"
					"runecrafting":
						status_label.text = "Binding runes…"
					"missing_runestones":
						status_label.text = "Runecrafting stopped: no Runestones"
					_:
						if _gathering_result.begins_with("requires_"):
							var requirement_parts: PackedStringArray = _gathering_result.trim_prefix("requires_").rsplit("_level_", true, 1)
							if requirement_parts.size() == 2:
								status_label.text = "%s level %s is required" % [
									requirement_parts[0].replace("_", " ").capitalize(),
									requirement_parts[1],
								]
						elif _gathering_result.begins_with("caught_raw_"):
							var caught_name: String = _gathering_result.trim_prefix("caught_").replace("_", " ").capitalize()
							status_label.text = "Caught a %s • Fishing continues…" % caught_name
						elif _gathering_result.begins_with("found_uncut_"):
							var gem_name: String = _gathering_result.trim_prefix("found_").replace("_", " ").capitalize()
							status_label.text = "Found an %s while mining • Mining continues…" % gem_name
						elif _gathering_result.begins_with("cooked_"):
							var cooked_name: String = _gathering_result.trim_prefix("cooked_").replace("_", " ").capitalize()
							status_label.text = (
								"Cooking batch complete • Cooked a %s" % cooked_name
								if _gathering_spot.is_empty()
								else "Cooked a %s • Cooking continues…" % cooked_name
							)
						elif _gathering_result.begins_with("missing_raw_"):
							var missing_name: String = _gathering_result.trim_prefix("missing_").replace("_", " ").capitalize()
							status_label.text = "Cooking stopped: no %s" % missing_name
						elif _gathering_result.begins_with("crafted_") and _gathering_result.ends_with("_runes"):
							var rune_name: String = _gathering_result.trim_prefix("crafted_").trim_suffix("_runes").replace("_", " ").capitalize()
							status_label.text = (
								"Runecrafting batch complete • Crafted %s Runes" % rune_name
								if _gathering_spot.is_empty()
								else "Crafted %s Runes • Runecrafting continues…" % rune_name
							)
						elif _gathering_result.begins_with("smelted_"):
							var smelted_name: String = _gathering_result.trim_prefix("smelted_").replace("_", " ").capitalize()
							status_label.text = (
								"Smelting batch complete • Smelted a %s" % smelted_name
								if _gathering_spot.is_empty()
								else "Smelted a %s • Smithing continues…" % smelted_name
							)
						elif _gathering_result.begins_with("forged_"):
							var forged_name: String = _gathering_result.trim_prefix("forged_").replace("_", " ").capitalize()
							status_label.text = "Forged a %s • Smithing continues…" % forged_name
						elif _gathering_result.begins_with("reinforced_"):
							var reinforcement_result := _gathering_result.trim_prefix("reinforced_")
							var result_parts := reinforcement_result.rsplit("_to_", true, 1)
							var reinforced_name: String = str(result_parts[0]).replace("_", " ").capitalize()
							var reinforced_level: String = str(result_parts[1]) if result_parts.size() > 1 else ""
							status_label.text = "%s upgraded to +%s" % [reinforced_name, reinforced_level]
				if not GATHERING_PROGRESS_RESULTS.has(_gathering_result):
					_append_game_message(status_label.text)
			elif not previous_gathering_spot.is_empty() and _gathering_spot.is_empty():
				if _gathering_result.begins_with("cooked_"):
					status_label.text = "Cooking batch complete"
					_append_game_message(status_label.text)
				elif _gathering_result.begins_with("smelted_"):
					status_label.text = "Smelting batch complete"
					_append_game_message(status_label.text)
				elif _gathering_result.begins_with("crafted_") and _gathering_result.ends_with("_runes"):
					status_label.text = "Runecrafting batch complete"
					_append_game_message(status_label.text)
			var equipment_revision: int = int(player_data.get("equipment_revision", _equipment_revision))
			var equipment_details_included: bool = (
				full_reconciliation or equipment_revision != _equipment_revision
			)
			var equipped_weapon: String = str(player_data.get("equipped_weapon", "unarmed"))
			var equipped_weapon_instance_id: String = _equipped_weapon_instance_id
			var equipped_weapon_reinforcement: int = _equipped_weapon_reinforcement
			if equipment_details_included:
				equipped_weapon_instance_id = str(player_data.get("equipped_weapon_instance_id", ""))
				equipped_weapon_reinforcement = int(player_data.get("equipped_weapon_reinforcement", 0))
			if equipped_weapon != _equipped_weapon or equipped_weapon_instance_id != _equipped_weapon_instance_id or equipped_weapon_reinforcement != _equipped_weapon_reinforcement:
				_equipped_weapon = equipped_weapon
				_equipped_weapon_instance_id = equipped_weapon_instance_id
				_equipped_weapon_reinforcement = equipped_weapon_reinforcement
				_update_equipment_hud()
				inventory_selection_changed = true
				combat_style_changed = true
			var equipped_armour_data: Variant = player_data.get("equipped_armour", {})
			var equipped_armour_instances_data: Variant = _equipped_armour_instances
			var equipped_armour_reinforcements_data: Variant = _equipped_armour_reinforcements
			if equipment_details_included:
				equipped_armour_instances_data = player_data.get("equipped_armour_instances", {})
				equipped_armour_reinforcements_data = player_data.get("equipped_armour_reinforcements", {})
			if typeof(equipped_armour_data) == TYPE_DICTIONARY and (
				equipped_armour_data != _equipped_armour or equipped_armour_instances_data != _equipped_armour_instances or equipped_armour_reinforcements_data != _equipped_armour_reinforcements
			):
				_equipped_armour = (equipped_armour_data as Dictionary).duplicate(true)
				_equipped_armour_instances = (
					(equipped_armour_instances_data as Dictionary).duplicate(true)
					if typeof(equipped_armour_instances_data) == TYPE_DICTIONARY else {}
				)
				_equipped_armour_reinforcements = (
					(equipped_armour_reinforcements_data as Dictionary).duplicate(true)
					if typeof(equipped_armour_reinforcements_data) == TYPE_DICTIONARY else {}
				)
				_update_equipment_hud()
				inventory_selection_changed = true
			if equipment_details_included:
				var equipped_spellbook: String = str(player_data.get("equipped_spellbook", ""))
				var active_spellbook: String = str(player_data.get("active_spellbook", ""))
				if equipped_spellbook != _equipped_spellbook or active_spellbook != _active_spellbook:
					_equipped_spellbook = equipped_spellbook
					_active_spellbook = active_spellbook
					_update_equipment_hud()
					_update_magic_hud()
					inventory_selection_changed = true
			if _audio_initialized and equipment_revision != _equipment_revision and int(player_data.get("last_equipment_sequence", 0)) > _last_equipment_sequence:
				sound_effects.play_cue(&"equip_item")
			_equipment_revision = equipment_revision
			_last_equipment_sequence = int(player_data.get("last_equipment_sequence", 0))
			_next_equipment_sequence = maxi(
				_next_equipment_sequence,
				_last_equipment_sequence + 1,
			)
			if _last_equipment_sequence >= _next_equipment_sequence - 1 and not _queued_item.is_empty():
				var completed_item: String = _queued_item
				var completed_unequip: bool = _queued_unequip
				_queued_item = ""
				_queued_instance_id = ""
				_queued_unequip = false
				inventory_selection_changed = true
				if completed_unequip and _queued_drop_after_unequip == completed_item and not _is_item_equipped(completed_item):
					_queued_drop_after_unequip = ""
					_request_drop_item(completed_item)
			var combat_style: String = str(player_data.get("combat_style", "crush"))
			if combat_style != _combat_style:
				_combat_style = combat_style
				combat_style_changed = true
			_last_combat_style_sequence = int(player_data.get("last_combat_style_sequence", 0))
			if _last_combat_style_sequence >= _next_combat_style_sequence - 1 and not _queued_combat_style.is_empty():
				_queued_combat_style = ""
				combat_style_changed = true
			if _death_protection_window.is_open():
				_refresh_death_protection()
			_update_combat_supply_warning()
			if inventory_selection_changed:
				_update_inventory_hud()
			if combat_style_changed:
				_update_combat_styles_hud()
			if prayer_changed:
				_update_prayer_hud()
			var alchemy_sequence := int(player_data.get("last_alchemy_sequence", 0))
			_next_alchemy_sequence = maxi(_next_alchemy_sequence, alchemy_sequence + 1)
			if alchemy_sequence >= _alchemy_awaiting:
				_alchemy_awaiting = 0
			_alchemy_remaining = int(player_data.get("alchemy_remaining", 0))
			var result := str(player_data.get("alchemy_result", ""))
			if result != _alchemy_result and not result.is_empty():
				_append_game_message(result, true)
			_alchemy_result = result
			if _player_defeated or _active_spellbook != "standard":
				_alchemy_window.hide()
			elif _alchemy_window.visible:
				_refresh_alchemy()
			sound_effects.observe_confirmations(player_data)
			sound_effects.update_ambience(position, _gathering_states, _gathering_views, _fire_views)
			_audio_initialized = true
			_apply_local_navigation_snapshot(
				player_data, snapshot_tick, acknowledged_sequence, correction,
			)
		active_ids[id] = true
	_refresh_pvp_targetability(player_payloads)
	_update_combat_hud()

	if full_reconciliation:
		_remove_departed_player_views(active_ids)
	_remove_player_views(snapshot.get("removed_player_ids", []))
	_process_combat_events(snapshot)


func _materialize_player_payloads(snapshot: Dictionary, full_reconciliation: bool) -> Array:
	var payloads: Array = []
	var local_payloads: Variant = snapshot.get("players", [])
	if typeof(local_payloads) == TYPE_ARRAY:
		payloads.append_array(local_payloads as Array)
	if full_reconciliation:
		_remote_player_states.clear()
	var updates: Variant = snapshot.get("player_updates", [])
	if typeof(updates) != TYPE_ARRAY:
		return payloads
	for update_value: Variant in updates as Array:
		if typeof(update_value) != TYPE_DICTIONARY:
			continue
		var update := update_value as Dictionary
		var player_id: String = str(update.get("id", ""))
		if player_id.is_empty() or player_id == _local_player_id:
			continue
		var state: Dictionary = (_remote_player_states.get(player_id, {}) as Dictionary).duplicate(true)
		for key: Variant in update.keys():
			state[key] = update[key]
		state["id"] = player_id
		_remote_player_states[player_id] = state
		payloads.append(state)
	return payloads


func _has_active_status(statuses: Array, effect_id: String, current_pulse: int) -> bool:
	for value: Variant in statuses:
		if typeof(value) != TYPE_DICTIONARY:
			continue
		var status := value as Dictionary
		if str(status.get("effect_id", "")) == effect_id and int(status.get("expires_at_pulse", 0)) >= current_pulse:
			return true
	return false


func _show_status_blocked_feedback(status_name: String) -> void:
	var message := "You are %s." % status_name
	status_label.text = message
	_append_game_message(message, true)
	sound_effects.play_feedback(&"action_rejected")


func _synchronize_command_sequences(player_data: Dictionary) -> void:
	# A replacement client starts its counters at one while its character can
	# remain suspended during the reconnect grace period. Continue from the
	# authoritative counters owned by that character.
	_next_sequence = maxi(_next_sequence, int(player_data.get("last_command_sequence", 0)) + 1)
	_next_action_sequence = maxi(
		_next_action_sequence, int(player_data.get("last_action_sequence", 0)) + 1,
	)
	_next_equipment_sequence = maxi(
		_next_equipment_sequence, int(player_data.get("last_equipment_sequence", 0)) + 1,
	)
	_next_combat_style_sequence = maxi(
		_next_combat_style_sequence, int(player_data.get("last_combat_style_sequence", 0)) + 1,
	)
	_next_prayer_sequence = maxi(
		_next_prayer_sequence, int(player_data.get("last_prayer_sequence", 0)) + 1,
	)
	_next_spell_sequence = maxi(
		_next_spell_sequence, int(player_data.get("last_spell_sequence", 0)) + 1,
	)
	_next_experience_lock_sequence = maxi(
		_next_experience_lock_sequence,
		int(player_data.get("last_experience_lock_sequence", 0)) + 1,
	)
	_next_pickup_sequence = maxi(
		_next_pickup_sequence, int(player_data.get("last_pickup_sequence", 0)) + 1,
	)
	_next_drop_sequence = maxi(
		_next_drop_sequence, int(player_data.get("last_drop_sequence", 0)) + 1,
	)
	_next_inventory_move_sequence = maxi(
		_next_inventory_move_sequence,
		int(player_data.get("last_inventory_move_sequence", 0)) + 1,
	)
	_next_death_protection_sequence = maxi(
		_next_death_protection_sequence,
		int(player_data.get("last_death_protection_sequence", 0)) + 1,
	)
	_next_consume_sequence = maxi(
		_next_consume_sequence, int(player_data.get("last_consume_sequence", 0)) + 1,
	)
	_next_gather_sequence = maxi(
		_next_gather_sequence, int(player_data.get("last_gather_sequence", 0)) + 1,
	)
	_next_bank_sequence = maxi(
		_next_bank_sequence, int(player_data.get("last_bank_sequence", 0)) + 1,
	)
	_next_merchant_sequence = maxi(
		_next_merchant_sequence, int(player_data.get("last_merchant_sequence", 0)) + 1,
	)
	_next_ammunition_sequence = maxi(
		_next_ammunition_sequence, int(player_data.get("last_ammunition_sequence", 0)) + 1,
	)
	_next_ring_sequence = maxi(
		_next_ring_sequence, int(player_data.get("last_ring_sequence", 0)) + 1,
	)
	_next_rune_sequence = maxi(
		_next_rune_sequence, int(player_data.get("last_rune_sequence", 0)) + 1,
	)
	_next_brew_sequence = maxi(
		_next_brew_sequence, int(player_data.get("last_brew_sequence", 0)) + 1,
	)
	_next_fletch_sequence = maxi(
		_next_fletch_sequence, int(player_data.get("last_fletch_sequence", 0)) + 1,
	)
	_next_gem_cut_sequence = maxi(
		_next_gem_cut_sequence, int(player_data.get("last_gem_cut_sequence", 0)) + 1,
	)
	_next_fire_sequence = maxi(
		_next_fire_sequence, int(player_data.get("last_fire_sequence", 0)) + 1,
	)
	_next_debug_skill_sequence = maxi(
		_next_debug_skill_sequence, int(player_data.get("last_debug_skill_sequence", 0)) + 1,
	)


func _sync_snapshot_world(snapshot: Dictionary) -> void:
	var full_reconciliation: bool = bool(snapshot.get("full_reconciliation", false))
	var target_payloads: Array = _materialize_target_payloads(snapshot, full_reconciliation)
	_sync_targets(
		target_payloads,
		snapshot.get("removed_target_ids", []),
		full_reconciliation,
	)
	if bool(snapshot.get("environment_included", false)):
		_sync_drops(snapshot.get("drops", []))
		_sync_fires(snapshot.get("fires", []))
		if bool(snapshot.get("environment_definitions_included", false)):
			_sync_gathering_spots(snapshot.get("gathering_spots", []))
			_sync_bank_chests(snapshot.get("bank_chests", []))
			_sync_merchants(snapshot.get("merchants", []))
		_sync_gathering_spot_states(snapshot.get("gathering_spot_states", []))
		_sync_merchant_stocks(snapshot.get("merchant_stocks", []))


func _materialize_target_payloads(snapshot: Dictionary, full_reconciliation: bool) -> Array:
	var previous_states := _target_states
	if full_reconciliation:
		_target_states = {}
	var payloads: Array = []
	var updates: Variant = snapshot.get("target_updates", [])
	if typeof(updates) != TYPE_ARRAY:
		return payloads
	for update_value: Variant in updates as Array:
		if typeof(update_value) != TYPE_DICTIONARY:
			continue
		var update := update_value as Dictionary
		var target_id: String = str(update.get("id", ""))
		if target_id.is_empty():
			continue
		var state: Dictionary = (_target_states.get(target_id, {}) as Dictionary).duplicate(true)
		for key: Variant in update.keys():
			state[key] = update[key]
		state["id"] = target_id
		var previous := previous_states.get(target_id, {}) as Dictionary
		var listener := _player_views.get(_local_player_id) as PlayerView
		if _audio_initialized and listener != null and not previous.is_empty() and update.has("telegraph_impact_pulse"):
			var boss_position := _snapshot_vector(state.get("position", {}))
			if listener.global_position.distance_to(boss_position) <= 40.0:
				sound_effects.play_boss_transition(previous, state, _action_pulse)
		_target_states[target_id] = state
		payloads.append(state)
	return payloads


func _apply_local_storage_snapshot(player_data: Dictionary, position: Vector3) -> void:
	var skills_data: Variant = player_data.get("skills", null)
	if player_data.has("skills") and typeof(skills_data) == TYPE_ARRAY:
		_apply_skills_snapshot(skills_data as Array)
		_skills_revision = int(player_data.get("skills_revision", _skills_revision))
	var inventory_data: Variant = player_data.get("inventory", null)
	if player_data.has("inventory") and typeof(inventory_data) == TYPE_DICTIONARY:
		_apply_inventory_snapshot(inventory_data as Dictionary)
		_protected_inventory_slots.clear()
		var protected_data: Variant = player_data.get("protected_inventory_slots", [])
		if typeof(protected_data) == TYPE_ARRAY:
			for slot: Variant in protected_data as Array:
				_protected_inventory_slots.append(int(slot))
		_protected_inventory_slots.sort()
		_protected_equipment.assign(player_data.get("protected_equipment", []))
		if int(player_data.get("last_death_protection_sequence", 0)) >= _next_death_protection_sequence - 1:
			_death_protection_window.set_pending(false)
		_inventory_revision = int(player_data.get("inventory_revision", _inventory_revision))
	var ammunition_data: Variant = player_data.get("ammunition_pouch", null)
	if player_data.has("ammunition_pouch") and typeof(ammunition_data) == TYPE_DICTIONARY:
		_apply_ammunition_pouch_snapshot(ammunition_data as Dictionary)
		_ammunition_pouch_revision = int(player_data.get(
			"ammunition_pouch_revision", _ammunition_pouch_revision,
		))
	var last_ammunition_sequence: int = int(player_data.get("last_ammunition_sequence", 0))
	_next_ammunition_sequence = maxi(_next_ammunition_sequence, last_ammunition_sequence + 1)
	var ring_data: Variant = player_data.get("ring_rack", null)
	if player_data.has("ring_rack") and typeof(ring_data) == TYPE_DICTIONARY:
		_apply_ring_rack_snapshot(ring_data as Dictionary)
		_ring_rack_revision = int(player_data.get("ring_rack_revision", _ring_rack_revision))
	var last_ring_sequence: int = int(player_data.get("last_ring_sequence", 0))
	_next_ring_sequence = maxi(_next_ring_sequence, last_ring_sequence + 1)
	var rune_data: Variant = player_data.get("rune_pouch", null)
	if player_data.has("rune_pouch") and typeof(rune_data) == TYPE_DICTIONARY:
		_apply_rune_pouch_snapshot(rune_data as Dictionary)
		_rune_pouch_revision = int(player_data.get("rune_pouch_revision", _rune_pouch_revision))
	var last_rune_sequence: int = int(player_data.get("last_rune_sequence", 0))
	_next_rune_sequence = maxi(_next_rune_sequence, last_rune_sequence + 1)
	var bank_data: Variant = player_data.get("bank", null)
	if player_data.has("bank") and typeof(bank_data) == TYPE_DICTIONARY:
		_apply_bank_snapshot(bank_data as Dictionary)
		_bank_revision = int(player_data.get("bank_revision", _bank_revision))
	var last_bank_sequence: int = int(player_data.get("last_bank_sequence", 0))
	_next_bank_sequence = maxi(_next_bank_sequence, last_bank_sequence + 1)
	_update_bank_proximity(position)
	_last_merchant_sequence = int(player_data.get("last_merchant_sequence", 0))
	_next_merchant_sequence = maxi(_next_merchant_sequence, _last_merchant_sequence + 1)
	_update_merchant_proximity(position)
	_update_crafting_station_proximity(position)


func _apply_local_production_progress_snapshot(player_data: Dictionary) -> bool:
	var inventory_selection_changed := false
	_last_consume_sequence = int(player_data.get("last_consume_sequence", 0))
	_next_food_consume_pulse = int(player_data.get("next_food_consume_pulse", 0))
	_next_potion_consume_pulse = int(player_data.get("next_potion_consume_pulse", 0))
	_next_consume_sequence = maxi(_next_consume_sequence, _last_consume_sequence + 1)
	if _last_consume_sequence >= _next_consume_sequence - 1 and not _queued_consume_item.is_empty():
		var consumed_item_id: String = _queued_consume_item
		_queued_consume_item = ""
		_queued_consume_slot = -1
		inventory_selection_changed = true
		var consumed_definition: Dictionary = CONSUMABLE_ITEMS.get(consumed_item_id, {}) as Dictionary
		if _audio_initialized:
			sound_effects.play_cue(&"potion_drink" if consumed_definition.get("cooldown_group") == "potion" else &"food_eat")
		var boost_description: String = str(consumed_definition.get("boost", ""))
		if consumed_definition.has("effect"):
			_append_game_message("%s • %s" % [IconCatalog.item_display_name(consumed_item_id), consumed_definition["effect"]])
		if not boost_description.is_empty():
			status_label.text = "%s active • %s" % [
				str(ITEM_DISPLAY_NAMES.get(consumed_item_id, consumed_item_id.replace("_", " ").capitalize())),
				boost_description,
			]
			_append_game_message(status_label.text)
	var brewing_revision: int = int(player_data.get("brewing_revision", _brewing_revision))
	var brewing_changed: bool = brewing_revision != _brewing_revision
	_last_brew_sequence = int(player_data.get(
		"last_brew_sequence", 0 if brewing_changed else _last_brew_sequence,
	))
	_next_brew_sequence = maxi(_next_brew_sequence, _last_brew_sequence + 1)
	var previous_brew_pending: bool = _brew_pending
	var previous_brew_remaining: int = _brew_remaining
	_brew_remaining = int(player_data.get(
		"brew_remaining", 0 if brewing_changed else _brew_remaining,
	))
	_next_brew_pulse = int(player_data.get(
		"next_brew_pulse", 0 if brewing_changed else _next_brew_pulse,
	))
	var brewing_result_text: String = str(player_data.get(
		"brewing_result", "" if brewing_changed else _brewing_result_text,
	))
	if _audio_initialized and brewing_changed and previous_brew_remaining > _brew_remaining and CONSUMABLE_ITEMS.has(brewing_result_text):
		sound_effects.play_cue(&"brewing_murky" if brewing_result_text == "murky_brew" else &"brewing_mix")
	_brewing_revision = brewing_revision
	if _brew_pending and _brew_remaining <= 0 and _last_brew_sequence >= _next_brew_sequence - 1:
		_brew_pending = false
		_sync_brewing_ui()
		_brewing_ui.clear_selection()
		status_label.text = "Brewing complete • Herblore XP gained"
		_append_game_message(status_label.text)
	elif _brew_remaining > 0:
		_brew_pending = true
		if brewing_result_text != _brewing_result_text or previous_brew_remaining != _brew_remaining:
			status_label.text = "Brewing… %d potion%s remaining" % [
				_brew_remaining, "" if _brew_remaining == 1 else "s",
			]
	_brewing_result_text = brewing_result_text
	if previous_brew_pending != _brew_pending or previous_brew_remaining != _brew_remaining:
		_sync_brewing_ui()
	var fletching_revision: int = int(player_data.get("fletching_revision", _fletching_revision))
	var fletching_changed: bool = fletching_revision != _fletching_revision
	_last_fletch_sequence = int(player_data.get(
		"last_fletch_sequence", 0 if fletching_changed else _last_fletch_sequence,
	))
	_next_fletch_sequence = maxi(_next_fletch_sequence, _last_fletch_sequence + 1)
	var previous_fletch_pending: bool = _fletch_pending
	var previous_fletch_remaining: int = _fletch_remaining
	_fletch_remaining = int(player_data.get(
		"fletch_remaining", 0 if fletching_changed else _fletch_remaining,
	))
	_next_fletch_pulse = int(player_data.get(
		"next_fletch_pulse", 0 if fletching_changed else _next_fletch_pulse,
	))
	var fletching_result_text: String = str(player_data.get(
		"fletching_result", "" if fletching_changed else _fletching_result_text,
	))
	_fletching_revision = fletching_revision
	var fletching_batch_message := ""
	if _audio_initialized and fletching_changed and previous_fletch_remaining > _fletch_remaining and fletching_result_text not in ["", "fletching", "fletching_stopped"]:
		fletching_batch_message = _play_fletching_completion_feedback(fletching_result_text)
	if _fletch_pending and _fletch_remaining <= 0 and _last_fletch_sequence >= _next_fletch_sequence - 1:
		_fletch_pending = false
		status_label.text = "%s • Fletching complete" % fletching_batch_message if not fletching_batch_message.is_empty() else "Fletching complete • Fletching XP gained"
		_append_game_message(status_label.text)
	elif _fletch_remaining > 0:
		_fletch_pending = true
		if fletching_result_text != _fletching_result_text or previous_fletch_remaining != _fletch_remaining:
			var progress_text := "%d batch%s remaining" % [_fletch_remaining, "" if _fletch_remaining == 1 else "es"]
			status_label.text = "%s • %s" % [fletching_batch_message, progress_text] if not fletching_batch_message.is_empty() else "Fletching… %s" % progress_text
	_fletching_result_text = fletching_result_text
	if previous_fletch_pending != _fletch_pending or previous_fletch_remaining != _fletch_remaining:
		_sync_fletching_ui()
	return inventory_selection_changed


func _apply_local_navigation_snapshot(
		player_data: Dictionary,
		snapshot_tick: int,
		acknowledged_sequence: int,
		correction: float,
) -> void:
	if _last_action_result.is_empty():
		_last_action_result = "none"
	var navigation_data: Variant = player_data.get("navigation_location", {})
	if typeof(navigation_data) == TYPE_DICTIONARY:
		var navigation_location: Dictionary = navigation_data
		_local_navigation_kind = str(navigation_location.get("kind", "unknown"))
		_local_navigation_id = str(navigation_location.get("id", ""))
	upper_level.set_navigation_location(_local_navigation_kind, _local_navigation_id)
	camera_rig.set_world_collision_mask(_active_collision_mask())
	diagnostics_label.text = "tick %d  |  sent %d  |  acknowledged %d  |  correction %.3f  |  %s:%s" % [
		snapshot_tick,
		_next_sequence - 1,
		acknowledged_sequence,
		correction,
		_local_navigation_kind,
		_local_navigation_id,
	]
	if not _last_network_error_code.is_empty():
		diagnostics_label.text += "  |  last error %s: %s" % [
			_last_network_error_code, _last_network_error_message,
		]


func _snapshot_vector(coordinates: Dictionary) -> Vector3:
	return Vector3(
		float(coordinates.get("x", 0.0)),
		float(coordinates.get("y", 0.0)),
		float(coordinates.get("z", 0.0)),
	)


func _snapshot_path(path_data: Variant) -> Array[Vector3]:
	var path: Array[Vector3] = []
	if typeof(path_data) != TYPE_ARRAY:
		return path
	for waypoint_data: Variant in path_data:
		if typeof(waypoint_data) == TYPE_DICTIONARY:
			path.append(_snapshot_vector(waypoint_data as Dictionary))
	return path


func _ensure_snapshot_player_view(player_id: String) -> PlayerView:
	var view: PlayerView = _player_views.get(player_id)
	if view != null:
		return view
	view = PLAYER_SCENE.instantiate() as PlayerView
	players.add_child(view)
	_player_views[player_id] = view
	view.set_combat_target_id(player_id)
	view.set_local_player(player_id == _local_player_id)
	if player_id == _local_player_id:
		camera_rig.follow(view)
		_ensure_attack_range_indicator(view)
	return view


func _refresh_pvp_targetability(_player_payloads: Array) -> void:
	for player_id_value: Variant in _player_views.keys():
		var player_id := str(player_id_value)
		var view := _player_views.get(player_id) as PlayerView
		if view == null:
			continue
		var state := _remote_player_states.get(player_id, {}) as Dictionary
		view.set_pvp_targetable(
			player_id != _local_player_id
			and _player_in_pvp_zone
			and bool(state.get("in_pvp_zone", false))
			and not bool(state.get("defeated", false))
		)


func _remove_departed_player_views(active_ids: Dictionary) -> void:
	for player_id: String in _player_views.keys():
		if active_ids.has(player_id):
			continue
		var departed: PlayerView = _player_views[player_id]
		if player_id == _local_player_id:
			camera_rig.follow(null)
		departed.queue_free()
		_player_views.erase(player_id)
		_remote_player_states.erase(player_id)


func _remove_player_views(player_ids: Variant) -> void:
	if typeof(player_ids) != TYPE_ARRAY:
		return
	for player_id_value: Variant in player_ids as Array:
		var player_id: String = str(player_id_value)
		if player_id.is_empty() or player_id == _local_player_id:
			continue
		var departed := _player_views.get(player_id) as PlayerView
		if departed != null:
			departed.queue_free()
			_player_views.erase(player_id)
		_remote_player_states.erase(player_id)


func _sync_targets(
	target_payloads: Variant,
	removed_target_ids: Variant = [],
	full_reconciliation: bool = true,
) -> void:
	if typeof(target_payloads) != TYPE_ARRAY:
		return
	var active_ids: Dictionary = {}
	for payload: Variant in target_payloads:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var target_data: Dictionary = payload
		var target_id: String = str(target_data.get("id", ""))
		var position_data: Variant = target_data.get("position", {})
		if target_id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue
		var view: TargetDummy = _target_views.get(target_id)
		if view == null:
			view = TARGET_SCENE.instantiate() as TargetDummy
			view.name = "Target_%s" % target_id
			targets.add_child(view)
			view.set_target_id(target_id)
			view.set_target_kind(str(target_data.get("kind", "dummy")))
			_target_views[target_id] = view
		var coordinates: Dictionary = position_data
		view.set_authoritative_position(Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		))
		view.set_defeated(bool(target_data.get("defeated", false)))
		var telegraph_position_data: Variant = target_data.get("telegraph_position", {})
		var telegraph_position := Vector3.ZERO
		if typeof(telegraph_position_data) == TYPE_DICTIONARY:
			telegraph_position = _snapshot_vector(telegraph_position_data as Dictionary)
		view.set_attack_telegraph(
			str(target_data.get("telegraph_type", "")),
			telegraph_position,
			float(target_data.get("telegraph_radius", 0.0)),
		)
		view.set_vulnerable_until(
			int(target_data.get("vulnerable_until_pulse", 0)),
			_action_pulse,
		)
		_target_states[target_id] = target_data.duplicate(true)
		active_ids[target_id] = true

	if full_reconciliation:
		for target_id: String in _target_views.keys():
			if active_ids.has(target_id):
				continue
			_remove_target_view(target_id)
	if typeof(removed_target_ids) == TYPE_ARRAY:
		for target_id_value: Variant in removed_target_ids as Array:
			_remove_target_view(str(target_id_value))


func _remove_target_view(target_id: String) -> void:
	if target_id.is_empty():
		return
	var departed := _target_views.get(target_id) as TargetDummy
	if departed != null:
		departed.queue_free()
		_target_views.erase(target_id)
	_target_states.erase(target_id)


func _sync_drops(drop_payloads: Variant) -> void:
	if typeof(drop_payloads) != TYPE_ARRAY:
		return
	var active_ids: Dictionary = {}
	var stack_layout_changed: bool = false
	for payload: Variant in drop_payloads:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var drop_data: Dictionary = payload
		var drop_id: String = str(drop_data.get("id", ""))
		var position_data: Variant = drop_data.get("position", {})
		if drop_id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue
		var view: LootDrop = _drop_views.get(drop_id)
		if view == null:
			view = LOOT_SCENE.instantiate() as LootDrop
			view.name = "Drop_%s" % drop_id
			drops.add_child(view)
			view.set_drop_id(drop_id)
			_drop_views[drop_id] = view
			stack_layout_changed = true
		view.set_item_id(
			str(drop_data.get("item_id", "")),
			int(drop_data.get("quantity", 1)),
		)
		view.set_world_interactable(not bool(drop_data.get("infinite", false)))
		_drop_states[drop_id] = drop_data.duplicate(true)
		var coordinates: Dictionary = position_data
		view.position = Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		)
		active_ids[drop_id] = true

	for drop_id: String in _drop_views.keys():
		if active_ids.has(drop_id):
			continue
		var collected: LootDrop = _drop_views[drop_id]
		collected.queue_free()
		_drop_views.erase(drop_id)
		_drop_states.erase(drop_id)
		stack_layout_changed = true
	if stack_layout_changed:
		_arrange_drop_stacks()
	_update_test_supply_hud()


func _arrange_drop_stacks() -> void:
	var stacks: Dictionary = {}
	for drop_id: String in _drop_views.keys():
		var state: Dictionary = _drop_states.get(drop_id, {}) as Dictionary
		var position_data: Variant = state.get("position", {})
		if typeof(position_data) != TYPE_DICTIONARY:
			continue
		var coordinates := position_data as Dictionary
		var key := "%.2f:%.2f:%.2f" % [
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		]
		var stack: Array = stacks.get(key, []) as Array
		stack.append(drop_id)
		stacks[key] = stack
	for stack_data: Variant in stacks.values():
		var stack := stack_data as Array
		stack.sort_custom(_drop_is_newer)
		for index: int in range(stack.size()):
			var view := _drop_views.get(str(stack[index])) as LootDrop
			if view != null and is_instance_valid(view):
				view.set_stack_top(index == 0)


func _drop_is_newer(left_id: String, right_id: String) -> bool:
	var left_sequence: int = _drop_sequence(left_id)
	var right_sequence: int = _drop_sequence(right_id)
	if left_sequence != right_sequence:
		return left_sequence > right_sequence
	return left_id > right_id


func _drop_sequence(drop_id: String) -> int:
	if not drop_id.begins_with("drop-"):
		return -1
	return int(drop_id.trim_prefix("drop-"))


func _sync_gathering_spots(spot_payloads: Variant) -> void:
	if typeof(spot_payloads) != TYPE_ARRAY:
		return
	var active_ids: Dictionary = {}
	for payload: Variant in spot_payloads:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var spot_data: Dictionary = payload
		var spot_id: String = str(spot_data.get("id", ""))
		var position_data: Variant = spot_data.get("position", {})
		if spot_id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue
		var view := _gathering_views.get(spot_id) as GatheringSpot
		if view == null:
			view = GATHERING_SCENE.instantiate() as GatheringSpot
			view.name = "Gathering_%s" % spot_id
			gathering_spots.add_child(view)
			view.set_spot(
				spot_id,
				str(spot_data.get("name", spot_id.capitalize())),
				str(spot_data.get("skill", "gathering")),
				str(spot_data.get("station", "")),
			)
			_gathering_views[spot_id] = view
		view.set_amount(int(spot_data.get("current_amount", 0)), int(spot_data.get("maximum_amount", 0)))
		var coordinates: Dictionary = position_data
		view.position = Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		)
		_gathering_states[spot_id] = spot_data.duplicate(true)
		active_ids[spot_id] = true

	for spot_id: String in _gathering_views.keys():
		if active_ids.has(spot_id):
			continue
		var departed := _gathering_views.get(spot_id) as GatheringSpot
		if departed != null:
			departed.queue_free()
		_gathering_views.erase(spot_id)
		_gathering_states.erase(spot_id)


func _sync_gathering_spot_states(state_payloads: Variant) -> void:
	if typeof(state_payloads) != TYPE_ARRAY:
		return
	for payload: Variant in state_payloads as Array:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var state_data := payload as Dictionary
		var spot_id: String = str(state_data.get("id", ""))
		if spot_id.is_empty():
			continue
		var view := _gathering_views.get(spot_id) as GatheringSpot
		if view == null:
			continue
		var current_amount: int = int(state_data.get("current_amount", 0))
		var maximum_amount: int = int(state_data.get("maximum_amount", 0))
		view.set_amount(current_amount, maximum_amount)
		var existing_state := _gathering_states.get(spot_id, {}) as Dictionary
		existing_state["current_amount"] = current_amount
		existing_state["maximum_amount"] = maximum_amount
		_gathering_states[spot_id] = existing_state


func _sync_bank_chests(chest_payloads: Variant) -> void:
	if typeof(chest_payloads) != TYPE_ARRAY:
		return
	var active_ids: Dictionary = {}
	for payload: Variant in chest_payloads:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var chest_data: Dictionary = payload
		var chest_id: String = str(chest_data.get("id", ""))
		var position_data: Variant = chest_data.get("position", {})
		if chest_id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue
		var view := _bank_chest_views.get(chest_id) as BankChest
		if view == null:
			view = BANK_CHEST_SCENE.instantiate() as BankChest
			view.name = "Bank_%s" % chest_id
			bank_chests.add_child(view)
			view.set_chest(chest_id, str(chest_data.get("name", "Bank Chest")), float(chest_data.get("range", 2.5)))
			_bank_chest_views[chest_id] = view
		var coordinates: Dictionary = position_data
		view.position = Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		)
		_bank_chest_states[chest_id] = chest_data.duplicate(true)
		active_ids[chest_id] = true

	for chest_id: String in _bank_chest_views.keys():
		if active_ids.has(chest_id):
			continue
		var departed := _bank_chest_views.get(chest_id) as BankChest
		if departed != null:
			departed.queue_free()
		_bank_chest_views.erase(chest_id)
		_bank_chest_states.erase(chest_id)
		if chest_id == _active_bank_chest_id or chest_id == _pending_bank_chest_id:
			_close_bank()


func _sync_merchants(payloads: Variant) -> void:
	if typeof(payloads) != TYPE_ARRAY:
		return
	var active_ids: Dictionary = {}
	for payload: Variant in payloads as Array:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var data := payload as Dictionary
		var merchant_id: String = str(data.get("id", ""))
		var position_data: Variant = data.get("position", {})
		if merchant_id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue
		var view := _merchant_views.get(merchant_id) as MerchantView
		if view == null:
			view = MERCHANT_SCENE.instantiate() as MerchantView
			view.name = "Merchant_%s" % merchant_id
			merchants.add_child(view)
			view.configure(merchant_id, str(data.get("name", "Shopkeeper")), float(data.get("range", 3.0)))
			_merchant_views[merchant_id] = view
		var coordinates := position_data as Dictionary
		view.position = Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		)
		var previous_state := _merchant_states.get(merchant_id, {}) as Dictionary
		var next_state: Dictionary = data.duplicate(true)
		next_state["stock"] = previous_state.get("stock", [])
		_merchant_states[merchant_id] = next_state
		active_ids[merchant_id] = true
	for merchant_id: String in _merchant_views.keys():
		if active_ids.has(merchant_id):
			continue
		var departed := _merchant_views.get(merchant_id) as MerchantView
		if departed != null:
			departed.queue_free()
		_merchant_views.erase(merchant_id)
		_merchant_states.erase(merchant_id)
		if merchant_id == _active_merchant_id or merchant_id == _pending_merchant_id:
			_close_merchant()


func _sync_merchant_stocks(payloads: Variant) -> void:
	if typeof(payloads) != TYPE_ARRAY:
		return
	for payload: Variant in payloads as Array:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var data := payload as Dictionary
		var merchant_id: String = str(data.get("id", ""))
		if merchant_id.is_empty() or not _merchant_states.has(merchant_id):
			continue
		var stock: Variant = data.get("stock", [])
		var state := _merchant_states.get(merchant_id, {}) as Dictionary
		var previous_stock: Variant = state.get("stock", [])
		state["stock"] = stock.duplicate(true) if typeof(stock) == TYPE_ARRAY else []
		_merchant_states[merchant_id] = state
		if merchant_id == _active_merchant_id and merchant_window.visible and previous_stock != stock:
			merchant_window.render_stock(stock as Array if typeof(stock) == TYPE_ARRAY else [])


func _play_gathering_sound(result: String) -> void:
	if _gathering_result_is_rejection(result):
		sound_effects.play_feedback(&"action_rejected")
	elif result == "fishing":
		var spot := _gathering_states.get(_gathering_spot, {}) as Dictionary
		sound_effects.play_cue(&"fishing_cage_set" if spot.get("recipe_id") == "raw_lobster" else &"fishing_cast")
	elif result.begins_with("caught_raw_"):
		sound_effects.play_cue(&"fishing_catch")
	elif result.begins_with("smelted_"):
		sound_effects.play_cue(&"smelting_bar")
	elif result.begins_with("crafted_") and result.ends_with("_runes"):
		sound_effects.play_cue(&"rune_craft")
	elif result.begins_with("forged_"):
		var reward := result.trim_prefix("forged_")
		for recipe: Dictionary in _recipes_for_station("smelting"):
			if recipe.get("group") == "jewellery" and recipe.get("reward_item") == reward:
				sound_effects.play_cue(&"jewellery_cast")
				return
		sound_effects.play_cue(&"smithing_forge")
	elif result.begins_with("reinforced_"):
		sound_effects.play_cue(&"smithing_upgrade")
	elif result == "completed_agility_obstacle":
		sound_effects.play_cue(&"agility_land")
	elif result == "prayer_restored":
		sound_effects.play_cue(&"altar_restore")
	elif result in ["sacrificed_bone", "sacrificed_all_bones"]:
		sound_effects.play_cue(&"altar_offering")
	elif result.begins_with("mined_") or result.begins_with("found_uncut_"):
		if result.begins_with("found_uncut_"):
			sound_effects.play_cue(&"mining_gem_find")
		sound_effects.play_action(&"mining")
	elif result.begins_with("chopped_"):
		sound_effects.play_action(&"woodcutting")
	elif result == "burnt_fish":
		sound_effects.play_action(&"cooking_burn")
	elif result.begins_with("cooked_"):
		sound_effects.play_action(&"cooking")


func _gathering_result_is_rejection(result: String) -> bool:
	return (
		result.begins_with("missing_")
		or result.begins_with("requires_")
		or result in [
			"inventory_full", "tree_depleted", "vein_depleted", "fishing_spot_depleted", "reinforcement_failed",
		]
	)


func _process_combat_events(snapshot: Dictionary) -> void:
	var events_data: Variant = snapshot.get("combat_events", [])
	if typeof(events_data) != TYPE_ARRAY:
		return
	var events: Array = events_data

	if not _combat_events_initialized:
		for payload: Variant in events:
			if typeof(payload) == TYPE_DICTIONARY:
				_last_combat_event_id = maxi(
					_last_combat_event_id,
					int((payload as Dictionary).get("id", 0)),
				)
		_combat_events_initialized = true
		return

	for payload: Variant in events:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var event: Dictionary = payload
		var event_id: int = int(event.get("id", 0))
		if event_id <= _last_combat_event_id:
			continue
		_last_combat_event_id = event_id
		var event_type: String = str(event.get("type", ""))
		if event_type == "wrath":
			var wrath_source_id: String = str(event.get("source_id", ""))
			var wrath_source := _player_views.get(wrath_source_id) as PlayerView
			if wrath_source != null:
				wrath_source.play_wrath_burst()
			if wrath_source_id == _local_player_id:
				sound_effects.play_feedback(&"prayer_on")
			continue
		if event_type != "damage" and event_type != "missed" and event_type != "dodged":
			continue
		var source_id: String = str(event.get("source_id", ""))
		var target_id: String = str(event.get("target_id", ""))
		var amount: int = int(event.get("amount", 0))
		var spell_id: String = str(event.get("spell_id", ""))
		var source: PlayerView = _player_views.get(source_id)
		var target: PlayerView = _player_views.get(target_id)
		var dummy_view: TargetDummy = _dummy_view_for_id(target_id)
		var local_combat: bool = source_id == _local_player_id or target_id == _local_player_id
		var weapon_id: String = source.equipped_weapon() if source != null else "unarmed"
		var feedback_color: Color = _combat_damage_color(source_id, weapon_id, spell_id)
		var avoidance_text: String = "MISS"
		if local_combat and source != null:
			if spell_id.is_empty():
				sound_effects.play_weapon_attack(weapon_id)
			else:
				sound_effects.play_spell_cast()
		if dummy_view != null:
			if source == null:
				continue
			var impact_delay: float = (
				source.play_spell_attack(dummy_view.global_position, spell_id)
				if not spell_id.is_empty()
				else source.play_weapon_attack(dummy_view.global_position)
			)
			_play_dummy_impact_after_delay(
				dummy_view,
				event_type,
				amount,
				source.global_position,
				impact_delay,
				local_combat,
				weapon_id,
				spell_id,
				feedback_color,
				avoidance_text,
			)
		elif target != null:
			if source != null:
				if not spell_id.is_empty():
					source.play_spell_attack(target.global_position, spell_id)
				else:
					source.play_weapon_attack(target.global_position)
			elif _dummy_view_for_id(source_id) != null:
				var attacking_dummy: TargetDummy = _dummy_view_for_id(source_id)
				attacking_dummy.play_attack(target.global_position)
			if event_type == "damage":
				if amount <= 0:
					target.play_block()
					if local_combat:
						sound_effects.play_feedback(&"block")
				else:
					target.play_hit(amount, feedback_color)
					if local_combat:
						sound_effects.play_combat_impact(weapon_id, target.wears_plate_armour(), spell_id)
			else:
				target.play_dodge(avoidance_text)
				if local_combat:
					var avoidance_sound: StringName = &"miss" if event_type == "missed" else &"dodge"
					sound_effects.play_feedback(avoidance_sound)


func _is_shortbow_weapon(weapon_id: String) -> bool:
	return weapon_id == "shortbow" or weapon_id.ends_with("_shortbow")


func _is_magic_focus_weapon(weapon_id: String) -> bool:
	return weapon_id.ends_with("_wand") or weapon_id.ends_with("_staff")


func _combat_damage_color(source_id: String, weapon_id: String, spell_id: String) -> Color:
	if not spell_id.is_empty():
		match spell_id:
			"fire_bolt": return Color(1.0, 0.24, 0.08)
			"water_bolt": return Color(0.2, 0.58, 1.0)
			"earth_bolt": return Color(0.3, 0.82, 0.32)
			"holy_bolt": return Color(1.0, 0.82, 0.15)
			"dark_bolt": return Color(0.68, 0.3, 0.92)
			_: return Color(0.86, 0.9, 1.0)
	if _is_shortbow_weapon(weapon_id) or weapon_id == "one_handed_crossbow":
		return Color(1.0, 0.72, 0.18)
	var source_state: Dictionary = _target_states.get(source_id, {}) as Dictionary
	match str(source_state.get("attack_type", "")):
		"magic": return Color(0.62, 0.38, 1.0)
		"ranged": return Color(1.0, 0.72, 0.18)
		_: return Color(1.0, 0.26, 0.18)


func _dummy_view_for_id(target_id: String) -> TargetDummy:
	return _target_views.get(target_id) as TargetDummy


func _play_dummy_impact_after_delay(
	dummy_view: TargetDummy,
	event_type: String,
	amount: int,
	source_position: Vector3,
	delay: float,
	play_sound: bool,
	weapon_id: String,
	spell_id: String,
	feedback_color: Color,
	avoidance_text: String,
) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if not is_instance_valid(dummy_view):
		return
	if event_type == "damage":
		if amount <= 0:
			dummy_view.play_block()
			if play_sound:
				sound_effects.play_feedback(&"block")
		else:
			dummy_view.play_hit(amount, source_position, feedback_color)
			if play_sound:
				sound_effects.play_combat_impact(weapon_id, false, spell_id)
	else:
		dummy_view.play_dodge(avoidance_text)
		if play_sound:
			var avoidance_sound: StringName = &"miss" if event_type == "missed" else &"dodge"
			sound_effects.play_feedback(avoidance_sound)


func _on_server_error(code: String, message: String) -> void:
	_last_network_error_code = code
	_last_network_error_message = message
	status_label.text = _friendly_server_error(code, message)
	if code.ends_with("_rejected"):
		sound_effects.play_feedback(&"action_rejected")
	if code == "death_protection_rejected":
		_death_protection_window.set_pending(false)
	if code == "combat_style_rejected":
		_queued_combat_style = ""
		_update_combat_styles_hud()
	if code == "prayer_rejected":
		_queued_prayer_id = ""
		_update_prayer_hud()
	if code == "spell_rejected":
		_spell_selection_pending = false
		_queued_spell = ""
		_update_magic_hud()
	if code == "alchemy_rejected":
		_alchemy_awaiting = 0
		_refresh_alchemy()
	if code == "equipment_rejected":
		_next_equipment_sequence = _last_equipment_sequence + 1
		if _queued_drop_after_unequip == _queued_item:
			_queued_drop_after_unequip = ""
		_queued_item = ""
		_queued_unequip = false
		_update_inventory_hud()
		_update_equipment_hud()
	if code == "consume_rejected":
		_next_consume_sequence = _last_consume_sequence + 1
		_queued_consume_item = ""
		_queued_consume_slot = -1
		_update_inventory_hud()
	if code == "brew_rejected":
		_brew_pending = false
		_brew_remaining = 0
		_next_brew_sequence = _last_brew_sequence + 1
		status_label.text = "Brewing failed: %s" % message
		_sync_brewing_ui()
	if code == "fletch_rejected":
		_fletch_pending = false
		_fletch_remaining = 0
		_next_fletch_sequence = _last_fletch_sequence + 1
		status_label.text = "Fletching failed: %s" % message
		_sync_fletching_ui()
	if code == "gather_rejected":
		_next_gather_sequence = _last_gather_sequence + 1
	if code == "merchant_rejected":
		_next_merchant_sequence = _last_merchant_sequence + 1
	if code == "command_rejected":
		var local_view: PlayerView = _player_views.get(_local_player_id)
		if local_view != null:
			local_view.cancel_prediction()
	_append_game_message(status_label.text, true)


func _friendly_server_error(code: String, message: String) -> String:
	if code == "command_rejected" and message.to_lower().begins_with("find path:"):
		if _combat_debug_hud_visible:
			return message
		return "You cannot walk there."
	if code != "gather_rejected":
		return message.replace("_", " ").capitalize()
	var readable := message.replace("_", " ")
	if readable.contains("required smelting inputs"):
		return "You do not have the ores required for that smelting recipe."
	if readable.contains("required forging inputs"):
		return "You do not have the bars required for that smithing recipe."
	if readable.contains("required cooking inputs"):
		return "You do not have the ingredients required for that cooking recipe."
	if readable == "inventory is full":
		return "Your inventory is full."
	if readable.contains("smelting recipe") and readable.contains("does not exist"):
		return "That smelting recipe is unavailable."
	if readable.contains("forging recipe") and readable.contains("does not exist"):
		return "That smithing recipe is unavailable."
	if readable.contains("cooking recipe") and readable.contains("does not exist"):
		return "That cooking recipe is unavailable."
	if readable.contains(" level ") and readable.ends_with(" is required"):
		return readable.capitalize() + "."
	if readable.contains("is depleted"):
		return "That resource is depleted right now."
	if readable.contains("find gathering path") or readable.contains("empty path"):
		return "You cannot reach the %s from here." % _gather_error_target_name()
	if readable == "bones are required":
		return "You need bones to make that sacrifice."
	if readable.contains("is not available at altar"):
		return "That prayer set is not available at this altar."
	if readable.contains("does not exist"):
		return "That gathering target is no longer available."
	if readable.contains("sequence"):
		return "That %s action could not be started. Please try again." % _gather_error_activity()
	return "You cannot start %s right now." % _gather_error_activity()


func _gather_error_activity() -> String:
	var state: Dictionary = _gathering_states.get(_last_gather_request_spot_id, {}) as Dictionary
	match str(state.get("station", "")):
		"smelting": return "smelting"
		"forging": return "smithing"
		"cooking": return "cooking"
		"fishing": return "fishing"
		"prayer_altar": return "prayer"
		"runecrafting": return "runecrafting"
	match str(state.get("skill", "")):
		"mining": return "mining"
		"woodcutting": return "woodcutting"
		"agility": return "agility training"
	return "that action"


func _gather_error_target_name() -> String:
	var state: Dictionary = _gathering_states.get(_last_gather_request_spot_id, {}) as Dictionary
	var target_name: String = str(state.get("name", "target")).strip_edges().to_lower()
	return target_name if not target_name.is_empty() else "target"


func _configure_player_menu() -> void:
	var tab_icons: Dictionary = {
		"Styles": TAB_STYLES_ICON,
		"Inventory": TAB_INVENTORY_ICON,
		"Skills": TAB_SKILLS_ICON,
		"Equipment": TAB_EQUIPMENT_ICON,
		"Magic": TAB_MAGIC_ICON,
		"Prayer": TAB_PRAYER_ICON,
	}
	var tab_rows: Array[HBoxContainer] = [
		inventory_active_tab_button.get_parent() as HBoxContainer,
		skills_active_tab_button.get_parent() as HBoxContainer,
		equipment_active_tab_button.get_parent() as HBoxContainer,
		magic_active_tab_button.get_parent() as HBoxContainer,
		prayer_active_tab_button.get_parent() as HBoxContainer,
		styles_active_tab_button.get_parent() as HBoxContainer,
		settings_inventory_tab_button.get_parent() as HBoxContainer,
	]
	var tab_order: Array[String] = ["Styles", "Skills", "Inventory", "Equipment", "Magic", "Prayer"]
	for tab_row: HBoxContainer in tab_rows:
		var combat_button := tab_row.get_node("Combat") as Button
		combat_button.visible = false
		for tab_index: int in range(tab_order.size()):
			tab_row.move_child(tab_row.get_node(tab_order[tab_index]), tab_index)
		for tab_name_value: Variant in tab_icons.keys():
			var tab_name: String = str(tab_name_value)
			var tab_button := tab_row.get_node(tab_name) as Button
			tab_button.custom_minimum_size = Vector2(84, 64)
			tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tab_button.text = ""
			tab_button.icon = tab_icons[tab_name] as Texture2D
			tab_button.expand_icon = true
			tab_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tab_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
			tab_button.add_theme_constant_override("icon_max_width", 52)
			tab_button.tooltip_text = "%s  •  %d" % [tab_name, int(HUD_TAB_HOTKEYS[tab_name])]
		tab_row.visible = false
	(inventory_settings_button.get_parent().get_parent().get_parent() as PanelContainer).visible = false
	($UI/SettingsHUD/Margin/VBox/UtilityTabs as PanelContainer).visible = false
	var persistent_tabs: Dictionary = {
		"Styles": menu_styles_tab,
		"Skills": menu_skills_tab,
		"Inventory": menu_inventory_tab,
		"Equipment": menu_equipment_tab,
		"Magic": menu_magic_tab,
		"Prayer": menu_prayer_tab,
		"Settings": menu_settings_tab,
		"Account": menu_account_tab,
	}
	for tab_name_value: Variant in persistent_tabs.keys():
		var tab_name: String = str(tab_name_value)
		var tab_button := persistent_tabs[tab_name] as Button
		tab_button.icon = (
			TAB_SETTINGS_ICON if tab_name == "Settings"
			else TAB_ACCOUNT_ICON if tab_name == "Account"
			else tab_icons[tab_name] as Texture2D
		)
		tab_button.expand_icon = true
		tab_button.custom_minimum_size = Vector2(78, 62)
		tab_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		tab_button.add_theme_constant_override("icon_max_width", 50)
		_style_menu_tab_button(tab_button)
		tab_button.tooltip_text = (
			"%s  •  %d" % [tab_name, int(HUD_TAB_HOTKEYS[tab_name])]
			if HUD_TAB_HOTKEYS.has(tab_name)
			else tab_name
		)
	(combat_tab_button.get_parent() as HBoxContainer).visible = false
	_show_styles_tab()


func _style_menu_tab_button(tab_button: Button) -> void:
	var empty_style := StyleBoxEmpty.new()
	for state: String in ["normal", "focus", "disabled"]:
		tab_button.add_theme_stylebox_override(state, empty_style)

	var hover_style := StyleBoxFlat.new()
	hover_style.bg_color = Color(0.38, 0.28, 0.68, 0.12)
	hover_style.border_width_bottom = 2
	hover_style.border_color = Color(0.56, 0.43, 0.88, 0.75)
	hover_style.corner_radius_top_left = 6
	hover_style.corner_radius_top_right = 6
	tab_button.add_theme_stylebox_override("hover", hover_style)

	var selected_style := StyleBoxFlat.new()
	selected_style.bg_color = Color.TRANSPARENT
	selected_style.border_width_bottom = 4
	selected_style.border_color = Color(0.68, 0.48, 1.0, 1.0)
	tab_button.add_theme_stylebox_override("pressed", selected_style)
	tab_button.add_theme_stylebox_override("hover_pressed", selected_style)


func _show_hud_tab_hotkey(hotkey: int) -> void:
	match hotkey:
		1: _show_styles_tab()
		2: _show_skills_tab()
		3: _show_inventory_tab()
		4: _show_equipment_tab()
		5: _show_magic_tab()
		6: _show_prayer_tab()


func _configure_detailed_stats_button() -> void:
	detailed_stats_button.icon = TAB_STYLES_ICON
	detailed_stats_button.expand_icon = true
	detailed_stats_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detailed_stats_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	detailed_stats_button.add_theme_constant_override("icon_max_width", 46)
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.055, 0.07, 0.085, 0.96)
	normal_style.border_width_left = 2
	normal_style.border_width_top = 2
	normal_style.border_width_right = 2
	normal_style.border_width_bottom = 2
	normal_style.border_color = Color(0.28, 0.34, 0.4, 0.95)
	normal_style.corner_radius_top_left = 7
	normal_style.corner_radius_top_right = 7
	normal_style.corner_radius_bottom_left = 7
	normal_style.corner_radius_bottom_right = 7
	detailed_stats_button.add_theme_stylebox_override("normal", normal_style)
	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.border_color = Color(0.42, 0.7, 0.88, 1.0)
	detailed_stats_button.add_theme_stylebox_override("hover", hover_style)


func _configure_death_protection_button() -> void:
	death_protection_button.text = ""
	death_protection_button.icon = DEATH_PROTECTION_ICON
	death_protection_button.expand_icon = true
	death_protection_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_protection_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	death_protection_button.add_theme_constant_override("icon_max_width", 46)
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.055, 0.07, 0.085, 0.96)
	normal_style.set_border_width_all(2)
	normal_style.border_color = Color(0.48, 0.4, 0.22, 0.95)
	normal_style.set_corner_radius_all(7)
	death_protection_button.add_theme_stylebox_override("normal", normal_style)
	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.border_color = Color(0.98, 0.78, 0.28, 1.0)
	death_protection_button.add_theme_stylebox_override("hover", hover_style)


func _refresh_death_protection() -> void:
	var equipped: Array[Dictionary] = []
	for slot: Dictionary in _equipment_slots():
		var id := str(slot.get("item", ""))
		if id.is_empty():
			continue
		var key := "book:" + id if slot.slot == "spellbook" else "gear:" + str(slot.get("instance", ""))
		equipped.append({"item_id": id, "quantity": 1, "key": key, "reinforcement": slot.get("reinforcement", 0)})
	for group: Array in [["gear:", _ring_rack_items], ["ammo:", _ammunition_pouch_items], ["rune:", _rune_pouch_items]]:
		for entry: Dictionary in group[1]:
			var item := entry.duplicate()
			item["key"] = str(group[0]) + str(item.get("instance_id", "") if group[0] == "gear:" else item.item_id)
			equipped.append(item)
	_death_protection_window.update_data(_inventory_items, _protected_inventory_slots, equipped, _protected_equipment)


func _show_death_protection() -> void:
	_refresh_death_protection()
	_death_protection_window.open()


func _request_death_protection(slots: Array[int], keys: Array[String]) -> void:
	if _player_defeated:
		return
	if network.send_death_protection(_next_death_protection_sequence, slots, keys):
		_death_protection_window.set_pending(true)
		_next_death_protection_sequence += 1
		status_label.text = "Updating items kept on death…"


func _on_death_protection_feedback(message: String) -> void:
	status_label.text = message
	_append_game_message(message, true)


func _toggle_combat_debug_hud() -> void:
	if _combat_debug_hud_visible:
		_show_styles_tab()
	else:
		_show_combat_tab()


func _load_client_settings() -> void:
	var config := ConfigFile.new()
	var music_volume: float = 40.0
	var effects_volume: float = 65.0
	var show_diagnostics: bool = true
	var show_xp_tracker: bool = true
	if config.load(_client_settings_path) == OK:
		music_volume = clampf(float(config.get_value("audio", "music_volume", music_volume)), 0.0, 100.0)
		effects_volume = clampf(float(config.get_value("audio", "effects_volume", effects_volume)), 0.0, 100.0)
		show_diagnostics = bool(config.get_value("interface", "show_diagnostics", show_diagnostics))
		show_xp_tracker = bool(config.get_value("interface", "show_xp_tracker", show_xp_tracker))
	settings_music_slider.set_value_no_signal(music_volume)
	settings_effects_slider.set_value_no_signal(effects_volume)
	settings_diagnostics_toggle.set_pressed_no_signal(show_diagnostics)
	settings_xp_tracker_toggle.set_pressed_no_signal(show_xp_tracker)
	_apply_music_volume(music_volume)
	_apply_effects_volume(effects_volume)
	settings_music_value.text = "%d%%" % roundi(music_volume)
	settings_effects_value.text = "%d%%" % roundi(effects_volume)
	diagnostics_label.visible = show_diagnostics
	xp_tracker_hud.visible = show_xp_tracker


func _save_client_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume", settings_music_slider.value)
	config.set_value("audio", "effects_volume", settings_effects_slider.value)
	config.set_value("interface", "show_diagnostics", settings_diagnostics_toggle.button_pressed)
	config.set_value("interface", "show_xp_tracker", settings_xp_tracker_toggle.button_pressed)
	config.save(_client_settings_path)


func _on_music_volume_changed(volume: float) -> void:
	_apply_music_volume(volume)
	settings_music_value.text = "%d%%" % roundi(volume)
	_save_client_settings()


func _apply_music_volume(volume: float) -> void:
	var music_bus_index := AudioServer.get_bus_index(&"Music")
	if music_bus_index < 0:
		return
	var normalized_volume := clampf(volume / 100.0, 0.0, 1.0)
	AudioServer.set_bus_mute(music_bus_index, normalized_volume <= 0.0)
	if normalized_volume > 0.0:
		AudioServer.set_bus_volume_db(music_bus_index, linear_to_db(normalized_volume))


func _on_effects_volume_changed(volume: float) -> void:
	_apply_effects_volume(volume)
	settings_effects_value.text = "%d%%" % roundi(volume)
	_save_client_settings()


func _apply_effects_volume(volume: float) -> void:
	var effects_bus_index := AudioServer.get_bus_index(&"SFX")
	if effects_bus_index < 0:
		return
	var normalized_volume := clampf(volume / 100.0, 0.0, 1.0)
	AudioServer.set_bus_mute(effects_bus_index, normalized_volume <= 0.0)
	if normalized_volume > 0.0:
		AudioServer.set_bus_volume_db(effects_bus_index, linear_to_db(normalized_volume))


func _on_diagnostics_toggled(visible: bool) -> void:
	diagnostics_label.visible = visible
	_save_client_settings()


func _on_xp_tracker_toggled(visible: bool) -> void:
	xp_tracker_hud.visible = visible
	_save_client_settings()


func _on_experience_lock_toggled(locked: bool) -> void:
	if _last_experience_lock_sequence < _next_experience_lock_sequence - 1:
		settings_disable_xp_toggle.set_pressed_no_signal(_experience_locked)
		return
	if network.send_experience_lock(_next_experience_lock_sequence, locked):
		_next_experience_lock_sequence += 1
		status_label.text = "Disabling all XP gain…" if locked else "Enabling XP gain…"
	else:
		settings_disable_xp_toggle.set_pressed_no_signal(_experience_locked)


func _begin_hud_editing_from_settings() -> void:
	_set_hud_edit_mode(true)
	status_label.text = "HUD editing enabled • F10 saves and closes"


func _reset_hud_layout_from_settings() -> void:
	_reset_hud_layout()
	status_label.text = "HUD layout reset"


func _setup_hud_layout() -> void:
	var menu_panels: Array[Control] = [
		combat_hud, inventory_hud, skills_hud, equipment_hud, magic_hud, prayer_hud, styles_hud, settings_hud,
	]
	var default_menu_position: Vector2 = inventory_hud.global_position - Vector2(
		0.0,
		menu_tabs_hud.size.y + MENU_TAB_BAR_GAP,
	)
	for panel: Control in menu_panels:
		panel.size = MENU_HUD_BASE_SIZE
		panel.global_position = default_menu_position
	menu_tabs_hud.global_position = default_menu_position - Vector2(
		0.0,
		menu_tabs_hud.size.y + MENU_TAB_BAR_GAP,
	)
	menu_utility_tabs_hud.global_position = default_menu_position + Vector2(
		0.0,
		MENU_HUD_BASE_SIZE.y + MENU_TAB_BAR_GAP,
	)
	_register_hud_group("player", [player_vitals_hud], player_vitals_hud)
	_register_hud_group("chat", [chat_hud], chat_hud)
	_register_hud_group("xp", [xp_tracker_hud], xp_tracker_hud)
	_register_hud_group("target", [target_hud], target_hud)
	_register_hud_group(
		"menu",
		menu_panels,
		inventory_hud,
	)
	_load_hud_layout()
	_create_hud_edit_handles()
	get_viewport().size_changed.connect(_on_hud_viewport_resized)
	_clamp_all_hud_groups()
	_refresh_hud_edit_handles()


func _register_hud_group(group_id: String, panels: Array, reference_panel: Control) -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var position_ratio := Vector2(
		reference_panel.global_position.x / maxf(1.0, viewport_size.x),
		reference_panel.global_position.y / maxf(1.0, viewport_size.y),
	)
	_hud_groups[group_id] = {
		"panels": panels,
		"position": reference_panel.global_position,
		"scale": 1.0,
		"default_position_ratio": position_ratio,
		"default_scale": 1.0,
	}


func _create_hud_edit_handles() -> void:
	for group_id_value: Variant in _hud_groups.keys():
		var group_id: String = str(group_id_value)
		var move_handle := Button.new()
		move_handle.name = "HudMove_%s" % group_id
		move_handle.text = "MOVE  %s" % group_id.capitalize()
		move_handle.focus_mode = Control.FOCUS_NONE
		move_handle.mouse_default_cursor_shape = Control.CURSOR_MOVE
		move_handle.z_index = 100
		move_handle.visible = false
		move_handle.gui_input.connect(_on_hud_move_handle_input.bind(group_id))
		$UI.add_child(move_handle)


		var resize_handles: Dictionary = {}
		for corner_data: Dictionary in [
			{"id": "top_left", "corner": Vector2(-1.0, -1.0), "cursor": Control.CURSOR_FDIAGSIZE},
			{"id": "top_right", "corner": Vector2(1.0, -1.0), "cursor": Control.CURSOR_BDIAGSIZE},
			{"id": "bottom_left", "corner": Vector2(-1.0, 1.0), "cursor": Control.CURSOR_BDIAGSIZE},
			{"id": "bottom_right", "corner": Vector2(1.0, 1.0), "cursor": Control.CURSOR_FDIAGSIZE},
		]:
			var resize_handle := Button.new()
			var handle_id: String = str(corner_data["id"])
			var corner: Vector2 = corner_data["corner"] as Vector2
			resize_handle.name = "HudResize_%s_%s" % [group_id, handle_id]
			resize_handle.text = ""
			resize_handle.flat = true
			resize_handle.self_modulate = Color(1, 1, 1, 0)
			resize_handle.focus_mode = Control.FOCUS_NONE
			resize_handle.mouse_default_cursor_shape = int(corner_data["cursor"])
			resize_handle.z_index = 101
			resize_handle.visible = false
			resize_handle.gui_input.connect(_on_hud_resize_handle_input.bind(group_id, corner))
			$UI.add_child(resize_handle)
			resize_handles[handle_id] = resize_handle
		_hud_handles[group_id] = {"move": move_handle, "resize": resize_handles}


func _set_hud_edit_mode(enabled: bool) -> void:
	_hud_edit_mode = enabled
	hud_edit_hint.visible = enabled
	target_hud.visible = _target_hud_active or enabled
	player_details_hud.visible = enabled or (_target_hud_active and _player_details_open)
	target_details_hud.visible = enabled or (_target_hud_active and _target_details_open)
	_position_player_details_hud()
	_position_target_details_hud()
	if not enabled:
		_hud_drag_group = ""
		_hud_scale_group = ""
		_save_hud_layout()
	_refresh_hud_edit_handles()


func _refresh_hud_edit_handles() -> void:
	if _hud_handles.is_empty():
		return
	for group_id_value: Variant in _hud_handles.keys():
		var group_id: String = str(group_id_value)
		var handles: Dictionary = _hud_handles[group_id]
		var move_handle := handles["move"] as Button
		var resize_handles: Dictionary = handles["resize"] as Dictionary
		var panel: Control = _get_visible_hud_panel(group_id)
		var show_handles: bool = _hud_edit_mode and panel != null
		move_handle.visible = show_handles
		for resize_handle_value: Variant in resize_handles.values():
			(resize_handle_value as Button).visible = show_handles
		if not show_handles:
			continue
		var scaled_size: Vector2 = panel.size * panel.scale
		var bounds_position: Vector2 = panel.global_position
		if group_id == "menu":
			var top_extent: float = (MENU_TAB_BAR_GAP + menu_tabs_hud.size.y) * panel.scale.y
			var bottom_extent: float = (MENU_TAB_BAR_GAP + menu_utility_tabs_hud.size.y) * panel.scale.y
			bounds_position.y -= top_extent
			scaled_size.x = maxf(scaled_size.x, menu_tabs_hud.size.x * panel.scale.x)
			scaled_size.x = maxf(scaled_size.x, menu_utility_tabs_hud.size.x * panel.scale.x)
			scaled_size.y += top_extent + bottom_extent
		move_handle.global_position = bounds_position
		move_handle.size = Vector2(scaled_size.x, HUD_HANDLE_HEIGHT)
		var half_handle := Vector2.ONE * HUD_RESIZE_HANDLE_SIZE * 0.5
		var corner_positions: Dictionary = {
			"top_left": bounds_position,
			"top_right": bounds_position + Vector2(scaled_size.x, 0.0),
			"bottom_left": bounds_position + Vector2(0.0, scaled_size.y),
			"bottom_right": bounds_position + scaled_size,
		}
		for handle_id: String in resize_handles:
			var resize_handle := resize_handles[handle_id] as Button
			resize_handle.global_position = (corner_positions[handle_id] as Vector2) - half_handle
			resize_handle.size = Vector2.ONE * HUD_RESIZE_HANDLE_SIZE


func _get_visible_hud_panel(group_id: String) -> Control:
	var group: Dictionary = _hud_groups.get(group_id, {})
	var panels: Array = group.get("panels", [])
	for panel_value: Variant in panels:
		var panel := panel_value as Control
		if panel != null and panel.visible:
			return panel
	return null


func _on_hud_move_handle_input(event: InputEvent, group_id: String) -> void:
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_button.pressed:
			_hud_drag_group = group_id
			_hud_scale_group = ""
			_hud_pointer_start = get_viewport().get_mouse_position()
			var group: Dictionary = _hud_groups[group_id]
			_hud_position_start = group["position"] as Vector2
		else:
			_hud_drag_group = ""
			_save_hud_layout()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _hud_drag_group == group_id:
		var pointer_delta: Vector2 = get_viewport().get_mouse_position() - _hud_pointer_start
		_set_hud_group_layout(group_id, _hud_position_start + pointer_delta, -1.0)
		get_viewport().set_input_as_handled()


func _on_hud_resize_handle_input(event: InputEvent, group_id: String, corner: Vector2) -> void:
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_button.pressed:
			_hud_scale_group = group_id
			_hud_drag_group = ""
			_hud_pointer_start = get_viewport().get_mouse_position()
			var group: Dictionary = _hud_groups[group_id]
			_hud_position_start = group["position"] as Vector2
			_hud_scale_start = float(group["scale"])
			_hud_resize_corner = corner
			var panel: Control = _get_visible_hud_panel(group_id)
			if panel == null:
				return
			_hud_resize_top_extent = MENU_TAB_BAR_GAP + menu_tabs_hud.size.y if group_id == "menu" else 0.0
			var bottom_extent: float = MENU_TAB_BAR_GAP + menu_utility_tabs_hud.size.y if group_id == "menu" else 0.0
			var resize_base_width: float = panel.size.x
			if group_id == "menu":
				resize_base_width = maxf(resize_base_width, menu_tabs_hud.size.x)
				resize_base_width = maxf(resize_base_width, menu_utility_tabs_hud.size.x)
			_hud_resize_base_size = Vector2(
				resize_base_width,
				panel.size.y + _hud_resize_top_extent + bottom_extent,
			)
			var start_bounds_position := _hud_position_start - Vector2(0.0, _hud_resize_top_extent * _hud_scale_start)
			_hud_resize_opposite = start_bounds_position + Vector2(
				_hud_resize_base_size.x * _hud_scale_start if corner.x < 0.0 else 0.0,
				_hud_resize_base_size.y * _hud_scale_start if corner.y < 0.0 else 0.0,
			)
		else:
			_hud_scale_group = ""
			_save_hud_layout()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _hud_scale_group == group_id:
		var pointer_delta: Vector2 = get_viewport().get_mouse_position() - _hud_pointer_start
		var horizontal_delta: float = pointer_delta.x * _hud_resize_corner.x / maxf(1.0, _hud_resize_base_size.x)
		var vertical_delta: float = pointer_delta.y * _hud_resize_corner.y / maxf(1.0, _hud_resize_base_size.y)
		var scale_delta: float = horizontal_delta if absf(horizontal_delta) >= absf(vertical_delta) else vertical_delta
		var next_scale: float = clampf(
			_hud_scale_start + scale_delta, _minimum_hud_scale(group_id), HUD_MAXIMUM_SCALE,
		)
		var next_bounds_position := _hud_resize_opposite
		if _hud_resize_corner.x < 0.0:
			next_bounds_position.x -= _hud_resize_base_size.x * next_scale
		if _hud_resize_corner.y < 0.0:
			next_bounds_position.y -= _hud_resize_base_size.y * next_scale
		var next_panel_position := next_bounds_position + Vector2(0.0, _hud_resize_top_extent * next_scale)
		_set_hud_group_layout(group_id, next_panel_position, next_scale)
		get_viewport().set_input_as_handled()


func _set_hud_group_layout(group_id: String, requested_position: Vector2, requested_scale: float) -> void:
	var group: Dictionary = _hud_groups[group_id]
	var layout_scale: float = float(group["scale"])
	if requested_scale >= 0.0:
		layout_scale = clampf(requested_scale, _minimum_hud_scale(group_id), HUD_MAXIMUM_SCALE)
	var maximum_size := Vector2.ZERO
	var menu_top_extent: float = 0.0
	var menu_bottom_extent: float = 0.0
	var panels: Array = group["panels"]
	var bounds_panels: Array = panels
	var visible_panel: Control = _get_visible_hud_panel(group_id)
	if group_id == "menu" and visible_panel != null:
		menu_tabs_hud.size.x = visible_panel.size.x
		menu_utility_tabs_hud.size.x = visible_panel.size.x
	if visible_panel != null:
		bounds_panels = [visible_panel]
	for panel_value: Variant in bounds_panels:
		var panel := panel_value as Control
		maximum_size.x = maxf(maximum_size.x, panel.size.x * layout_scale)
		maximum_size.y = maxf(maximum_size.y, panel.size.y * layout_scale)
	if group_id == "menu":
		maximum_size.x = maxf(maximum_size.x, menu_tabs_hud.size.x * layout_scale)
		maximum_size.x = maxf(maximum_size.x, menu_utility_tabs_hud.size.x * layout_scale)
		menu_top_extent = (MENU_TAB_BAR_GAP + menu_tabs_hud.size.y) * layout_scale
		menu_bottom_extent = (MENU_TAB_BAR_GAP + menu_utility_tabs_hud.size.y) * layout_scale
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var clamped_position := Vector2(
		clampf(requested_position.x, 0.0, maxf(0.0, viewport_size.x - maximum_size.x)),
		clampf(
			requested_position.y,
			menu_top_extent,
			maxf(menu_top_extent, viewport_size.y - maximum_size.y - menu_bottom_extent),
		),
	)
	group["position"] = clamped_position
	group["scale"] = layout_scale
	_hud_groups[group_id] = group
	for panel_value: Variant in panels:
		var panel := panel_value as Control
		panel.scale = Vector2.ONE * layout_scale
		panel.global_position = clamped_position
	if group_id == "menu":
		var active_menu_panel: Control = _get_visible_hud_panel(group_id)
		var panel_height: float = active_menu_panel.size.y if active_menu_panel != null else MENU_HUD_BASE_SIZE.y
		menu_tabs_hud.scale = Vector2.ONE * layout_scale
		menu_tabs_hud.global_position = clamped_position - Vector2(
			0.0,
			(menu_tabs_hud.size.y + MENU_TAB_BAR_GAP) * layout_scale,
		)
		menu_utility_tabs_hud.scale = Vector2.ONE * layout_scale
		menu_utility_tabs_hud.global_position = clamped_position + Vector2(
			0.0,
			(panel_height + MENU_TAB_BAR_GAP) * layout_scale,
		)
	if group_id == "target":
		_position_target_details_hud()
	elif group_id == "player":
		_position_player_details_hud()
	_refresh_hud_edit_handles()


func _minimum_hud_scale(group_id: String) -> float:
	return MENU_HUD_MINIMUM_SCALE if group_id == "menu" else HUD_MINIMUM_SCALE


func _load_hud_layout() -> void:
	var config := ConfigFile.new()
	if config.load(_hud_layout_path) != OK:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	for group_id_value: Variant in _hud_groups.keys():
		var group_id: String = str(group_id_value)
		var group: Dictionary = _hud_groups[group_id]
		var default_ratio: Vector2 = group["default_position_ratio"] as Vector2
		var ratio_value: Variant = config.get_value(group_id, "position_ratio", default_ratio)
		var position_ratio: Vector2 = ratio_value if ratio_value is Vector2 else default_ratio
		var layout_scale: float = float(config.get_value(group_id, "scale", group["default_scale"]))
		_set_hud_group_layout(group_id, position_ratio * viewport_size, layout_scale)


func _save_hud_layout() -> void:
	if _hud_groups.is_empty():
		return
	var config := ConfigFile.new()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	for group_id_value: Variant in _hud_groups.keys():
		var group_id: String = str(group_id_value)
		var group: Dictionary = _hud_groups[group_id]
		var position: Vector2 = group["position"] as Vector2
		var position_ratio := Vector2(
			position.x / maxf(1.0, viewport_size.x),
			position.y / maxf(1.0, viewport_size.y),
		)
		config.set_value(group_id, "position_ratio", position_ratio)
		config.set_value(group_id, "scale", float(group["scale"]))
	var save_error: Error = config.save(_hud_layout_path)
	if save_error != OK:
		push_warning("Could not save HUD layout: %s" % error_string(save_error))


func _reset_hud_layout() -> void:
	if _hud_groups.is_empty():
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	for group_id_value: Variant in _hud_groups.keys():
		var group_id: String = str(group_id_value)
		var group: Dictionary = _hud_groups[group_id]
		var default_ratio: Vector2 = group["default_position_ratio"] as Vector2
		_set_hud_group_layout(group_id, default_ratio * viewport_size, float(group["default_scale"]))
	_save_hud_layout()


func _clamp_all_hud_groups() -> void:
	for group_id_value: Variant in _hud_groups.keys():
		var group_id: String = str(group_id_value)
		var group: Dictionary = _hud_groups[group_id]
		_set_hud_group_layout(group_id, group["position"] as Vector2, float(group["scale"]))


func _on_hud_viewport_resized() -> void:
	_clamp_all_hud_groups()
	if bank_hud.visible:
		_set_bank_screen_position(bank_hud.global_position)


func _set_active_menu_tab(active_tab: String) -> void:
	var tabs: Dictionary = {
		"styles": menu_styles_tab,
		"skills": menu_skills_tab,
		"inventory": menu_inventory_tab,
		"equipment": menu_equipment_tab,
		"magic": menu_magic_tab,
		"prayer": menu_prayer_tab,
		"settings": menu_settings_tab,
	}
	for tab_id_value: Variant in tabs.keys():
		var tab_id: String = str(tab_id_value)
		(tabs[tab_id] as Button).set_pressed_no_signal(tab_id == active_tab)
	if _hud_groups.has("menu"):
		var menu_group: Dictionary = _hud_groups["menu"]
		_set_hud_group_layout("menu", menu_group["position"] as Vector2, -1.0)


func _show_combat_tab() -> void:
	_combat_debug_hud_visible = true
	combat_hud.visible = true
	inventory_hud.visible = false
	skills_hud.visible = false
	equipment_hud.visible = false
	magic_hud.visible = false
	prayer_hud.visible = false
	styles_hud.visible = false
	settings_hud.visible = false
	combat_tab_button.set_pressed_no_signal(true)
	inventory_tab_button.set_pressed_no_signal(false)
	combat_skills_tab_button.set_pressed_no_signal(false)
	combat_equipment_tab_button.set_pressed_no_signal(false)
	combat_magic_tab_button.set_pressed_no_signal(false)
	combat_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("")
	_refresh_hud_edit_handles()


func _show_inventory_tab() -> void:
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = true
	skills_hud.visible = false
	equipment_hud.visible = false
	magic_hud.visible = false
	prayer_hud.visible = false
	styles_hud.visible = false
	settings_hud.visible = false
	inventory_combat_tab_button.set_pressed_no_signal(false)
	inventory_active_tab_button.set_pressed_no_signal(true)
	inventory_skills_tab_button.set_pressed_no_signal(false)
	inventory_equipment_tab_button.set_pressed_no_signal(false)
	inventory_magic_tab_button.set_pressed_no_signal(false)
	inventory_prayer_tab_button.set_pressed_no_signal(false)
	inventory_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("inventory")
	_refresh_hud_edit_handles()


func _show_skills_tab() -> void:
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = false
	skills_hud.visible = true
	equipment_hud.visible = false
	magic_hud.visible = false
	prayer_hud.visible = false
	styles_hud.visible = false
	settings_hud.visible = false
	skills_combat_tab_button.set_pressed_no_signal(false)
	skills_inventory_tab_button.set_pressed_no_signal(false)
	skills_active_tab_button.set_pressed_no_signal(true)
	skills_equipment_tab_button.set_pressed_no_signal(false)
	skills_magic_tab_button.set_pressed_no_signal(false)
	skills_prayer_tab_button.set_pressed_no_signal(false)
	skills_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("skills")
	_refresh_hud_edit_handles()


func _show_equipment_tab() -> void:
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = false
	skills_hud.visible = false
	equipment_hud.visible = true
	magic_hud.visible = false
	prayer_hud.visible = false
	styles_hud.visible = false
	settings_hud.visible = false
	equipment_combat_tab_button.set_pressed_no_signal(false)
	equipment_inventory_tab_button.set_pressed_no_signal(false)
	equipment_skills_tab_button.set_pressed_no_signal(false)
	equipment_active_tab_button.set_pressed_no_signal(true)
	equipment_magic_tab_button.set_pressed_no_signal(false)
	equipment_prayer_tab_button.set_pressed_no_signal(false)
	equipment_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("equipment")
	_refresh_hud_edit_handles()


func _show_magic_tab() -> void:
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = false
	skills_hud.visible = false
	equipment_hud.visible = false
	magic_hud.visible = true
	prayer_hud.visible = false
	styles_hud.visible = false
	settings_hud.visible = false
	magic_combat_tab_button.set_pressed_no_signal(false)
	magic_inventory_tab_button.set_pressed_no_signal(false)
	magic_skills_tab_button.set_pressed_no_signal(false)
	magic_equipment_tab_button.set_pressed_no_signal(false)
	magic_active_tab_button.set_pressed_no_signal(true)
	magic_prayer_tab_button.set_pressed_no_signal(false)
	magic_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("magic")
	_refresh_hud_edit_handles()


func _show_prayer_tab() -> void:
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = false
	skills_hud.visible = false
	equipment_hud.visible = false
	magic_hud.visible = false
	prayer_hud.visible = true
	styles_hud.visible = false
	settings_hud.visible = false
	prayer_inventory_tab_button.set_pressed_no_signal(false)
	prayer_skills_tab_button.set_pressed_no_signal(false)
	prayer_equipment_tab_button.set_pressed_no_signal(false)
	prayer_magic_tab_button.set_pressed_no_signal(false)
	prayer_active_tab_button.set_pressed_no_signal(true)
	prayer_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("prayer")
	_refresh_hud_edit_handles()


func _show_styles_tab() -> void:
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = false
	skills_hud.visible = false
	equipment_hud.visible = false
	magic_hud.visible = false
	prayer_hud.visible = false
	styles_hud.visible = true
	settings_hud.visible = false
	styles_combat_tab_button.set_pressed_no_signal(false)
	styles_inventory_tab_button.set_pressed_no_signal(false)
	styles_skills_tab_button.set_pressed_no_signal(false)
	styles_equipment_tab_button.set_pressed_no_signal(false)
	styles_magic_tab_button.set_pressed_no_signal(false)
	styles_prayer_tab_button.set_pressed_no_signal(false)
	styles_active_tab_button.set_pressed_no_signal(true)
	_set_active_menu_tab("styles")
	_refresh_hud_edit_handles()


func _show_settings_tab() -> void:
	if bank_hud.visible:
		_close_bank()
	_combat_debug_hud_visible = false
	combat_hud.visible = false
	inventory_hud.visible = false
	skills_hud.visible = false
	equipment_hud.visible = false
	magic_hud.visible = false
	prayer_hud.visible = false
	styles_hud.visible = false
	settings_hud.visible = true
	settings_inventory_tab_button.set_pressed_no_signal(false)
	settings_skills_tab_button.set_pressed_no_signal(false)
	settings_equipment_tab_button.set_pressed_no_signal(false)
	settings_magic_tab_button.set_pressed_no_signal(false)
	settings_prayer_tab_button.set_pressed_no_signal(false)
	settings_styles_tab_button.set_pressed_no_signal(false)
	_set_active_menu_tab("settings")
	_refresh_hud_edit_handles()


func _populate_placeholder_skills() -> void:
	for skill_data: Variant in PLACEHOLDER_SKILLS:
		var skill: Dictionary = skill_data
		var skill_name: String = str(skill.get("name", "Skill"))
		var skill_tile := Button.new()
		skill_tile.custom_minimum_size = Vector2(116, 108)
		skill_tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		skill_tile.focus_mode = Control.FOCUS_NONE
		skill_tile.icon = SKILL_ICONS.get(skill_name, TAB_SKILLS_ICON) as Texture2D
		skill_tile.expand_icon = true
		skill_tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		skill_tile.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		skill_tile.add_theme_constant_override("icon_max_width", 58)
		var level_label := Label.new()
		var starting_level: int = int(skill.get("level", 1))
		level_label.text = "%d/%d" % [starting_level, starting_level]
		level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		level_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		level_label.offset_top = -26.0
		level_label.offset_bottom = -5.0
		level_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		skill_tile.add_child(level_label)
		var skill_id: String = str(ACTIVE_SKILL_IDS.get(skill_name, ""))
		skill_tile.pressed.connect(_open_skill_details.bind(skill_name, skill_id))
		skill_tile.gui_input.connect(_on_skill_tile_input.bind(skill_name, skill_id))
		if not skill_id.is_empty():
			_skill_tiles[skill_id] = {
				"tile": skill_tile,
				"level_label": level_label,
			}
		else:
			skill_tile.tooltip_text = "Current XP: 0\nNext level XP: unavailable\nXP to next level: unavailable"
		skills_grid.add_child(skill_tile)
		_remove_skill_tile_hover_effect(skill_tile)
	_update_active_skills_hud()


func _remove_skill_tile_hover_effect(skill_tile: Button) -> void:
	_remove_button_background(skill_tile)


func _remove_button_background(button: Button) -> void:
	var empty_style := StyleBoxEmpty.new()
	for state: String in [
		"normal", "hover", "pressed", "hover_pressed", "focus", "disabled",
	]:
		button.add_theme_stylebox_override(state, empty_style)


func _setup_skill_details_interface() -> void:
	_skill_details_window = Window.new()
	_style_interface_window(_skill_details_window)
	_skill_details_window.title = "Skill Details"
	_skill_details_window.borderless = true
	_skill_details_window.min_size = Vector2i(680, 520)
	_skill_details_window.size = Vector2i(680, 520)
	_skill_details_window.visible = false
	_skill_details_window.close_requested.connect(_skill_details_window.hide)
	_skill_details_window.window_input.connect(_on_skill_details_window_input)
	add_child(_skill_details_window)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = InterfaceStyle.PANEL_COLOR
	panel_style.border_color = InterfaceStyle.BORDER_COLOR
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	_skill_details_window.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	content.add_child(header)
	_skill_details_icon = TextureRect.new()
	_skill_details_icon.custom_minimum_size = Vector2(64, 64)
	_skill_details_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_skill_details_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(_skill_details_icon)
	_skill_details_title = Label.new()
	_skill_details_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skill_details_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_skill_details_title.add_theme_font_size_override("font_size", 25)
	header.add_child(_skill_details_title)
	var close_button := Button.new()
	_style_interface_close_button(close_button)
	close_button.tooltip_text = "Close"
	close_button.pressed.connect(_skill_details_window.hide)
	header.add_child(close_button)

	_skill_details_level = Label.new()
	_skill_details_level.add_theme_font_size_override("font_size", 18)
	content.add_child(_skill_details_level)
	_skill_details_progress = ProgressBar.new()
	_skill_details_progress.custom_minimum_size = Vector2(0, 24)
	_skill_details_progress.show_percentage = false
	_style_skill_progress_bar(_skill_details_progress)
	content.add_child(_skill_details_progress)
	_skill_details_xp = Label.new()
	_skill_details_xp.add_theme_color_override("font_color", InterfaceStyle.MUTED_TEXT_COLOR)
	content.add_child(_skill_details_xp)
	content.add_child(HSeparator.new())
	var guide_body := HBoxContainer.new()
	guide_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	guide_body.add_theme_constant_override("separation", 14)
	content.add_child(guide_body)
	_skill_details_description = RichTextLabel.new()
	_skill_details_description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skill_details_description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_skill_details_description.bbcode_enabled = true
	_skill_details_description.fit_content = false
	_skill_details_description.scroll_active = true
	guide_body.add_child(_skill_details_description)
	guide_body.add_child(VSeparator.new())
	_skill_details_tabs = VBoxContainer.new()
	_skill_details_tabs.custom_minimum_size.x = 148
	_skill_details_tabs.add_theme_constant_override("separation", 8)
	guide_body.add_child(_skill_details_tabs)
	_skill_details_action = Button.new()
	_skill_details_action.custom_minimum_size = Vector2(0, 46)
	_skill_details_action.pressed.connect(_on_skill_details_action)
	content.add_child(_skill_details_action)

	_skill_context_menu = PopupMenu.new()
	InterfaceStyle.configure_popup_menu(_skill_context_menu)
	_skill_context_menu.add_item("Open", 0)
	_skill_context_menu.id_pressed.connect(_on_skill_context_action)
	add_child(_skill_context_menu)


func _style_skill_progress_bar(progress_bar: ProgressBar) -> void:
	var background_style := StyleBoxFlat.new()
	background_style.bg_color = Color(0.08, 0.1, 0.12, 0.95)
	background_style.set_corner_radius_all(5)
	progress_bar.add_theme_stylebox_override("background", background_style)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color(0.2, 0.72, 0.34, 1.0)
	fill_style.set_corner_radius_all(5)
	progress_bar.add_theme_stylebox_override("fill", fill_style)


func _open_skill_details(skill_name: String, skill_id: String) -> void:
	if skill_id != _open_skill_id:
		_selected_skill_guide_category = ""
	_open_skill_name = skill_name
	_open_skill_id = skill_id
	_refresh_skill_details_interface()
	_skill_details_window.popup_centered()


func _refresh_skill_details_interface() -> void:
	if _skill_details_window == null or _open_skill_name.is_empty():
		return
	_skill_details_title.text = _open_skill_name
	_skill_details_icon.texture = SKILL_ICONS.get(_open_skill_name, TAB_SKILLS_ICON) as Texture2D
	var progress: Dictionary = _skill_progress.get(_open_skill_id, {}) as Dictionary
	var level: int = int(progress.get("level", 1))
	var experience: int = int(progress.get("experience", 0))
	var current_level_xp: int = int(progress.get("current", 0))
	var next_level_xp: int = int(progress.get("next", 0))
	_skill_details_level.text = "Level %d" % level
	if _open_skill_id.is_empty():
		_skill_details_progress.max_value = 1
		_skill_details_progress.value = 0
		_skill_details_xp.text = "XP progression unavailable"
		_skill_details_description.text = "This skill is planned but is not trainable yet."
		_refresh_skill_guide_tabs({})
	else:
		var level_xp_span: int = maxi(1, next_level_xp - current_level_xp)
		_skill_details_progress.max_value = level_xp_span
		_skill_details_progress.value = clampi(experience - current_level_xp, 0, level_xp_span)
		_skill_details_xp.text = "XP %d / %s" % [experience, str(next_level_xp) if next_level_xp > 0 else "maximum"]
		var categories := _skill_guide_categories(_open_skill_id)
		_refresh_skill_guide_tabs(categories)
		_skill_details_description.text = _skill_guide_text(
			_open_skill_id, level, _selected_skill_guide_category,
		)
	_skill_details_action.visible = _open_skill_id in ["herblore", "fletching"]
	_skill_details_action.text = "Open Brewing" if _open_skill_id == "herblore" else "Open Fletching"


func _skill_guide_categories(skill_id: String) -> Dictionary:
	var categories: Dictionary = {}
	for entry: Dictionary in _skill_guide_entries:
		if str(entry.get("skill", "")) == skill_id:
			_add_skill_guide_entry(categories, entry)

	var production_skills: Dictionary = {
		"cooking": "cooking", "smelting": "smithing", "forging": "smithing", "fletching": "fletching",
	}
	for station_value: Variant in _production_recipes.keys():
		var station: String = str(station_value)
		if str(production_skills.get(station, "")) != skill_id:
			continue
		for recipe_value: Variant in _production_recipes.get(station, []):
			var recipe := recipe_value as Dictionary
			var category: String = _production_skill_guide_category(station, recipe)
			var recipe_name: String = str(recipe.get("name", "Recipe"))
			if station == "fletching" and category == "bows":
				recipe_name = _fletching_bow_guide_name(recipe)
			_add_skill_guide_entry(categories, {
				"category": category, "action": "Create", "name": recipe_name,
				"required_level": int(recipe.get("required_level", 1)),
			})

	if skill_id == "magic":
		for spell: Dictionary in _spells:
			_add_skill_guide_entry(categories, {
				"category": "spells", "action": "Cast", "name": str(spell.get("name", "Spell")),
				"required_level": int(spell.get("required_magic_level", 1)),
			})
	elif skill_id == "prayer":
		for prayer: Dictionary in _prayers:
			_add_skill_guide_entry(categories, {
				"category": "prayers", "action": "Use", "name": str(prayer.get("name", "Prayer")),
				"required_level": int(prayer.get("required_level", 1)),
			})
	elif skill_id == "herblore":
		for brew_name_value: Variant in KNOWN_BREWS.values():
			_add_skill_guide_entry(categories, {
				"category": "production", "action": "Brew", "name": str(brew_name_value), "required_level": 1,
			})
	return categories


func _production_skill_guide_category(station: String, recipe: Dictionary) -> String:
	if station != "fletching":
		return "production"
	var reward_item: String = str(recipe.get("reward_item", ""))
	if reward_item.contains("bolt"):
		return "bolts"
	if reward_item == "arrow_shafts":
		return "components"
	if reward_item.contains("arrow"):
		return "arrows"
	if reward_item.contains("bow"):
		return "bows"
	return "other"


func _fletching_bow_guide_name(recipe: Dictionary) -> String:
	var reward_item: String = str(recipe.get("reward_item", ""))
	for timber: String in ["oak", "willow", "maple", "yew"]:
		if reward_item.contains(timber + "_shortbow"):
			return "%s Shortbow" % timber.capitalize()
	return "Shortbow"


func _skill_guide_text(skill_id: String, current_level: int, category_filter: String = "") -> String:
	var categories := _skill_guide_categories(skill_id)

	if categories.is_empty():
		return "No level unlocks are defined for this skill yet."
	var output := PackedStringArray()
	for category: String in _ordered_skill_guide_categories(categories):
		if not category_filter.is_empty() and category != category_filter:
			continue
		var entries: Array = categories.get(category, []) as Array
		if entries.is_empty():
			continue
		entries.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
			var left_level: int = int(left.get("required_level", 1))
			var right_level: int = int(right.get("required_level", 1))
			return left_level < right_level or (
				left_level == right_level and str(left.get("name", "")) < str(right.get("name", ""))
			)
		)
		output.append("[font_size=18][b]%s[/b][/font_size]" % _skill_guide_category_name(category))
		output.append("[table=2]")
		for entry_value: Variant in entries:
			var entry := entry_value as Dictionary
			var required_level: int = int(entry.get("required_level", 1))
			var colour: String = "#47347f" if required_level <= current_level else "#5c607a"
			output.append("[cell][right][color=%s][b]Lv %d[/b][/color][/right][/cell][cell]  %s[/cell]" % [
				colour, required_level, str(entry.get("name", "Unlock")),
			])
		output.append("[/table]")
		output.append("")
	return "\n".join(output)


func _ordered_skill_guide_categories(categories: Dictionary) -> Array[String]:
	var ordered: Array[String] = []
	for category: String in [
		"gathering", "weapons", "armour", "ammunition", "spellbooks", "tools", "equipment",
		"bows", "arrows", "bolts", "components", "production", "spells", "prayers", "other",
	]:
		if categories.has(category) and not (categories[category] as Array).is_empty():
			ordered.append(category)
	var remaining: Array[String] = []
	for category_value: Variant in categories.keys():
		var category := str(category_value)
		if category not in ordered and not (categories[category] as Array).is_empty():
			remaining.append(category)
	remaining.sort()
	ordered.append_array(remaining)
	return ordered


func _refresh_skill_guide_tabs(categories: Dictionary) -> void:
	if _skill_details_tabs == null:
		return
	for child: Node in _skill_details_tabs.get_children():
		_skill_details_tabs.remove_child(child)
		child.queue_free()
	var category_order := _ordered_skill_guide_categories(categories)
	_skill_details_tabs.visible = not category_order.is_empty()
	if category_order.is_empty():
		_selected_skill_guide_category = ""
		return
	if _selected_skill_guide_category not in category_order:
		_selected_skill_guide_category = category_order[0]
	var group := ButtonGroup.new()
	for category: String in category_order:
		var tab := Button.new()
		tab.custom_minimum_size = Vector2(148, 44)
		tab.toggle_mode = true
		tab.button_group = group
		tab.text = _skill_guide_category_name(category)
		tab.tooltip_text = "Show %s unlocks" % tab.text.to_lower()
		tab.set_pressed_no_signal(category == _selected_skill_guide_category)
		tab.pressed.connect(_on_skill_guide_category_selected.bind(category))
		_skill_details_tabs.add_child(tab)


func _skill_guide_category_name(category: String) -> String:
	match category:
		"gathering": return "Gathering"
		"weapons": return "Weapons"
		"armour": return "Armour"
		"ammunition": return "Ammunition"
		"spellbooks": return "Spellbooks"
		"tools": return "Tools"
		"equipment": return "Equipment"
		"bows": return "Bows"
		"arrows": return "Arrows"
		"bolts": return "Bolts"
		"components": return "Components"
		"production": return "Recipes"
		"spells": return "Spells"
		"prayers": return "Prayers"
		_: return category.replace("_", " ").capitalize()


func _on_skill_guide_category_selected(category: String) -> void:
	if category == _selected_skill_guide_category:
		return
	_selected_skill_guide_category = category
	_refresh_skill_details_interface()


func _add_skill_guide_entry(categories: Dictionary, entry: Dictionary) -> void:
	var category: String = str(entry.get("category", "other"))
	var entries: Array = categories.get(category, []) as Array
	for existing_value: Variant in entries:
		var existing := existing_value as Dictionary
		if (
			str(existing.get("action", "")) == str(entry.get("action", ""))
			and str(existing.get("name", "")) == str(entry.get("name", ""))
			and int(existing.get("required_level", 1)) == int(entry.get("required_level", 1))
		):
			return
	entries.append(entry)
	categories[category] = entries


func _on_skill_tile_input(event: InputEvent, skill_name: String, skill_id: String) -> void:
	if not event is InputEventMouseButton:
		return
	var mouse_button := event as InputEventMouseButton
	if not mouse_button.pressed or mouse_button.button_index != MOUSE_BUTTON_RIGHT:
		return
	_skill_context_name = skill_name
	_skill_context_id = skill_id
	_skill_context_menu.position = Vector2i(mouse_button.global_position)
	_skill_context_menu.popup()
	get_viewport().set_input_as_handled()


func _on_skill_context_action(_menu_id: int) -> void:
	_open_skill_details(_skill_context_name, _skill_context_id)


func _on_skill_details_action() -> void:
	_skill_details_window.hide()
	if _open_skill_id == "herblore":
		_open_brewing_window()
	elif _open_skill_id == "fletching":
		_open_fletching_window()


func _on_skill_details_window_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			_skill_details_window.hide()
			_skill_details_window.set_input_as_handled()


func _apply_skills_snapshot(skills: Array) -> void:
	var changed: bool = false
	var gained_level := false
	var latest_gain: int = 0
	var latest_gain_skill: String = ""
	var latest_skill_total: int = 0
	for payload: Variant in skills:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var skill: Dictionary = payload
		var skill_id: String = str(skill.get("id", ""))
		if not _skill_progress.has(skill_id):
			continue
		var current_progress: Dictionary = _skill_progress[skill_id] as Dictionary
		var previous_experience: int = int(current_progress.get("experience", 0))
		var experience: int = int(skill.get("experience", current_progress.get("experience", 0)))
		var level: int = int(skill.get("level", current_progress.get("level", 1)))
		var current_level_experience: int = int(skill.get(
			"current_level_experience",
			current_progress.get("current", 0),
		))
		var next_level_experience: int = int(skill.get(
			"next_level_experience",
			current_progress.get("next", 100),
		))
		if experience == int(current_progress.get("experience", 0)) and \
			level == int(current_progress.get("level", 1)) and \
			current_level_experience == int(current_progress.get("current", 0)) and \
			next_level_experience == int(current_progress.get("next", 100)):
			continue
		if _xp_tracker_initialized and experience > previous_experience:
			gained_level = gained_level or level > int(current_progress.get("level", 1))
			var gain: int = experience - previous_experience
			if gain > latest_gain:
				latest_gain = gain
				latest_gain_skill = skill_id
				latest_skill_total = experience
		_skill_progress[skill_id] = {
			"experience": experience,
			"level": level,
			"current": current_level_experience,
			"next": next_level_experience,
		}
		changed = true
	_xp_tracker_initialized = true
	if _audio_initialized and gained_level:
		sound_effects.play_cue(&"level_up", -3.0)
	if latest_gain > 0:
		_show_xp_gain(latest_gain_skill, latest_gain, latest_skill_total)
	if changed:
		_sync_production_windows()
		_sync_fletching_ui()
		_update_active_skills_hud()
		_update_magic_hud()
		_update_prayer_hud()


func _show_xp_gain(skill_id: String, gained_xp: int, total_xp: int) -> void:
	var skill_name: String = str(ACTIVE_SKILL_NAMES.get(skill_id, skill_id.capitalize()))
	xp_tracker_hud.show_gain(
		skill_name,
		SKILL_ICONS.get(skill_name) as Texture2D,
		gained_xp,
		total_xp,
	)


func _update_active_skills_hud() -> void:
	for skill_id: String in ACTIVE_SKILL_NAMES:
		_update_progression_skill_tile(skill_id)


func _update_progression_skill_tile(skill_id: String) -> void:
	var skill_tile: Dictionary = _skill_tiles.get(skill_id, {}) as Dictionary
	if skill_tile.is_empty():
		return
	var tile := skill_tile["tile"] as Button
	var level_label := skill_tile["level_label"] as Label
	var progress: Dictionary = _skill_progress[skill_id] as Dictionary
	var experience: int = int(progress.get("experience", 0))
	var level: int = int(progress.get("level", 1))
	var next_level_experience: int = int(progress.get("next", 100))
	level_label.text = "%d/%d" % [level, level]
	tile.tooltip_text = _skill_tooltip_text(experience, next_level_experience)
	if next_level_experience <= 0:
		if _skill_details_window != null and _skill_details_window.visible and _open_skill_id == skill_id:
			_refresh_skill_details_interface()
		return
	if _skill_details_window != null and _skill_details_window.visible and _open_skill_id == skill_id:
		_refresh_skill_details_interface()


func _skill_tooltip_text(experience: int, next_level_experience: int) -> String:
	if next_level_experience <= 0:
		return "Current XP: %d\nNext level XP: maximum\nXP to next level: 0" % experience
	return "Current XP: %d\nNext level XP: %d\nXP to next level: %d" % [
		experience,
		next_level_experience,
		maxi(0, next_level_experience - experience),
	]


func _populate_placeholder_spells() -> void:
	_update_magic_hud()


func _update_magic_hud() -> void:
	for child: Node in magic_grid.get_children():
		magic_grid.remove_child(child)
		child.queue_free()
	var magic_progress: Dictionary = _skill_progress.get("magic", {}) as Dictionary
	var magic_level: int = int(magic_progress.get("level", 1))
	var displayed_spells: Array[Dictionary] = []
	for spell: Dictionary in _spells:
		if str(spell.get("book_id", "")) == _active_spellbook:
			displayed_spells.append(spell)
	for placeholder_data: Variant in IconCatalog.SPELL_PLACEHOLDERS:
		if typeof(placeholder_data) != TYPE_DICTIONARY:
			continue
		var placeholder := placeholder_data as Dictionary
		if str(placeholder.get("book_id", "")) == _active_spellbook:
			displayed_spells.append(placeholder)
	for spell_data: Variant in displayed_spells:
		var spell: Dictionary = spell_data
		var spell_id: String = str(spell.get("id", ""))
		var required_level: int = int(spell.get("required_magic_level", 1))
		var required_book: String = str(spell.get("book_id", ""))
		if required_book != _active_spellbook:
			continue
		var spell_button: Variant = SPELL_SLOT_SCRIPT.new()
		spell_button.custom_minimum_size = Vector2(112, 112)
		spell_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spell_button.focus_mode = Control.FOCUS_NONE
		spell_button.toggle_mode = not spell_id.is_empty()
		spell_button.disabled = spell_id.is_empty() or _player_defeated or magic_level < required_level or (
			not required_book.is_empty() and required_book != _active_spellbook
		)
		spell_button.icon = IconCatalog.centered_icon(spell.get("icon") as Texture2D)
		spell_button.expand_icon = true
		spell_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		spell_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		if spell_id.is_empty():
			var no_costs: Array[Dictionary] = []
			spell_button.configure_spell_tooltip(str(spell.get("name", "Spell")), required_level, no_costs, true)
		else:
			var displayed_spell: String = _queued_spell if _spell_selection_pending else _selected_spell
			var displayed_selected: bool = spell_id == displayed_spell
			var tooltip_costs := _spell_rune_costs(spell)
			var missing_runes: bool = tooltip_costs.any(func(cost: Dictionary) -> bool: return bool(cost.get("missing", false)))
			spell_button.set_pressed_no_signal(displayed_selected)
			if displayed_selected:
				_style_selected_spell_button(spell_button, _spell_selection_pending)
			if missing_runes:
				spell_button.modulate = Color(0.64, 0.64, 0.7, 0.78)
			spell_button.configure_spell_tooltip(
				str(spell.get("name", "Spell")), required_level, tooltip_costs, false,
			)
			if spell_id == "alchemy":
				spell_button.pressed.connect(_open_alchemy)
			else:
				spell_button.pressed.connect(_request_spell.bind(spell_id))
		magic_grid.add_child(spell_button)


func _style_selected_spell_button(spell_button: Button, pending: bool) -> void:
	var border_color := Color(0.35, 0.78, 1.0) if pending else Color(0.95, 0.72, 0.2)
	var selected_style := StyleBoxFlat.new()
	selected_style.bg_color = Color.TRANSPARENT
	selected_style.border_width_left = 4
	selected_style.border_width_top = 4
	selected_style.border_width_right = 4
	selected_style.border_width_bottom = 4
	selected_style.border_color = border_color
	selected_style.corner_radius_top_left = 7
	selected_style.corner_radius_top_right = 7
	selected_style.corner_radius_bottom_left = 7
	selected_style.corner_radius_bottom_right = 7
	spell_button.add_theme_stylebox_override("normal", selected_style)
	spell_button.add_theme_stylebox_override("pressed", selected_style)
	spell_button.add_theme_stylebox_override("hover_pressed", selected_style)
	spell_button.add_theme_stylebox_override("disabled", selected_style)


func _populate_placeholder_prayers() -> void:
	_update_prayer_hud()


func _update_prayer_hud() -> void:
	var active_set: Dictionary = _prayer_sets.get(_active_prayer_set, {}) as Dictionary
	prayer_set_label.text = str(active_set.get(
		"name",
		_active_prayer_set.replace("_", " ").capitalize(),
	))
	for child: Node in prayer_grid.get_children():
		prayer_grid.remove_child(child)
		child.queue_free()
	var displayed_prayers: Array[Dictionary] = []
	var active_set_prayers: Array = active_set.get("prayer_ids", []) as Array
	for prayer: Dictionary in _prayers:
		if active_set.is_empty() or active_set_prayers.has(str(prayer.get("id", ""))):
			displayed_prayers.append(prayer)
	for placeholder: Variant in IconCatalog.PRAYER_PLACEHOLDERS:
		displayed_prayers.append((placeholder as Dictionary).duplicate())
	var prayer_level: int = int((_skill_progress.get("prayer", {}) as Dictionary).get("level", 1))
	for prayer_data: Dictionary in displayed_prayers:
		var prayer: Dictionary = prayer_data
		var prayer_id: String = str(prayer.get("id", ""))
		var required_level: int = int(prayer.get("required_level", 1))
		var required_prayer_points: int = maxi(1, int(prayer.get("emergency_prayer_cost", 0)))
		var prayer_button := Button.new()
		prayer_button.custom_minimum_size = Vector2(104, 88)
		prayer_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prayer_button.focus_mode = Control.FOCUS_NONE
		_remove_button_background(prayer_button)
		prayer_button.toggle_mode = not prayer_id.is_empty()
		prayer_button.disabled = prayer_id.is_empty() or prayer_level < required_level or _player_defeated or (
			_player_prayer < required_prayer_points and not _active_prayers.has(prayer_id)
		)
		prayer_button.icon = IconCatalog.centered_icon(prayer.get("icon") as Texture2D)
		prayer_button.expand_icon = true
		prayer_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		prayer_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		if not prayer_id.is_empty():
			var displayed_active: bool = _active_prayers.has(prayer_id)
			if _queued_prayer_id == prayer_id:
				displayed_active = _queued_prayer_active
			prayer_button.set_pressed_no_signal(displayed_active)
			prayer_button.tooltip_text = "%s • %s\n%s" % [
				prayer.get("name", "Prayer"),
				"Click to turn off" if displayed_active else "Click to turn on",
				_prayer_description(prayer),
			]
			if displayed_active:
				_style_active_prayer_button(prayer_button, _queued_prayer_id == prayer_id)
			prayer_button.pressed.connect(_request_prayer.bind(prayer_id))
		else:
			prayer_button.tooltip_text = "%s (coming later)" % prayer.get("name", "Prayer")
		prayer_grid.add_child(prayer_button)


func _prayer_description(prayer: Dictionary) -> String:
	var lines: PackedStringArray = []
	var effects: Array[Dictionary] = [
		{"key": "melee_hit_chance_bonus", "label": "+%d%% melee hit chance", "percentage": true},
		{"key": "ranged_hit_chance_bonus", "label": "+%d%% ranged hit chance", "percentage": true},
		{"key": "magic_hit_chance_bonus", "label": "+%d%% magic hit chance", "percentage": true},
		{"key": "melee_damage_bonus", "label": "+%d%% melee damage", "percentage": true},
		{"key": "ranged_damage_bonus", "label": "+%d%% ranged damage", "percentage": true},
		{"key": "magic_damage_bonus", "label": "+%d%% magic damage", "percentage": true},
		{"key": "damage_reduction", "label": "%d%% incoming damage reduction", "percentage": true},
		{"key": "melee_protection", "label": "%d%% melee damage reduction", "percentage": true},
		{"key": "ranged_protection", "label": "%d%% ranged damage reduction", "percentage": true},
		{"key": "magic_protection", "label": "%d%% magic damage reduction", "percentage": true},
		{"key": "dodge_bonus", "label": "+%d%% dodge chance", "percentage": true},
		{"key": "health_regeneration", "label": "Restores %d%% maximum health", "percentage": true},
	]
	for effect: Dictionary in effects:
		var value: float = float(prayer.get(str(effect.get("key", "")), 0.0))
		if is_zero_approx(value):
			continue
		var displayed_value: int = roundi(value * 100.0) if bool(effect.get("percentage", false)) else roundi(value)
		lines.append(str(effect.get("label", "%d")) % displayed_value)
	var exclusive_group: String = str(prayer.get("exclusive_group", ""))
	if exclusive_group == "offensive_boost":
		lines.append("Only one combat boost can be active")
	elif exclusive_group == "protection":
		lines.append("Only one protection prayer can be active")
	var emergency_cost: int = int(prayer.get("emergency_prayer_cost", 0))
	if emergency_cost > 0:
		var threshold: int = roundi(float(prayer.get("emergency_health_threshold", 0.0)) * 100.0)
		var healing: int = roundi(float(prayer.get("emergency_heal_fraction", 0.0)) * 100.0)
		lines.append("Below %d%% health: restores %d%% maximum health" % [threshold, healing])
		lines.append("Consumes %d prayer points and deactivates" % emergency_cost)
	var death_burst_damage: int = roundi(float(prayer.get("death_burst_damage_fraction", 0.0)) * 100.0)
	var death_burst_radius: float = float(prayer.get("death_burst_radius", 0.0))
	if death_burst_damage > 0 and death_burst_radius > 0.0:
		lines.append("On defeat: deals %d%% maximum health in a %.1f-unit area" % [
			death_burst_damage,
			death_burst_radius,
		])
	var drain_amount: int = int(prayer.get("drain_amount", 0))
	var drain_seconds: float = float(prayer.get("drain_interval_seconds", 0.0))
	if drain_amount > 0 and drain_seconds > 0.0:
		var seconds_text: String = str(roundi(drain_seconds)) if is_equal_approx(drain_seconds, round(drain_seconds)) else "%.1f" % drain_seconds
		lines.append("Drains %d prayer point%s every %s seconds" % [
			drain_amount,
			"" if drain_amount == 1 else "s",
			seconds_text,
		])
	var required_level: int = int(prayer.get("required_level", 1))
	if required_level > 1:
		lines.append("Requires Prayer level %d" % required_level)
	return "\n".join(lines)


func _style_active_prayer_button(prayer_button: Button, pending: bool) -> void:
	var active_color := Color(0.98, 0.78, 0.2) if not pending else Color(0.35, 0.78, 1.0)
	var active_style := StyleBoxFlat.new()
	active_style.bg_color = Color.TRANSPARENT
	active_style.border_width_left = 4
	active_style.border_width_top = 4
	active_style.border_width_right = 4
	active_style.border_width_bottom = 4
	active_style.border_color = active_color
	active_style.corner_radius_top_left = 7
	active_style.corner_radius_top_right = 7
	active_style.corner_radius_bottom_left = 7
	active_style.corner_radius_bottom_right = 7
	prayer_button.add_theme_stylebox_override("normal", active_style)
	prayer_button.add_theme_stylebox_override("pressed", active_style)
	prayer_button.add_theme_stylebox_override("hover_pressed", active_style)
	prayer_button.add_theme_stylebox_override("disabled", active_style)


func _update_combat_styles_hud() -> void:
	for child: Node in styles_grid.get_children():
		styles_grid.remove_child(child)
		child.queue_free()

	var style_weapon: String = "shortbow" if _is_shortbow_weapon(_equipped_weapon) else _equipped_weapon
	if _equipped_weapon.ends_with("_dagger"):
		style_weapon = "bronze_dagger"
	var style_options: Array = COMBAT_STYLES.get(style_weapon, []) as Array
	var selected_style: String = _queued_combat_style if not _queued_combat_style.is_empty() else _combat_style
	for style_data: Variant in style_options:
		var style: Dictionary = style_data
		var style_id: String = str(style.get("id", ""))
		var training: String = str(style.get("training", ""))
		var style_button := Button.new()
		style_button.custom_minimum_size = Vector2(152, 104)
		style_button.focus_mode = Control.FOCUS_NONE
		style_button.toggle_mode = true
		style_button.disabled = _player_defeated
		style_button.add_theme_font_size_override("font_size", 19)
		style_button.add_theme_color_override("font_color", Color(0.82, 0.86, 0.9))
		style_button.add_theme_color_override("font_hover_color", Color(0.96, 0.98, 1.0))
		style_button.add_theme_color_override("font_pressed_color", Color(1.0, 0.94, 0.94))
		var normal_style := StyleBoxFlat.new()
		normal_style.bg_color = Color(0.055, 0.07, 0.085, 0.96)
		normal_style.border_width_left = 2
		normal_style.border_width_top = 2
		normal_style.border_width_right = 2
		normal_style.border_width_bottom = 2
		normal_style.border_color = Color(0.25, 0.31, 0.37, 0.95)
		normal_style.corner_radius_top_left = 8
		normal_style.corner_radius_top_right = 8
		normal_style.corner_radius_bottom_left = 8
		normal_style.corner_radius_bottom_right = 8
		var hover_style := normal_style.duplicate() as StyleBoxFlat
		hover_style.bg_color = Color(0.16, 0.08, 0.09, 0.98)
		hover_style.border_color = Color(0.68, 0.3, 0.32, 1.0)
		var selected_style_box := normal_style.duplicate() as StyleBoxFlat
		selected_style_box.bg_color = Color(0.42, 0.075, 0.09, 0.98)
		selected_style_box.border_width_left = 3
		selected_style_box.border_width_top = 3
		selected_style_box.border_width_right = 3
		selected_style_box.border_width_bottom = 3
		selected_style_box.border_color = Color(0.95, 0.24, 0.28, 1.0)
		style_button.add_theme_stylebox_override("normal", normal_style)
		style_button.add_theme_stylebox_override("hover", hover_style)
		style_button.add_theme_stylebox_override("pressed", selected_style_box)
		style_button.add_theme_stylebox_override("hover_pressed", selected_style_box)
		style_button.text = str(style.get("name", style_id.capitalize()))
		style_button.tooltip_text = "Trains %s XP" % training
		style_button.set_pressed_no_signal(style_id == selected_style)
		style_button.pressed.connect(_request_combat_style.bind(style_id))
		styles_grid.add_child(style_button)


func _equipment_slots() -> Array:
	# Three columns form a simple paper-doll silhouette. Spacer cells keep the
	# head, legs, and feet aligned down the centre of the body.
	return [
		{"slot": "ammunition", "name": "Ammunition Pouch", "item": ""},
		{"slot": "head", "name": "Head", "item": str(_equipped_armour.get("head", "")), "instance": str(_equipped_armour_instances.get("head", "")), "reinforcement": int(_equipped_armour_reinforcements.get("head", 0))},
		{"slot": "rune_pouch", "name": "Rune Pouch", "item": ""},
		{"slot": "cape", "name": "Cape", "item": str(_equipped_armour.get("cape", "")), "instance": str(_equipped_armour_instances.get("cape", "")), "reinforcement": int(_equipped_armour_reinforcements.get("cape", 0))},
		{"slot": "neck", "name": "Neck", "item": str(_equipped_armour.get("neck", "")), "instance": str(_equipped_armour_instances.get("neck", "")), "reinforcement": int(_equipped_armour_reinforcements.get("neck", 0))},
		{"slot": "spellbook", "name": "Spellbook", "item": _equipped_spellbook},
		{"slot": "main_hand", "name": "Main Hand", "item": "" if _equipped_weapon == "unarmed" else _equipped_weapon, "instance": _equipped_weapon_instance_id, "reinforcement": _equipped_weapon_reinforcement},
		{"slot": "body", "name": "Body", "item": str(_equipped_armour.get("body", "")), "instance": str(_equipped_armour_instances.get("body", "")), "reinforcement": int(_equipped_armour_reinforcements.get("body", 0))},
		{"slot": "left_hand", "name": "Left Hand", "item": str(_equipped_armour.get("left_hand", "")), "instance": str(_equipped_armour_instances.get("left_hand", "")), "reinforcement": int(_equipped_armour_reinforcements.get("left_hand", 0))},
		{"slot": "hands", "name": "Hands", "item": str(_equipped_armour.get("hands", "")), "instance": str(_equipped_armour_instances.get("hands", "")), "reinforcement": int(_equipped_armour_reinforcements.get("hands", 0))},
		{"slot": "legs", "name": "Legs", "item": str(_equipped_armour.get("legs", "")), "instance": str(_equipped_armour_instances.get("legs", "")), "reinforcement": int(_equipped_armour_reinforcements.get("legs", 0))},
		{"slot": "ring", "name": "Ring", "item": ""},
		{"spacer": true},
		{"slot": "feet", "name": "Feet", "item": str(_equipped_armour.get("feet", "")), "instance": str(_equipped_armour_instances.get("feet", "")), "reinforcement": int(_equipped_armour_reinforcements.get("feet", 0))},
		{"spacer": true},
	]


func _update_equipment_hud() -> void:
	for child: Node in equipment_grid.get_children():
		equipment_grid.remove_child(child)
		child.queue_free()

	for slot_data: Variant in _equipment_slots():
		var slot: Dictionary = slot_data
		if bool(slot.get("spacer", false)):
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(100, 100)
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			equipment_grid.add_child(spacer)
			continue
		var item_id: String = str(slot.get("item", ""))
		var instance_id: String = str(slot.get("instance", ""))
		var reinforcement: int = int(slot.get("reinforcement", 0))
		var slot_id: String = str(slot.get("slot", ""))
		var slot_panel := Button.new()
		slot_panel.custom_minimum_size = Vector2(100, 100)
		slot_panel.focus_mode = Control.FOCUS_NONE
		var unequip_pending: bool = (
			not item_id.is_empty()
			and _queued_unequip
			and _queued_item == item_id
			and (_queued_instance_id.is_empty() or _queued_instance_id == instance_id)
		)
		slot_panel.tooltip_text = "%s: %s%s" % [
			slot.get("name", "Equipment"),
			IconCatalog.item_display_name(item_id) if not item_id.is_empty() else "No item equipped",
			" +%d" % reinforcement if reinforcement > 0 else "",
		]
		if slot_id == "ammunition":
			slot_panel.tooltip_text = "Ammunition Pouch • %d/%d types stored • left-click to open" % [
				_ammunition_pouch_items.size(), _ammunition_pouch_unlocked,
			]
		elif slot_id == "ring":
			slot_panel.tooltip_text = "Ring Rack • %d/%d rings equipped • left-click to open" % [
				_ring_rack_items.size(), _ring_rack_capacity,
			]
		elif slot_id == "rune_pouch":
			slot_panel.tooltip_text = "Rune Pouch • %d/%d types stored • %d/%d slots unlocked • left-click to open" % [
				_rune_pouch_items.size(), _rune_pouch_unlocked, _rune_pouch_unlocked, _rune_pouch_capacity,
			]
		if EQUIPMENT_REQUIREMENTS.has(item_id):
			slot_panel.tooltip_text += " • requires %s" % str(EQUIPMENT_REQUIREMENTS[item_id])
		if unequip_pending:
			slot_panel.tooltip_text += " • unequipping…"
		elif not item_id.is_empty():
			slot_panel.tooltip_text += " • left-click to unequip"
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.055, 0.07, 0.085, 0.94)
		slot_style.border_width_left = 2
		slot_style.border_width_top = 2
		slot_style.border_width_right = 2
		slot_style.border_width_bottom = 2
		slot_style.border_color = Color(0.28, 0.34, 0.4, 0.95)
		if not item_id.is_empty():
			slot_style.border_width_left = 3
			slot_style.border_width_top = 3
			slot_style.border_width_right = 3
			slot_style.border_width_bottom = 3
			slot_style.border_color = Color(0.95, 0.72, 0.2)
		slot_style.corner_radius_top_left = 7
		slot_style.corner_radius_top_right = 7
		slot_style.corner_radius_bottom_left = 7
		slot_style.corner_radius_bottom_right = 7
		slot_panel.add_theme_stylebox_override("normal", slot_style)
		var hover_style := slot_style.duplicate() as StyleBoxFlat
		hover_style.bg_color = Color(0.09, 0.13, 0.17, 0.98)
		hover_style.border_color = Color(0.42, 0.55, 0.66, 1.0)
		slot_panel.add_theme_stylebox_override("hover", hover_style)
		var pressed_style := hover_style.duplicate() as StyleBoxFlat
		pressed_style.bg_color = Color(0.08, 0.3, 0.46, 0.98)
		slot_panel.add_theme_stylebox_override("pressed", pressed_style)
		if unequip_pending:
			var pending_style := slot_style.duplicate() as StyleBoxFlat
			pending_style.border_color = Color(0.35, 0.7, 1.0)
			slot_panel.add_theme_stylebox_override("disabled", pending_style)
		slot_panel.icon = (
			ITEM_ICONS.get(item_id) as Texture2D
			if not item_id.is_empty()
			else EQUIPMENT_SLOT_ICONS.get(slot_id, EMPTY_SLOT_ICON) as Texture2D
		)
		slot_panel.expand_icon = true
		slot_panel.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot_panel.add_theme_constant_override("icon_max_width", 64)
		if slot_id == "ammunition":
			slot_panel.disabled = false
			slot_panel.pressed.connect(_toggle_ammunition_pouch)
		elif slot_id == "ring":
			slot_panel.disabled = false
			slot_panel.pressed.connect(_toggle_ring_rack)
		elif slot_id == "rune_pouch":
			slot_panel.disabled = false
			slot_panel.pressed.connect(_toggle_rune_pouch)
		elif not item_id.is_empty():
			slot_panel.disabled = unequip_pending or _player_defeated
			slot_panel.pressed.connect(_request_unequip.bind(item_id, instance_id))
		else:
			slot_panel.disabled = true
			slot_panel.add_theme_stylebox_override("disabled", slot_style)
			slot_panel.add_theme_color_override(
				"icon_disabled_color",
				Color(0.42, 0.47, 0.52, 0.38),
			)
		equipment_grid.add_child(slot_panel)


func _show_detailed_combat_stats() -> void:
	_update_detailed_combat_stats()
	combat_stats_hud.visible = true


func _hide_detailed_combat_stats() -> void:
	combat_stats_hud.visible = false


func _show_combat_stats_page(page: String) -> void:
	_combat_stats_page = page
	combat_stats_offence_button.set_pressed_no_signal(page == "offence")
	combat_stats_defence_button.set_pressed_no_signal(page == "defence")
	combat_stats_effects_button.set_pressed_no_signal(page == "effects")
	_update_detailed_combat_stats()


func _update_detailed_combat_stats() -> void:
	if _combat_stats.is_empty():
		combat_stats_label.text = "Waiting for the server to send combat stats…"
		return
	match _combat_stats_page:
		"defence":
			combat_stats_label.text = _detailed_defence_text()
		"effects":
			combat_stats_label.text = _detailed_effects_text()
		_:
			combat_stats_label.text = _detailed_offence_text()


func _stat_icon(texture: Texture2D) -> String:
	return "[img=18x18]%s[/img] " % texture.resource_path


func _bonus_line(icon: Texture2D, label: String, bonus: int) -> String:
	return "%s%s  %s" % [_stat_icon(icon), label, _signed_stat(bonus)]


func _detailed_offence_text() -> String:
	var offence: Dictionary = _combat_stats.get("equipment_offence", {})
	var accuracy := PackedStringArray()
	var power := PackedStringArray()
	for style: String in ["Melee", "Ranged", "Magic"]:
		var icon: Texture2D = {"Melee": IconCatalog.SWORD, "Ranged": IconCatalog.BOW, "Magic": IconCatalog.STAFF}[style]
		accuracy.append(_bonus_line(icon, style, int(offence.get(style.to_lower() + "_accuracy", 0))))
		power.append(_bonus_line(icon, style, int(offence.get(style.to_lower() + "_strength", 0))))
	var weapon := str(_combat_stats.get("weapon", "unarmed"))
	var weapon_icon: Texture2D = EQUIPMENT_ICONS.get(weapon, IconCatalog.SKILLS["Attack"])
	var modifier := int(_combat_stats.get("attack_interval_modifier", 0))
	var speed := "%s pulse%s" % [_signed_stat(modifier), "" if absi(modifier) == 1 else "s"] if modifier != 0 else "None"
	var details := PackedStringArray([
		_stat_icon(weapon_icon) + IconCatalog.item_display_name(weapon),
		_bonus_line(IconCatalog.SKILLS["Attack"], "Accuracy", int(_combat_stats.get("weapon_accuracy_bonus", 0))),
		_bonus_line(IconCatalog.SKILLS["Strength"], "Power", int(_combat_stats.get("strength_bonus", 0))),
		_bonus_line(ITEM_ICONS["iron_arrow"], "Ammo power", int(_combat_stats.get("ammunition_strength_bonus", 0))),
		_stat_icon(IconCatalog.SKILLS["Agility"]) + "Speed modifier  " + speed,
	])
	return "[table=3][cell][b]GEAR ACCURACY[/b]\n\n%s[/cell][cell][b]GEAR POWER[/b]\n\n%s[/cell][cell][b]WEAPON & AMMO[/b]\n\n%s[/cell][/table]" % [
		"\n\n".join(accuracy), "\n\n".join(power), "\n".join(details),
	]


func _detailed_defence_text() -> String:
	var defence: Dictionary = _combat_stats.get("defence_bonuses", {})
	var resistances: Dictionary = _combat_stats.get("elemental_resistances", {})
	var melee := PackedStringArray()
	for type: String in ["stab", "slash", "crush"]:
		var icon: Texture2D = {"stab": IconCatalog.IRON_DAGGER, "slash": IconCatalog.SWORD, "crush": IconCatalog.MACE}[type]
		melee.append(_bonus_line(icon, type.capitalize(), int(defence.get(type, 0))))
	var other := PackedStringArray([
		_bonus_line(IconCatalog.BOW, "Ranged", int(defence.get("ranged", 0))),
		_bonus_line(IconCatalog.STAFF, "Magic", int(defence.get("magic", 0))),
	])
	var utility := PackedStringArray([
		_bonus_line(IconCatalog.SKILLS["Agility"], "Evasion", int(_combat_stats.get("equipment_evasion_bonus", 0))),
		_bonus_line(IconCatalog.SKILLS["Vitality"], "Bonus health", int(_combat_stats.get("maximum_health_bonus", 0))),
		"%sCrush reduction  %.1f%%" % [_stat_icon(IconCatalog.SKILLS["Defence"]), float(_combat_stats.get("armour_damage_reduction", 0.0)) * 100.0],
	])
	var elements := PackedStringArray()
	for element: String in ["air", "water", "earth", "fire", "holy", "dark"]:
		var rune_id := "shadow_rune" if element == "dark" else element + "_rune"
		elements.append("[cell]%s%s  %d%%[/cell]" % [_stat_icon(ITEM_ICONS[rune_id]), element.capitalize(), int(resistances.get(element, 0))])
	return "[table=3][cell][b]MELEE DEFENCE[/b]\n\n%s[/cell][cell][b]OTHER DEFENCE[/b]\n\n%s[/cell][cell][b]EQUIPMENT UTILITY[/b]\n\n%s[/cell][/table]\n\n[b]ELEMENTAL RESISTANCE[/b]\n[table=3]%s[/table]" % [
		"\n\n".join(melee), "\n\n".join(other), "\n\n".join(utility), "".join(elements),
	]


func _detailed_effects_text() -> String:
	var swift_pieces: int = 0
	for item_id: String in _equipped_armour.values():
		if item_id in ["swift_helm", "swift_body", "swift_boots"]:
			swift_pieces += 1
	var active_sets := PackedStringArray()
	if swift_pieces >= 3:
		active_sets.append("Swift set • attack interval -1 pulse")
	var active_set_text: String = "No active set effects" if active_sets.is_empty() else "\n".join(active_sets)
	return "SET EFFECTS\n%s" % active_set_text


func _signed_stat(value: int) -> String:
	return "+%d" % value if value >= 0 else str(value)


func _apply_inventory_snapshot(inventory: Dictionary) -> void:
	var capacity: int = maxi(0, int(inventory.get("capacity", _inventory_capacity)))
	var items_data: Variant = inventory.get("items", [])
	if typeof(items_data) != TYPE_ARRAY:
		return
	var signature := "%d:%s" % [capacity, JSON.stringify(items_data)]
	if signature == _inventory_signature:
		return
	_inventory_signature = signature
	_inventory_capacity = capacity
	_inventory_items = (items_data as Array).duplicate(true)
	if _use_slot >= 0:
		var source := _inventory_item_at_slot(_use_slot)
		if source.get("item_id", "") != _use_item_id or source.get("instance_id", "") != _use_instance_id:
			_clear_item_use()
	_sync_production_windows()
	_sync_fletching_ui()
	_sync_brewing_ui()
	_update_inventory_hud()
	_update_magic_hud()
	if bank_hud.visible and not _is_test_supply_chest(_active_bank_chest_id):
		_sync_bank_window()


func _apply_bank_snapshot(bank: Dictionary) -> void:
	var capacity: int = maxi(0, int(bank.get("capacity", _bank_capacity)))
	var next_expansion_cost: int = maxi(0, int(bank.get("next_expansion_cost", _bank_next_expansion_cost)))
	var items_data: Variant = bank.get("items", [])
	if typeof(items_data) != TYPE_ARRAY:
		return
	var signature := "%d:%d:%s" % [capacity, next_expansion_cost, JSON.stringify(items_data)]
	if signature == _bank_signature:
		return
	_bank_signature = signature
	_bank_capacity = capacity
	_bank_next_expansion_cost = next_expansion_cost
	_bank_items = (items_data as Array).duplicate(true)
	_sync_bank_window()


func _apply_ammunition_pouch_snapshot(pouch: Dictionary) -> void:
	var capacity: int = int(pouch.get("capacity", 10))
	var unlocked: int = int(pouch.get("unlocked_slots", 2))
	var items_data: Variant = pouch.get("items", [])
	if typeof(items_data) != TYPE_ARRAY:
		return
	var signature := "%d:%d:%s" % [capacity, unlocked, JSON.stringify(items_data)]
	if signature == _ammunition_pouch_signature:
		return
	_ammunition_pouch_signature = signature
	_ammunition_pouch_capacity = capacity
	_ammunition_pouch_unlocked = unlocked
	_ammunition_pouch_items = (items_data as Array).duplicate(true)
	_update_ammunition_pouch_window()
	_update_equipment_hud()


func _setup_ammunition_pouch_window() -> void:
	_ammunition_pouch_window = Window.new()
	_style_interface_window(_ammunition_pouch_window)
	_ammunition_pouch_window.title = "Ammunition Pouch"
	_ammunition_pouch_window.min_size = Vector2i(570, 300)
	_ammunition_pouch_window.size = Vector2i(570, 300)
	_ammunition_pouch_window.visible = false
	_ammunition_pouch_window.close_requested.connect(_close_ammunition_pouch)
	_ammunition_pouch_window.window_input.connect(_on_ammunition_pouch_window_input)
	add_child(_ammunition_pouch_window)
	var shell := _build_container_window_shell(
		_ammunition_pouch_window, "Ammunition Pouch", _close_ammunition_pouch,
	)
	var layout := shell["layout"] as VBoxContainer
	_ammunition_pouch_summary = shell["summary"] as Label
	_ammunition_pouch_grid = GridContainer.new()
	_ammunition_pouch_grid.columns = 5
	_ammunition_pouch_grid.add_theme_constant_override("h_separation", 8)
	_ammunition_pouch_grid.add_theme_constant_override("v_separation", 8)
	layout.add_child(_ammunition_pouch_grid)
	_update_ammunition_pouch_window()


func _toggle_ammunition_pouch() -> void:
	if _ammunition_pouch_window.visible:
		_close_ammunition_pouch()
	else:
		_clear_item_use()
		_ammunition_pouch_window.popup_centered()
		_update_ammunition_pouch_window()
		_update_inventory_hud()


func _close_ammunition_pouch() -> void:
	_ammunition_pouch_window.hide()
	_update_inventory_hud()


func _on_ammunition_pouch_window_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			_close_ammunition_pouch()
			_ammunition_pouch_window.set_input_as_handled()


func _request_ammunition_deposit(inventory_slot: int) -> void:
	if network.send_ammunition_deposit(_next_ammunition_sequence, inventory_slot):
		_next_ammunition_sequence += 1
		status_label.text = "Moving ammunition into the pouch…"


func _request_ammunition_withdraw(pouch_slot: int) -> void:
	if network.send_ammunition_withdraw(_next_ammunition_sequence, pouch_slot):
		_next_ammunition_sequence += 1
		status_label.text = "Moving ammunition into the inventory…"


func _update_ammunition_pouch_window() -> void:
	if _ammunition_pouch_grid == null:
		return
	for child: Node in _ammunition_pouch_grid.get_children():
		_ammunition_pouch_grid.remove_child(child)
		child.queue_free()
	var items_by_slot: Dictionary = {}
	for payload: Variant in _ammunition_pouch_items:
		if typeof(payload) == TYPE_DICTIONARY:
			items_by_slot[int((payload as Dictionary).get("slot", -1))] = payload
	_ammunition_pouch_summary.text = "%d/%d ammunition types stored • %d/%d slots unlocked" % [
		items_by_slot.size(), _ammunition_pouch_unlocked, _ammunition_pouch_unlocked, _ammunition_pouch_capacity,
	]
	for slot: int in range(_ammunition_pouch_capacity):
		var button: Variant = INVENTORY_SLOT_SCRIPT.new()
		button.custom_minimum_size = Vector2(96, 88)
		button.focus_mode = Control.FOCUS_NONE
		button.text = ""
		if slot >= _ammunition_pouch_unlocked:
			button.configure(slot, false, false)
			button.icon = EMPTY_SLOT_ICON
			button.expand_icon = true
			button.disabled = true
			button.modulate = Color(0.28, 0.31, 0.34)
			button.tooltip_text = "Locked ammunition slot"
		elif items_by_slot.has(slot):
			var item: Dictionary = items_by_slot[slot]
			var item_id: String = str(item.get("item_id", ""))
			var quantity: int = int(item.get("quantity", 0))
			button.configure(slot, true, true)
			button.icon = ITEM_ICONS.get(item_id, EMPTY_SLOT_ICON) as Texture2D
			button.expand_icon = true
			button.set_stack_quantity(quantity)
			button.tooltip_text = "%s ×%d • left-click to return the whole stack to inventory" % [item_id.capitalize(), quantity]
			button.pressed.connect(_request_ammunition_withdraw.bind(slot))
		else:
			button.configure(slot, false, true)
			button.icon = EMPTY_SLOT_ICON
			button.expand_icon = true
			button.tooltip_text = "Unlocked ammunition slot • click ammunition in your inventory to store it"
		_ammunition_pouch_grid.add_child(button)


func _apply_ring_rack_snapshot(rack: Dictionary) -> void:
	var capacity: int = int(rack.get("capacity", 4))
	var items_data: Variant = rack.get("items", [])
	if typeof(items_data) != TYPE_ARRAY:
		return
	var signature := "%d:%s" % [capacity, JSON.stringify(items_data)]
	if signature == _ring_rack_signature:
		return
	_ring_rack_signature = signature
	_ring_rack_capacity = capacity
	_ring_rack_items = (items_data as Array).duplicate(true)
	_update_ring_rack_window()
	_update_inventory_hud()
	_update_equipment_hud()


func _style_interface_close_button(button: Button) -> void:
	InterfaceStyle.configure_close_button(button)


func _style_interface_window(window: Window) -> void:
	InterfaceStyle.configure_window(window)


func _build_container_window_shell(
	window: Window,
	heading: String,
	close_action: Callable,
) -> Dictionary:
	window.borderless = true
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", InterfaceStyle.make_panel_style())
	window.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	layout.add_child(header)
	var title_label := Label.new()
	title_label.text = heading
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size", 23)
	header.add_child(title_label)
	var close_button := Button.new()
	_style_interface_close_button(close_button)
	close_button.tooltip_text = "Close"
	close_button.pressed.connect(close_action)
	header.add_child(close_button)
	var summary := Label.new()
	layout.add_child(summary)
	return {"layout": layout, "summary": summary}


func _setup_ring_rack_window() -> void:
	_ring_rack_window = Window.new()
	_style_interface_window(_ring_rack_window)
	_ring_rack_window.title = "Equipped Rings"
	_ring_rack_window.min_size = Vector2i(470, 210)
	_ring_rack_window.size = Vector2i(470, 210)
	_ring_rack_window.visible = false
	_ring_rack_window.close_requested.connect(_close_ring_rack)
	_ring_rack_window.window_input.connect(_on_ring_rack_window_input)
	add_child(_ring_rack_window)
	var shell := _build_container_window_shell(
		_ring_rack_window, "Equipped Rings", _close_ring_rack,
	)
	var layout := shell["layout"] as VBoxContainer
	_ring_rack_summary = shell["summary"] as Label
	_ring_rack_grid = GridContainer.new()
	_ring_rack_grid.columns = 4
	_ring_rack_grid.add_theme_constant_override("h_separation", 8)
	layout.add_child(_ring_rack_grid)
	_update_ring_rack_window()


func _toggle_ring_rack() -> void:
	if _ring_rack_window.visible:
		_close_ring_rack()
	else:
		_ring_rack_window.popup_centered()
		_update_ring_rack_window()


func _close_ring_rack() -> void:
	_ring_rack_window.hide()


func _on_ring_rack_window_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			_close_ring_rack()
			_ring_rack_window.set_input_as_handled()


func _request_ring_deposit(item_id: String, instance_id: String) -> void:
	if instance_id.is_empty():
		status_label.text = "That ring has no item instance"
		return
	if network.send_ring_deposit(_next_ring_sequence, item_id, instance_id):
		_next_ring_sequence += 1
		status_label.text = "Equipping %s…" % str(ITEM_DISPLAY_NAMES.get(item_id, item_id.capitalize()))


func _request_ring_withdraw(rack_slot: int) -> void:
	if network.send_ring_withdraw(_next_ring_sequence, rack_slot):
		_next_ring_sequence += 1
		status_label.text = "Returning ring to the inventory…"


func _update_ring_rack_window() -> void:
	if _ring_rack_grid == null:
		return
	for child: Node in _ring_rack_grid.get_children():
		_ring_rack_grid.remove_child(child)
		child.queue_free()
	var items_by_slot: Dictionary = {}
	for payload: Variant in _ring_rack_items:
		if typeof(payload) == TYPE_DICTIONARY:
			items_by_slot[int((payload as Dictionary).get("slot", -1))] = payload
	_ring_rack_summary.text = "%d/%d rings equipped" % [items_by_slot.size(), _ring_rack_capacity]
	for slot: int in range(_ring_rack_capacity):
		var button: Variant = INVENTORY_SLOT_SCRIPT.new()
		button.custom_minimum_size = Vector2(96, 88)
		button.focus_mode = Control.FOCUS_NONE
		button.text = ""
		if items_by_slot.has(slot):
			var item: Dictionary = items_by_slot[slot]
			var item_id: String = str(item.get("item_id", ""))
			button.configure(slot, true, true)
			button.icon = ITEM_ICONS.get(item_id, EMPTY_SLOT_ICON) as Texture2D
			button.expand_icon = true
			button.tooltip_text = "%s • left-click to return to inventory" % str(ITEM_DISPLAY_NAMES.get(item_id, item_id.capitalize()))
			button.pressed.connect(_request_ring_withdraw.bind(slot))
		else:
			button.configure(slot, false, true)
			button.icon = EQUIPMENT_SLOT_ICONS.get("ring", EMPTY_SLOT_ICON) as Texture2D
			button.expand_icon = true
			button.tooltip_text = "Empty ring slot • click a ring in your inventory to equip it"
		_ring_rack_grid.add_child(button)


func _apply_rune_pouch_snapshot(pouch: Dictionary) -> void:
	var capacity: int = int(pouch.get("capacity", 9))
	var unlocked: int = int(pouch.get("unlocked_slots", 2))
	var items_data: Variant = pouch.get("items", [])
	if typeof(items_data) != TYPE_ARRAY:
		return
	var signature := "%d:%d:%s" % [capacity, unlocked, JSON.stringify(items_data)]
	if signature == _rune_pouch_signature:
		return
	_rune_pouch_signature = signature
	_rune_pouch_capacity = capacity
	_rune_pouch_unlocked = unlocked
	_rune_pouch_items = (items_data as Array).duplicate(true)
	_update_rune_pouch_window()
	_update_inventory_hud()
	_update_magic_hud()
	_update_equipment_hud()


func _setup_rune_pouch_window() -> void:
	_rune_pouch_window = Window.new()
	_style_interface_window(_rune_pouch_window)
	_rune_pouch_window.title = "Rune Pouch"
	_rune_pouch_window.min_size = Vector2i(390, 400)
	_rune_pouch_window.size = Vector2i(390, 400)
	_rune_pouch_window.visible = false
	_rune_pouch_window.close_requested.connect(_close_rune_pouch)
	_rune_pouch_window.window_input.connect(_on_rune_pouch_window_input)
	add_child(_rune_pouch_window)
	var shell := _build_container_window_shell(
		_rune_pouch_window, "Rune Pouch", _close_rune_pouch,
	)
	var layout := shell["layout"] as VBoxContainer
	_rune_pouch_summary = shell["summary"] as Label
	_rune_pouch_grid = GridContainer.new()
	_rune_pouch_grid.columns = 3
	_rune_pouch_grid.add_theme_constant_override("h_separation", 8)
	_rune_pouch_grid.add_theme_constant_override("v_separation", 8)
	layout.add_child(_rune_pouch_grid)
	_update_rune_pouch_window()


func _toggle_rune_pouch() -> void:
	if _rune_pouch_window.visible:
		_close_rune_pouch()
	else:
		_clear_item_use()
		_rune_pouch_window.popup_centered()
		_update_rune_pouch_window()
		_update_inventory_hud()


func _close_rune_pouch() -> void:
	_rune_pouch_window.hide()
	_update_inventory_hud()


func _on_rune_pouch_window_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			_close_rune_pouch()
			_rune_pouch_window.set_input_as_handled()


func _request_rune_deposit(inventory_slot: int) -> void:
	if network.send_rune_deposit(_next_rune_sequence, inventory_slot):
		_next_rune_sequence += 1
		status_label.text = "Moving runes into the pouch…"


func _request_rune_withdraw(pouch_slot: int) -> void:
	if network.send_rune_withdraw(_next_rune_sequence, pouch_slot):
		_next_rune_sequence += 1
		status_label.text = "Moving runes into the inventory…"


func _update_rune_pouch_window() -> void:
	if _rune_pouch_grid == null:
		return
	for child: Node in _rune_pouch_grid.get_children():
		_rune_pouch_grid.remove_child(child)
		child.queue_free()
	var items_by_slot: Dictionary = {}
	for payload: Variant in _rune_pouch_items:
		if typeof(payload) == TYPE_DICTIONARY:
			items_by_slot[int((payload as Dictionary).get("slot", -1))] = payload
	_rune_pouch_summary.text = "%d/%d types stored • %d/%d slots unlocked" % [
		items_by_slot.size(), _rune_pouch_unlocked, _rune_pouch_unlocked, _rune_pouch_capacity,
	]
	for slot: int in range(_rune_pouch_capacity):
		var button: Variant = INVENTORY_SLOT_SCRIPT.new()
		button.custom_minimum_size = Vector2(96, 88)
		button.focus_mode = Control.FOCUS_NONE
		button.text = ""
		if slot >= _rune_pouch_unlocked:
			button.configure(slot, false, false)
			button.icon = EMPTY_SLOT_ICON
			button.expand_icon = true
			button.disabled = true
			button.modulate = Color(0.28, 0.31, 0.34)
			button.tooltip_text = "Locked rune slot"
		elif items_by_slot.has(slot):
			var item: Dictionary = items_by_slot[slot]
			var item_id: String = str(item.get("item_id", ""))
			var quantity: int = int(item.get("quantity", 0))
			button.configure(slot, true, true)
			button.icon = ITEM_ICONS.get(item_id, EMPTY_SLOT_ICON) as Texture2D
			button.expand_icon = true
			button.set_stack_quantity(quantity)
			button.tooltip_text = "%s ×%d • left-click to return the whole stack to inventory" % [item_id.capitalize(), quantity]
			button.pressed.connect(_request_rune_withdraw.bind(slot))
		else:
			button.configure(slot, false, true)
			button.icon = EMPTY_SLOT_ICON
			button.expand_icon = true
			button.tooltip_text = "Unlocked rune slot • click runes in your inventory to store them"
		_rune_pouch_grid.add_child(button)


func _request_bank_deposit(item_id: String, instance_id: String, inventory_slot: int, quantity: int) -> void:
	if not bank_hud.visible or _is_test_supply_chest(_active_bank_chest_id) or item_id.is_empty() or _player_defeated:
		return
	if _is_item_equipped(item_id, instance_id):
		status_label.text = "Unequip the item before depositing it"
		return
	if network.send_bank_deposit(_next_bank_sequence, item_id, inventory_slot, instance_id):
		_next_bank_sequence += 1
		status_label.text = "Depositing %s%s…" % [
			item_id.capitalize(),
			" ×%d" % quantity if quantity > 1 else "",
		]


func _request_bank_withdraw(bank_slot: int, quantity: int = 1) -> void:
	if not bank_hud.visible or _is_test_supply_chest(_active_bank_chest_id) or bank_slot < 0 or _player_defeated:
		return
	if network.send_bank_withdraw(_next_bank_sequence, bank_slot, quantity):
		_next_bank_sequence += 1
		status_label.text = "Withdrawing %d item%s…" % [quantity, "" if quantity == 1 else "s"]


func _request_bank_deposit_all(equipment: bool) -> void:
	if not bank_hud.visible or _active_bank_chest_id != "starter_bank_chest" or _player_defeated:
		return
	if network.send_bank_deposit_all(_next_bank_sequence, equipment):
		_next_bank_sequence += 1


func _request_bank_expansion() -> void:
	if not bank_hud.visible or _is_test_supply_chest(_active_bank_chest_id) or _bank_next_expansion_cost <= 0:
		return
	if network.send_bank_expand(_next_bank_sequence):
		_next_bank_sequence += 1
		status_label.text = "Purchasing 50 bank slots…"


func _sync_bank_window() -> void:
	if _bank_window == null or not bank_hud.visible or _is_test_supply_chest(_active_bank_chest_id):
		return
	_bank_window.render_personal(
		_bank_items, _bank_capacity, _bank_next_expansion_cost, _inventory_quantity("coins"),
	)


func _inventory_quantity(item_id: String) -> int:
	var total: int = 0
	for payload: Variant in _inventory_items:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = payload
		if str(item.get("item_id", "")) == item_id:
			total += int(item.get("quantity", 0))
	return total


func _spell_rune_costs(spell: Dictionary) -> Array[Dictionary]:
	var tooltip_costs: Array[Dictionary] = []
	var costs_value: Variant = spell.get("costs", [])
	if typeof(costs_value) == TYPE_ARRAY:
		for cost_value: Variant in costs_value as Array:
			if typeof(cost_value) != TYPE_DICTIONARY:
				continue
			var cost: Dictionary = cost_value as Dictionary
			var cost_item_id: String = str(cost.get("item_id", ""))
			var cost_quantity: int = int(cost.get("quantity", 0))
			if cost_item_id.is_empty() or cost_quantity <= 0:
				continue
			var cost_name: String = IconCatalog.item_display_name(cost_item_id)
			var available_runes: int = _available_rune_quantity(cost_item_id)
			tooltip_costs.append({
				"name": cost_name,
				"quantity": cost_quantity,
				"available": available_runes,
				"missing": available_runes < cost_quantity,
				"icon": ITEM_ICONS.get(cost_item_id, EMPTY_SLOT_ICON),
			})
	return tooltip_costs


func _update_combat_supply_warning() -> void:
	var warning := ""
	if not _player_defeated and not _combat_target.is_empty():
		match _last_action_result:
			"missing_ammunition":
				if _equipped_weapon == "one_handed_crossbow":
					warning = "Equip usable bolts in your ammo pouch."
				elif _is_shortbow_weapon(_equipped_weapon):
					warning = "Equip usable arrows in your ammo pouch."
			"missing_reagents":
				if not _selected_spell.is_empty():
					warning = _missing_spell_rune_message()
	if warning != _combat_supply_warning:
		_combat_supply_warning = warning
		if not warning.is_empty():
			_append_game_message(warning, true)


func _missing_spell_rune_message() -> String:
	for spell: Dictionary in _spells:
		if str(spell.get("id", "")) != _selected_spell:
			continue
		var missing := PackedStringArray()
		for cost: Dictionary in _spell_rune_costs(spell):
			if cost.missing:
				missing.append("%d × %s" % [int(cost.quantity) - int(cost.available), cost.name])
		if missing.is_empty():
			return ""
		return "%s needs %s." % [spell.get("name", _selected_spell.capitalize()), ", ".join(missing)]
	return "You need more runes to cast this spell."


func _available_rune_quantity(item_id: String) -> int:
	var total: int = _inventory_quantity(item_id)
	for payload: Variant in _rune_pouch_items:
		if typeof(payload) == TYPE_DICTIONARY and str((payload as Dictionary).get("item_id", "")) == item_id:
			total += int((payload as Dictionary).get("quantity", 0))
	return total


func _update_inventory_hud() -> void:
	if _inventory_window == null:
		return
	var presentations: Dictionary = {}
	var is_banking: bool = bank_hud.visible and not _is_test_supply_chest(_active_bank_chest_id)
	var is_trading: bool = merchant_window.visible and not _active_merchant_id.is_empty()
	var is_storing_ammunition: bool = _ammunition_pouch_window != null and _ammunition_pouch_window.visible
	var is_storing_runes: bool = _rune_pouch_window != null and _rune_pouch_window.visible
	for payload: Variant in _inventory_items:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = payload
		var slot: int = int(item.get("slot", -1))
		var item_id: String = str(item.get("item_id", ""))
		var quantity: int = int(item.get("quantity", 0))
		if slot < 0 or slot >= _inventory_capacity or item_id.is_empty() or quantity <= 0:
			continue
		var instance_id: String = str(item.get("instance_id", ""))
		var reinforcement: int = int(item.get("reinforcement", 0))
		var is_equipable: bool = EQUIPMENT_ICONS.has(item_id) or ARMOUR_SLOTS.has(item_id) or _spellbook_items.has(item_id)
		var is_consumable: bool = CONSUMABLE_ITEMS.has(item_id)
		var primary_action := _inventory_action_for_item(item_id)
		var equipment_pending: bool = _last_equipment_sequence < _next_equipment_sequence - 1
		var is_queued: bool = equipment_pending and _queued_item == item_id and (
			_queued_instance_id.is_empty() or _queued_instance_id == instance_id
		)
		var is_consume_queued: bool = _queued_consume_item == item_id and _queued_consume_slot == slot
		var is_equipped: bool = _is_item_equipped(item_id, instance_id)
		var item_status: String = ""
		if is_queued:
			item_status = "Queued"
		elif is_consume_queued:
			item_status = "Using"
		elif is_equipped:
			item_status = "Equipped"
		var quantity_text: String = " ×%d" % quantity if quantity > 1 else ""
		var reinforcement_text: String = " +%d" % reinforcement if reinforcement > 0 else ""
		var status_text: String = " • %s" % item_status if not item_status.is_empty() else ""
		var equip_action: String = "left-click to unequip" if is_equipped else "left-click to equip"
		var interaction_text: String = "Shift-click to drop" if not instance_id.is_empty() else "Shift-click to drop all"
		if is_equipable:
			interaction_text = "%s • %s" % [equip_action, interaction_text]
		elif is_consumable:
			var consumable: Dictionary = CONSUMABLE_ITEMS[item_id] as Dictionary
			if consumable.get("cooldown_group", "") == "food":
				interaction_text = "left-click to eat (+%d health, max %d/slot) • %s" % [
					int(consumable.get("healing", 0)), int(consumable.get("stack_limit", 1)), interaction_text,
				]
			elif int(consumable.get("healing", 0)) > 0:
				interaction_text = "left-click to drink (+%d health) • %s" % [int(consumable.healing), interaction_text]
			elif int(consumable.get("prayer_restore", 0)) > 0:
				interaction_text = "left-click to drink one dose (+%d prayer, max %d doses/slot) • %s" % [
					int(consumable.get("prayer_restore", 0)), int(consumable.get("stack_limit", 1)), interaction_text,
				]
			else:
				interaction_text = "left-click to drink (%s, max %d doses/slot) • %s" % [
					str(consumable.get("effect", consumable.get("boost", ""))), int(consumable.get("stack_limit", 1)), interaction_text,
				]
		elif primary_action == "brew":
			interaction_text = "left-click to open Experimental Brewing • %s" % interaction_text
		elif primary_action == "fletch":
			interaction_text = "left-click to open Fletching • %s" % interaction_text
		elif primary_action == "cut_gem":
			interaction_text = "left-click to cut with a Chisel • %s" % interaction_text
		if primary_action == "use":
			interaction_text = "left-click to use • %s" % interaction_text
		elif FIREMAKING_LOGS.has(item_id):
			interaction_text += " • select a Tinderbox first to light"
		if is_equipped and _spellbook_items.has(item_id):
			interaction_text = "left-click to unequip • Shift-click to unequip and drop"
		if _use_slot >= 0:
			interaction_text = "Click to cancel" if slot == _use_slot else "Use %s on this item" % IconCatalog.item_display_name(_use_item_id)
		if is_banking:
			interaction_text = "left-click to deposit whole stack"
		elif is_trading:
			var sell_price: int = int(item.get("sell_price", 0))
			interaction_text = (
				"left-click to sell one • right-click for quantity options"
				if sell_price > 0 else "cannot be sold"
			)
		elif is_storing_ammunition and AMMUNITION_ITEMS.has(item_id):
			interaction_text = "left-click to move the whole stack into the ammunition pouch"
		elif is_storing_runes and RUNE_ITEMS.has(item_id):
			interaction_text = "left-click to move the whole stack into the rune pouch"
		elif AMMUNITION_ITEMS.has(item_id):
			interaction_text = "left-click to move the whole stack into the ammunition pouch • %s" % interaction_text
		elif RUNE_ITEMS.has(item_id):
			interaction_text = "left-click to move the whole stack into the rune pouch • %s" % interaction_text
		var tooltip := "%s%s%s%s • slot %d — %s" % [
			str(ITEM_DISPLAY_NAMES.get(item_id, item_id.capitalize())), reinforcement_text,
			quantity_text, status_text, slot + 1, interaction_text,
		]
		if EQUIPMENT_REQUIREMENTS.has(item_id):
			tooltip += " • requires %s" % str(EQUIPMENT_REQUIREMENTS[item_id])
		presentations[slot] = {
			"icon": ITEM_ICONS.get(item_id, EMPTY_SLOT_ICON),
			"quantity": quantity,
			"reinforcement": reinforcement,
			"toggle_mode": is_equipable and not is_banking and not is_trading,
			"pressed": not _queued_unequip if is_queued else is_equipped,
			"tooltip": tooltip,
			"disabled": _player_defeated and is_equipable,
			"highlight": "selected" if slot == _use_slot else "pending" if is_queued or is_consume_queued else "equipped" if is_equipped else "",
			"cooldown_seconds": (
				float(maxi(0, _consume_cooldown_pulse(item_id) - _action_pulse)) * ACTION_PULSE_SECONDS
				if is_consumable else 0.0
			),
		}
	_inventory_window.render(presentations, _inventory_capacity)


func _on_inventory_slot_pressed(inventory_slot: int) -> void:
	var item := _inventory_item_at_slot(inventory_slot)
	if item.is_empty():
		return
	var item_id: String = str(item.get("item_id", ""))
	var instance_id: String = str(item.get("instance_id", ""))
	var quantity: int = int(item.get("quantity", 1))
	if merchant_window.visible and not _active_merchant_id.is_empty():
		if int(item.get("sell_price", 0)) <= 0:
			status_label.text = "The shopkeeper will not buy that item"
			return
		_request_merchant_sale(inventory_slot, 1)
		return
	if bank_hud.visible and not _is_test_supply_chest(_active_bank_chest_id):
		_request_bank_deposit(item_id, instance_id, inventory_slot, quantity)
		return
	_on_inventory_item_pressed(
		item_id, instance_id, _inventory_action_for_item(item_id), inventory_slot,
	)


func _inventory_item_at_slot(inventory_slot: int) -> Dictionary:
	for payload: Variant in _inventory_items:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var item := payload as Dictionary
		if int(item.get("slot", -1)) == inventory_slot:
			return item
	return {}


func _sync_fires(fire_payloads: Variant) -> void:
	if typeof(fire_payloads) != TYPE_ARRAY:
		return
	var active_ids: Dictionary = {}
	for payload: Variant in fire_payloads as Array:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var fire_data := payload as Dictionary
		var fire_id: String = str(fire_data.get("id", ""))
		var position_data: Variant = fire_data.get("position", {})
		if fire_id.is_empty() or typeof(position_data) != TYPE_DICTIONARY:
			continue
		var view := _fire_views.get(fire_id) as Node3D
		if view == null:
			view = WORLD_FIRE_SCRIPT.new() as Node3D
			view.name = "Fire_%s" % fire_id
			fires.add_child(view)
			_fire_views[fire_id] = view
		var coordinates := position_data as Dictionary
		view.position = Vector3(
			float(coordinates.get("x", 0.0)),
			float(coordinates.get("y", 0.0)),
			float(coordinates.get("z", 0.0)),
		)
		active_ids[fire_id] = true
	for fire_id: String in _fire_views.keys():
		if active_ids.has(fire_id):
			continue
		var departed := _fire_views.get(fire_id) as Node3D
		if departed != null:
			departed.queue_free()
		_fire_views.erase(fire_id)


func _format_damage_range(minimum_damage: int, maximum_damage: int) -> String:
	if minimum_damage == maximum_damage:
		return str(minimum_damage)
	return "%d–%d" % [minimum_damage, maximum_damage]


func _ensure_attack_range_indicator(player_view: PlayerView) -> void:
	if _attack_range_indicator == null:
		_attack_range_indicator = Node3D.new()
		_attack_range_indicator.name = "AttackRangeIndicator"
		_attack_range_fill = MeshInstance3D.new()
		_attack_range_fill.name = "Fill"
		_attack_range_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_attack_range_indicator.add_child(_attack_range_fill)
		_attack_range_indicator.visible = false
		player_view.add_child(_attack_range_indicator)
	elif _attack_range_indicator.get_parent() != player_view:
		_attack_range_indicator.reparent(player_view, false)


func _update_attack_range_indicator(target_id: String) -> void:
	if _attack_range_indicator == null:
		return
	var attack_range: float = float(_combat_matchup.get("player_attack_range", 0.0))
	var should_show: bool = not target_id.is_empty() and attack_range > 0.0 and not _player_defeated
	_attack_range_indicator.visible = should_show
	if not should_show or is_equal_approx(attack_range, _displayed_attack_range):
		return
	_displayed_attack_range = attack_range
	var fill_mesh := CylinderMesh.new()
	fill_mesh.top_radius = attack_range
	fill_mesh.bottom_radius = attack_range
	fill_mesh.height = 0.025
	fill_mesh.radial_segments = 96
	var fill_material := StandardMaterial3D.new()
	fill_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fill_material.albedo_color = Color(0.16, 0.62, 0.92, 0.2)
	fill_material.emission_enabled = true
	fill_material.emission = Color(0.05, 0.24, 0.42, 1.0)
	fill_material.emission_energy_multiplier = 1.15
	fill_mesh.material = fill_material
	_attack_range_fill.mesh = fill_mesh
	_attack_range_fill.position.y = 0.065


func _on_target_details_toggled(open: bool) -> void:
	_target_details_open = open
	target_details_button.text = "‹" if open else "›"
	target_details_hud.visible = open and _target_hud_active
	_position_target_details_hud()


func _on_player_details_toggled(open: bool) -> void:
	_player_details_open = open
	player_details_button.text = "‹" if open else "›"
	player_details_hud.visible = open and _target_hud_active
	_position_player_details_hud()


func _position_player_details_hud() -> void:
	if player_details_hud == null or player_vitals_hud == null:
		return
	player_details_hud.scale = player_vitals_hud.scale
	var gap: float = 10.0
	var details_size: Vector2 = player_details_hud.size * player_details_hud.scale
	var vitals_size: Vector2 = player_vitals_hud.size * player_vitals_hud.scale
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var position := Vector2(
		player_vitals_hud.global_position.x + vitals_size.x + gap,
		player_vitals_hud.global_position.y,
	)
	if position.x + details_size.x > viewport_size.x:
		position.x = player_vitals_hud.global_position.x - details_size.x - gap
	position.x = clampf(position.x, 0.0, maxf(0.0, viewport_size.x - details_size.x))
	position.y = clampf(position.y, 0.0, maxf(0.0, viewport_size.y - details_size.y))
	player_details_hud.global_position = position


func _position_target_details_hud() -> void:
	if target_details_hud == null or target_hud == null:
		return
	target_details_hud.scale = target_hud.scale
	var gap: float = 10.0
	var details_size: Vector2 = target_details_hud.size * target_details_hud.scale
	var target_size: Vector2 = target_hud.size * target_hud.scale
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var position := Vector2(
		target_hud.global_position.x + target_size.x + gap,
		target_hud.global_position.y,
	)
	if position.x + details_size.x > viewport_size.x:
		position.x = target_hud.global_position.x - details_size.x - gap
	position.x = clampf(position.x, 0.0, maxf(0.0, viewport_size.x - details_size.x))
	position.y = clampf(position.y, 0.0, maxf(0.0, viewport_size.y - details_size.y))
	target_details_hud.global_position = position


func _update_combat_boost_hud() -> void:
	var entries: Array[Dictionary] = _combat_boost_display_entries()
	combat_boost_hud.visible = not entries.is_empty()
	var active_potion_ids: Array[String] = []
	for entry_index: int in range(entries.size()):
		var entry: Dictionary = entries[entry_index]
		var potion_id: String = str(entry.get("potion_id", ""))
		active_potion_ids.append(potion_id)
		if not _combat_boost_widgets.has(potion_id):
			_combat_boost_widgets[potion_id] = _create_combat_boost_timer(entry)
		var timer: VBoxContainer = _combat_boost_widgets[potion_id] as VBoxContainer
		timer.tooltip_text = "%s\n%s" % [IconCatalog.item_display_name(potion_id), "\n".join(entry["bonuses"])]
		combat_boost_row.move_child(timer, entry_index)
		var expires_at_pulse: int = int(entry.get("expires_at_pulse", _action_pulse))
		var remaining_pulses: int = maxi(0, expires_at_pulse - _action_pulse)
		var remaining_seconds: int = ceili(remaining_pulses * 0.6)
		var minutes: int = remaining_seconds / 60
		var seconds: int = remaining_seconds % 60
		var time_label: Label = timer.get_node("Time") as Label
		time_label.text = "%d:%02d" % [minutes, seconds]

	for potion_id_data: Variant in _combat_boost_widgets.keys():
		var potion_id: String = str(potion_id_data)
		if potion_id in active_potion_ids:
			continue
		var expired_timer: VBoxContainer = _combat_boost_widgets[potion_id] as VBoxContainer
		_combat_boost_widgets.erase(potion_id)
		combat_boost_row.remove_child(expired_timer)
		expired_timer.queue_free()


func _create_combat_boost_timer(entry: Dictionary) -> VBoxContainer:
	var potion_id: String = str(entry.get("potion_id", ""))
	var timer := VBoxContainer.new()
	timer.custom_minimum_size = Vector2(48.0, 52.0)
	timer.alignment = BoxContainer.ALIGNMENT_CENTER

	combat_boost_row.add_child(timer)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(36.0, 34.0)
	icon.texture = IconCatalog.centered_icon(
		ITEM_ICONS.get(potion_id, EMPTY_SLOT_ICON) as Texture2D,
	)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer.add_child(icon)

	var time_label := Label.new()
	time_label.name = "Time"
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.78))
	time_label.add_theme_color_override("font_outline_color", Color(0.03, 0.035, 0.04))
	time_label.add_theme_constant_override("outline_size", 3)
	time_label.add_theme_font_size_override("font_size", 14)
	time_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer.add_child(time_label)
	return timer


func _combat_boost_display_entries() -> Array[Dictionary]:
	var by_potion: Dictionary = {}
	var entries: Array[Dictionary] = []
	for boost_data: Variant in _active_combat_boosts:
		if typeof(boost_data) != TYPE_DICTIONARY:
			continue
		var boost: Dictionary = boost_data
		var expiry := int(boost.get("expires_at_pulse", 0))
		if expiry <= _action_pulse:
			continue
		var skill := str(boost.get("skill", ""))
		var levels := int(boost.get("levels", 0))
		var potion_id := str(boost.get("potion_id", ""))
		if potion_id.is_empty():
			# Older servers sent fixed bonuses without a source item.
			match skill:
				"attack", "strength", "defence": potion_id = "melee_potion"
				"range": potion_id = "ranging_potion"
				"magic": potion_id = "magic_potion"
				_: continue
			if levels == 6:
				potion_id = "greater_" + potion_id
		if not by_potion.has(potion_id):
			var entry := {"potion_id": potion_id, "expires_at_pulse": expiry, "bonuses": []}
			by_potion[potion_id] = entry
			entries.append(entry)
		if skill.is_empty():
			var definition: Dictionary = CONSUMABLE_ITEMS.get(potion_id, {})
			by_potion[potion_id]["bonuses"].append(str(definition.get("effect", "")))
		else:
			by_potion[potion_id]["bonuses"].append("%s +%d" % [skill.capitalize(), levels])
	return entries


func _update_combat_hud() -> void:
	var state: String = "queued" if _last_action_sequence < _next_action_sequence - 1 else _last_action_result
	if _player_defeated:
		state = "respawn in %d" % maxi(0, _player_respawn_at_pulse - _action_pulse)
	player_health_bar.max_value = maxi(1, _player_maximum_health)
	player_health_bar.value = _player_health
	player_health_label.text = "Health  %d/%d" % [
		_player_health,
		_player_maximum_health,
	]
	player_prayer_bar.max_value = maxi(1, _player_maximum_prayer)
	player_prayer_bar.value = _player_prayer
	player_prayer_label.text = "Prayer  %d/%d" % [_player_prayer, _player_maximum_prayer]
	var target_ids: Array = _target_states.keys()
	target_ids.sort()
	var displayed_target_key: String = _combat_target
	var displayed_target: Dictionary = _target_states.get(displayed_target_key, {})
	if displayed_target.is_empty() and _remote_player_states.has(displayed_target_key):
		displayed_target = (_remote_player_states.get(displayed_target_key, {}) as Dictionary).duplicate(true)
		displayed_target["name"] = "Player"
		displayed_target["target_id"] = str(displayed_target.get("combat_target", ""))
		displayed_target["attack_type"] = "player"
	if displayed_target.is_empty():
		displayed_target_key = ""
		for target_id: String in target_ids:
			var candidate: Dictionary = _target_states[target_id]
			if str(candidate.get("target_id", "")) == _local_player_id:
				displayed_target_key = target_id
				break
		displayed_target = _target_states.get(displayed_target_key, {})
	_target_hud_active = not displayed_target_key.is_empty() and not displayed_target.is_empty()
	target_hud.visible = _target_hud_active or _hud_edit_mode
	player_details_button.disabled = not _target_hud_active and not _hud_edit_mode
	player_details_hud.visible = _hud_edit_mode or (_target_hud_active and _player_details_open)
	target_details_hud.visible = _hud_edit_mode or (_target_hud_active and _target_details_open)
	_position_player_details_hud()
	_position_target_details_hud()
	var displayed_health: int = int(displayed_target.get("health", 0))
	var displayed_maximum_health: int = int(displayed_target.get("maximum_health", 100))
	var displayed_defeated: bool = bool(displayed_target.get("defeated", false))
	var displayed_respawn_pulse: int = int(displayed_target.get("respawn_at_pulse", 0))
	var displayed_target_id: String = str(displayed_target.get("target_id", ""))
	var target_name: String = str(displayed_target.get("name", "No Target"))
	var target_combat_level: int = int(displayed_target.get("combat_level", 1))
	var target_attack_type: String = str(displayed_target.get("attack_type", "crush")).capitalize()
	target_health_bar.max_value = maxi(1, displayed_maximum_health)
	target_health_bar.value = displayed_health
	target_health_label.text = "%s  •  Lv %d" % [target_name, target_combat_level]
	target_health_value.text = "%d/%d" % [displayed_health, displayed_maximum_health]
	var target_health_ratio: float = clampf(
		float(displayed_health) / float(maxi(1, displayed_maximum_health)), 0.0, 1.0,
	)
	var low_health_colour := Color(0.86, 0.16, 0.14)
	var medium_health_colour := Color(0.95, 0.65, 0.12)
	var full_health_colour := Color(0.14, 0.72, 0.28)
	_target_health_fill_style.bg_color = (
		medium_health_colour.lerp(full_health_colour, (target_health_ratio - 0.5) * 2.0)
		if target_health_ratio >= 0.5
		else low_health_colour.lerp(medium_health_colour, target_health_ratio * 2.0)
	)
	var matchup_matches: bool = (
		str(_combat_matchup.get("target_id", "")) == displayed_target_key
		and not displayed_target_key.is_empty()
	)
	target_details_title.text = "%s Details" % target_name
	player_details_combat_level.text = str(_player_combat_level)
	player_details_dodge.text = "%d%%" % roundi(_player_dodge_rate * 100.0)
	target_details_attack_type.text = target_attack_type
	if matchup_matches:
		player_details_accuracy.text = "%d%%" % roundi(float(_combat_matchup.get("player_hit_chance", 0.0)) * 100.0)
		player_details_damage.text = _format_damage_range(
			int(_combat_matchup.get("player_minimum_damage", 0)),
			int(_combat_matchup.get("player_maximum_damage", 0)),
		)
		target_details_target_accuracy.text = "%d%%" % roundi(float(_combat_matchup.get("target_hit_chance", 0.0)) * 100.0)
		target_details_target_damage.text = _format_damage_range(
			int(_combat_matchup.get("target_minimum_damage", 0)),
			int(_combat_matchup.get("target_maximum_damage", 0)),
		)
	else:
		player_details_accuracy.text = "—"
		player_details_damage.text = "—"
		target_details_target_accuracy.text = "—"
		target_details_target_damage.text = "—"
	_update_attack_range_indicator(displayed_target_key if matchup_matches else "")

	var has_aggro: bool = displayed_target_id == _local_player_id
	aggro_icon.visible = has_aggro
	aggro_icon.modulate = Color(1.0, 0.22, 0.18)
	aggro_icon.tooltip_text = "Enemy is targeting you"
	if _player_defeated:
		combat_state_label.text = "Defeated — %s" % state
	elif displayed_defeated:
		combat_state_label.text = "Target respawns in %d pulses" % maxi(0, displayed_respawn_pulse - _action_pulse)
	elif _auto_approaching:
		combat_state_label.text = "Closing distance to target"
	elif not _combat_supply_warning.is_empty():
		combat_state_label.text = _combat_supply_warning
	elif not _combat_target.is_empty():
		combat_state_label.text = "Auto-attacking %s  •  Last: %s" % [_combat_target, state]
	elif has_aggro:
		combat_state_label.text = "Not attacking — create distance to escape"
	else:
		combat_state_label.text = "Out of combat"
	var weapon_interval: int = int(_combat_stats.get("attack_interval", 4))
	if _equipped_weapon.ends_with("_dagger"):
		weapon_interval = int(_combat_stats.get("attack_interval", 3))
	elif _is_shortbow_weapon(_equipped_weapon):
		weapon_interval = int(_combat_stats.get("attack_interval", 4 if _combat_style == "rapid" else 5))
	elif _equipped_weapon == "mace" or _is_magic_focus_weapon(_equipped_weapon):
		weapon_interval = int(_combat_stats.get("attack_interval", 5))
	elif _equipped_weapon == "battle_axe":
		weapon_interval = int(_combat_stats.get("attack_interval", 6))
	if not _selected_spell.is_empty():
		weapon_interval = int(_combat_stats.get("attack_interval", 5))
	var remaining: int = maxi(0, _next_attack_pulse - _action_pulse)
	cooldown_bar.max_value = weapon_interval
	cooldown_bar.value = weapon_interval - mini(weapon_interval, remaining)
	attack_ready_indicator.visible = _target_hud_active or _hud_edit_mode
	if _auto_approaching:
		cooldown_label.text = "Attack: closing distance"
		attack_ready_indicator.text = "◆"
		attack_ready_indicator.add_theme_color_override("font_color", Color(0.3, 0.72, 1.0))
		attack_ready_indicator.tooltip_text = "Closing distance"
	elif _combat_target.is_empty():
		cooldown_label.text = "Attack: idle"
		attack_ready_indicator.text = "●"
		attack_ready_indicator.add_theme_color_override("font_color", Color(0.5, 0.54, 0.6))
		attack_ready_indicator.tooltip_text = "Not attacking"
	elif not _combat_supply_warning.is_empty():
		cooldown_label.text = _combat_supply_warning
		attack_ready_indicator.text = "!"
		attack_ready_indicator.add_theme_color_override("font_color", Color(1.0, 0.45, 0.32))
		attack_ready_indicator.tooltip_text = _combat_supply_warning
	elif remaining > 0:
		cooldown_label.text = "Next attack in %d pulse%s" % [remaining, "" if remaining == 1 else "s"]
		attack_ready_indicator.text = "◌"
		attack_ready_indicator.add_theme_color_override("font_color", Color(1.0, 0.68, 0.2))
		attack_ready_indicator.tooltip_text = "Attack recovering • %.1fs" % (remaining * 0.6)
	else:
		cooldown_label.text = "Attack ready"
		attack_ready_indicator.text = "●"
		attack_ready_indicator.add_theme_color_override("font_color", Color(0.3, 0.9, 0.4))
		attack_ready_indicator.tooltip_text = "Attack ready"

	var equipment_pending: bool = _last_equipment_sequence < _next_equipment_sequence - 1
	var queued_weapon: String = _queued_item if EQUIPMENT_ICONS.has(_queued_item) else ""
	var displayed_weapon: String = queued_weapon if equipment_pending and not queued_weapon.is_empty() else _equipped_weapon
	sword_button.set_pressed_no_signal(displayed_weapon == "iron_sword")
	dagger_button.set_pressed_no_signal(displayed_weapon == "bronze_dagger")
	bow_button.set_pressed_no_signal(_is_shortbow_weapon(displayed_weapon))
	sword_button.text = "1  Sword%s" % ("  • queued" if equipment_pending and queued_weapon == "iron_sword" else "")
	dagger_button.text = "2  Bronze Dagger%s" % ("  • queued" if equipment_pending and queued_weapon == "bronze_dagger" else "")
	bow_button.text = "3  Bow%s" % ("  • queued" if equipment_pending and _is_shortbow_weapon(queued_weapon) else "")
	sword_button.disabled = _player_defeated
	dagger_button.disabled = _player_defeated
	bow_button.disabled = _player_defeated
	disengage_button.disabled = _player_defeated or (_combat_target.is_empty() and _last_action_sequence >= _next_action_sequence - 1)
