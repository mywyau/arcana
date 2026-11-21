class_name IconCatalog
extends RefCounted

const ITEM_DISPLAY_NAMES: Dictionary = {
	"mages_hood": "Mage's Hood", "mages_gloves": "Mage's Gloves", "mages_boots": "Mage's Boots",
	"mages_bottoms": "Mage's Bottoms", "mages_robe_top": "Mage's Robe Top",
	"ghostink": "GhostInk", "one_handed_crossbow": "One-handed Crossbow",
	"bronze_dagger": "Bronze Dagger",
	"gatherers_tonic": "Gatherer's Tonic",
	"fire_pepper": "Fire Pepper", "cinnabark": "Cinnabark",
	"shadow_rune": "Shadow Rune",
	"runestone": "Runestone",
	"dawnpetal": "Dawnpetal", "nightbloom": "Nightbloom",
	"ruby_amulet": "Ruby Amulet", "emerald_amulet": "Emerald Amulet",
	"sapphire_amulet": "Sapphire Amulet", "amulet_of_fury": "Amulet of Fury",
	"diamond_amulet": "Diamond Amulet",
	"skin_bible": "Skin Bible", "holy_book": "Holy Book", "clerics_tome": "Cleric's Tome",
	"ruby_ring": "Ruby Ring", "emerald_ring": "Emerald Ring",
	"sapphire_ring": "Sapphire Ring", "diamond_ring": "Diamond Ring",
	"ring_of_might": "Ring of Might", "ring_of_marksmanship": "Ring of Marksmanship",
	"ring_of_sorcery": "Ring of Sorcery",
	"tyrants_ring": "Tyrant's Ring",
	"ranged_tyrants_ring": "Ranged Tyrant's Ring",
	"mage_tyrants_ring": "Mage Tyrant's Ring",
	"vanguard_cape": "Vanguard Cape", "wayfarer_cape": "Wayfarer Cape", "arcanist_cape": "Arcanist Cape",
	"apprentice_wand": "Apprentice Wand", "moonspun_wand": "Moonspun Wand",
	"mages_staff": "Mage's Staff", "enchanted_staff": "Enchanted Staff", "stardew_staff": "Stardew Staff",
}

static var _centered_icon_cache: Dictionary = {}


static func item_display_name(item_id: String) -> String:
	return str(ITEM_DISPLAY_NAMES.get(item_id, item_id.capitalize()))


# Some source icons have asymmetric transparent padding. Keep their original
# canvas size and visible scale, but move the painted pixels to its centre.
static func centered_icon(texture: Texture2D) -> Texture2D:
	if texture == null:
		return texture
	var cache_key: String = texture.resource_path
	if cache_key.is_empty():
		cache_key = str(texture.get_instance_id())
	if _centered_icon_cache.has(cache_key):
		return _centered_icon_cache[cache_key] as Texture2D
	var source: Image = texture.get_image()
	if source == null or source.is_empty():
		return texture
	source.convert(Image.FORMAT_RGBA8)
	var used_rect: Rect2i = source.get_used_rect()
	if used_rect.size.x <= 0 or used_rect.size.y <= 0:
		return texture
	var centered := Image.create(
		source.get_width(),
		source.get_height(),
		false,
		Image.FORMAT_RGBA8,
	)
	centered.fill(Color.TRANSPARENT)
	var destination := Vector2i(
		(source.get_width() - used_rect.size.x) / 2,
		(source.get_height() - used_rect.size.y) / 2,
	)
	centered.blit_rect(source, used_rect, destination)
	var result := ImageTexture.create_from_image(centered)
	_centered_icon_cache[cache_key] = result
	return result

# Equipment and item icons.
const SWORD: Texture2D = preload("res://assets/icons/equipment/weapons/iron_sword.png")
const BRONZE_SWORD: Texture2D = preload("res://assets/icons/equipment/weapons/bronze_sword.png")
const STEEL_SWORD: Texture2D = preload("res://assets/icons/equipment/weapons/steel_sword.png")
const MITHRIL_SWORD: Texture2D = preload("res://assets/icons/equipment/weapons/mithril_sword.png")
const ADAMANTITE_SWORD: Texture2D = preload("res://assets/icons/equipment/weapons/adamantite_sword.png")
const BRONZE_DAGGER: Texture2D = preload("res://assets/icons/equipment/weapons/bronze_dagger.png")
const IRON_DAGGER: Texture2D = preload("res://assets/icons/equipment/weapons/iron_dagger.png")
const STEEL_DAGGER: Texture2D = preload("res://assets/icons/equipment/weapons/steel_dagger.png")
const MITHRIL_DAGGER: Texture2D = preload("res://assets/icons/equipment/weapons/mithril_dagger.png")
const ADAMANTITE_DAGGER: Texture2D = preload("res://assets/icons/equipment/weapons/adamantite_dagger.png")
const BOW: Texture2D = preload("res://assets/icons/equipment/weapons/shortbow.png")
const OAK_SHORTBOW: Texture2D = preload("res://assets/icons/equipment/weapons/oak_shortbow.png")
const WILLOW_SHORTBOW: Texture2D = preload("res://assets/icons/equipment/weapons/willow_shortbow.png")
const MAPLE_SHORTBOW: Texture2D = preload("res://assets/icons/equipment/weapons/maple_shortbow.png")
const YEW_SHORTBOW: Texture2D = preload("res://assets/icons/equipment/weapons/yew_shortbow.png")
const MACE: Texture2D = preload("res://assets/icons/equipment/weapons/mace.png")
const BATTLE_AXE: Texture2D = preload("res://assets/icons/equipment/weapons/battle_axe.png")
const STAFF: Texture2D = preload("res://assets/icons/equipment/weapons/mages_staff.png")
const WAND: Texture2D = preload("res://assets/icons/equipment/weapons/apprentice_wand.png")
const MOONSPUN_WAND: Texture2D = preload("res://assets/icons/equipment/weapons/moonspun_wand.png")
const ENCHANTED_STAFF: Texture2D = preload("res://assets/icons/equipment/weapons/enchanted_staff.png")
const STARDEW_STAFF: Texture2D = preload("res://assets/icons/equipment/weapons/stardew_staff.png")
const SPEAR: Texture2D = preload("res://assets/icons/equipment/weapons/spear.png")
const HALBERD: Texture2D = preload("res://assets/icons/equipment/weapons/halberd.png")
const CROSSBOW: Texture2D = preload("res://assets/icons/equipment/weapons/one_handed_crossbow.png")
const TRAINING_HELM: Texture2D = preload("res://assets/icons/equipment/armour/training_helm.png")
const BRONZE_HELM: Texture2D = preload("res://assets/icons/equipment/armour/bronze_helm.png")
const BRONZE_PLATE: Texture2D = preload("res://assets/icons/equipment/armour/bronze_platebody.png")
const IRON_HELM: Texture2D = preload("res://assets/icons/equipment/armour/iron_helm.png")
const IRON_PLATE: Texture2D = preload("res://assets/icons/equipment/armour/iron_platebody.png")
const STEEL_HELM: Texture2D = preload("res://assets/icons/equipment/armour/steel_helm.png")
const STEEL_PLATE: Texture2D = preload("res://assets/icons/equipment/armour/steel_platebody.png")
const MITHRIL_HELM: Texture2D = preload("res://assets/icons/equipment/armour/mithril_helm.png")
const MITHRIL_PLATE: Texture2D = preload("res://assets/icons/equipment/armour/mithril_platebody.png")
const ADAMANTITE_HELM: Texture2D = preload("res://assets/icons/equipment/armour/adamantite_helm.png")
const ADAMANTITE_PLATE: Texture2D = preload("res://assets/icons/equipment/armour/adamantite_platebody.png")
const TRAINING_PLATE: Texture2D = preload("res://assets/icons/equipment/armour/training_plate.png")
const SWIFT_HELM: Texture2D = preload("res://assets/icons/equipment/armour/swift_helm.png")
const SWIFT_BODY: Texture2D = preload("res://assets/icons/equipment/armour/swift_body.png")
const SWIFT_BOOTS: Texture2D = preload("res://assets/icons/equipment/armour/swift_boots.png")
const EMPTY_SLOT: Texture2D = preload("res://assets/icons/equipment/slots/empty_slot.png")
const COINS: Texture2D = preload("res://assets/icons/items/coins.png")
const BRONZE_PICKAXE: Texture2D = preload("res://assets/icons/items/bronze_pickaxe.png")
const IRON_PICKAXE: Texture2D = preload("res://assets/icons/items/iron_pickaxe.png")
const STEEL_PICKAXE: Texture2D = preload("res://assets/icons/items/steel_pickaxe.png")
const MITHRIL_PICKAXE: Texture2D = preload("res://assets/icons/items/mithril_pickaxe.png")
const BRONZE_AXE: Texture2D = preload("res://assets/icons/items/bronze_axe.png")
const IRON_AXE: Texture2D = preload("res://assets/icons/items/iron_axe.png")
const STEEL_AXE: Texture2D = preload("res://assets/icons/items/steel_axe.png")
const MITHRIL_AXE: Texture2D = preload("res://assets/icons/items/mithril_axe.png")
const KNIFE: Texture2D = preload("res://assets/icons/items/tools/knife.png")
const CHISEL: Texture2D = preload("res://assets/icons/items/tools/chisel.png")
const SEWING_NEEDLE: Texture2D = preload("res://assets/icons/items/tools/sewing_needle.png")
const THREAD: Texture2D = preload("res://assets/icons/items/tools/thread.png")
const TINDERBOX: Texture2D = preload("res://assets/icons/items/tools/tinderbox.png")
const HAMMER: Texture2D = preload("res://assets/icons/items/tools/hammer.png")
const PRAYER_POTION: Texture2D = preload("res://assets/icons/items/consumables/prayer_potion.png")
const FISHING_ROD: Texture2D = preload("res://assets/icons/items/tools/fishing_rod.png")
const LOBSTER_CAGE: Texture2D = preload("res://assets/icons/items/tools/lobster_cage.png")
const NORMAL_LOGS: Texture2D = preload("res://assets/icons/logs/normal_logs.png")
const OAK_LOGS: Texture2D = preload("res://assets/icons/logs/oak_logs.png")
const COPPER_ORE: Texture2D = preload("res://assets/icons/ore/copper_ore.png")
const TIN_ORE: Texture2D = preload("res://assets/icons/ore/tin_ore.png")
const IRON_ORE: Texture2D = preload("res://assets/icons/ore/iron_ore.png")
const COAL: Texture2D = preload("res://assets/icons/ore/coal.png")
const MITHRIL_ORE: Texture2D = preload("res://assets/icons/ore/mithril_ore.png")
const SILVER_ORE: Texture2D = preload("res://assets/icons/items/materials/silver_ore.png")
const CLAY: Texture2D = preload("res://assets/icons/items/materials/clay.png")
const ADAMANTITE_ORE: Texture2D = preload("res://assets/icons/items/materials/adamantite_ore.png")
const BRONZE_BAR: Texture2D = preload("res://assets/icons/bars/bronze_bar.png")
const IRON_BAR: Texture2D = preload("res://assets/icons/bars/iron_bar.png")
const MITHRIL_BAR: Texture2D = preload("res://assets/icons/bars/mithril_bar.png")
const STANDARD_SPELLBOOK: Texture2D = preload("res://assets/icons/equipment/spellbooks/standard_spellbook.png")

const EQUIPMENT_SLOTS: Dictionary = {
	"head": preload("res://assets/icons/equipment/slots/head.png"),
	"cape": preload("res://assets/icons/equipment/slots/cape.png"),
	"neck": preload("res://assets/icons/equipment/slots/neck.png"),
	"ring": preload("res://assets/icons/equipment/slots/ring.png"),
	"main_hand": preload("res://assets/icons/equipment/slots/main_hand.png"),
	"left_hand": preload("res://assets/icons/equipment/slots/left_hand.png"),
	"body": preload("res://assets/icons/equipment/slots/body.png"),
	"hands": preload("res://assets/icons/equipment/slots/hands.png"),
	"legs": preload("res://assets/icons/equipment/slots/legs.png"),
	"feet": preload("res://assets/icons/equipment/slots/feet.png"),
	"spellbook": preload("res://assets/icons/equipment/slots/spellbook.png"),
	"ammunition": preload("res://assets/icons/equipment/slots/ammunition.png"),
	"rune_pouch": preload("res://assets/icons/equipment/slots/rune_pouch.png"),
}

# Main HUD navigation icons.
const TAB_STYLES: Texture2D = preload("res://assets/icons/navigation/tab_styles.png")
const TAB_INVENTORY: Texture2D = preload("res://assets/icons/navigation/tab_inventory.png")
const TAB_SKILLS: Texture2D = preload("res://assets/icons/navigation/tab_skills.png")
const TAB_EQUIPMENT: Texture2D = preload("res://assets/icons/navigation/tab_equipment.png")
const TAB_MAGIC: Texture2D = preload("res://assets/icons/navigation/tab_magic.png")
const TAB_PRAYER: Texture2D = preload("res://assets/icons/navigation/tab_prayer.png")
const TAB_SETTINGS: Texture2D = preload("res://assets/icons/navigation/tab_settings.png")
const TAB_ACCOUNT: Texture2D = preload("res://assets/icons/navigation/tab_account.png")

const SPELL_ICONS: Dictionary = {
	"alchemy": preload("res://assets/icons/spells/alchemy.png"),
	"wind_bolt": preload("res://assets/icons/spells/wind_bolt.png"),
	"water_bolt": preload("res://assets/icons/spells/water_bolt.png"),
	"earth_bolt": preload("res://assets/icons/spells/earth_bolt.png"),
	"fire_bolt": preload("res://assets/icons/spells/fire_bolt.png"),
	"holy_bolt": preload("res://assets/icons/spells/holy_bolt.png"),
	"dark_bolt": preload("res://assets/icons/spells/dark_bolt.png"),
}

const SPELL_PLACEHOLDERS: Array = [
	{"book_id": "dark", "name": "Flux", "icon": preload("res://assets/icons/spells/flux.png")},
	{"book_id": "dark", "name": "Eclipse", "icon": preload("res://assets/icons/spells/eclipse.png")},
	{"book_id": "dark", "name": "Nightmare", "icon": preload("res://assets/icons/spells/nightmare.png")},
	{"book_id": "dark", "name": "Apocalypse", "icon": preload("res://assets/icons/spells/apocalypse.png")},
	{"book_id": "cleric", "name": "Mend", "icon": preload("res://assets/icons/spells/mend.png")},
	{"book_id": "cleric", "name": "Cleanse", "icon": preload("res://assets/icons/spells/cleanse.png")},
	{"book_id": "cleric", "name": "Sanctuary", "icon": preload("res://assets/icons/spells/sanctuary.png")},
	{"book_id": "cleric", "name": "Renew", "icon": preload("res://assets/icons/spells/renew.png")},
	{"book_id": "holy", "name": "Shine", "icon": preload("res://assets/icons/spells/shine.png")},
	{"book_id": "holy", "name": "Divine", "icon": preload("res://assets/icons/spells/divine.png")},
	{"book_id": "holy", "name": "Aura", "icon": preload("res://assets/icons/spells/aura.png")},
	{"book_id": "holy", "name": "Luce", "icon": preload("res://assets/icons/spells/luce.png")},
]

const PRAYER_ICONS: Dictionary = {
	"accuracy": preload("res://assets/icons/prayers/accuracy.png"),
	"strength": preload("res://assets/icons/prayers/strength.png"),
	"defence": preload("res://assets/icons/prayers/defence.png"),
	"evasion": preload("res://assets/icons/prayers/evasion.png"),
	"ranged_strength": preload("res://assets/icons/prayers/ranged_strength.png"),
	"magic_strength": preload("res://assets/icons/prayers/magic_strength.png"),
	"regeneration": preload("res://assets/icons/prayers/regeneration.png"),
	"protect_melee": preload("res://assets/icons/prayers/protect_melee.png"),
	"protect_ranged": preload("res://assets/icons/prayers/protect_ranged.png"),
	"protect_magic": preload("res://assets/icons/prayers/protect_magic.png"),
	"melee_mastery": preload("res://assets/icons/prayers/melee_mastery.png"),
	"ranged_mastery": preload("res://assets/icons/prayers/ranged_mastery.png"),
	"magic_mastery": preload("res://assets/icons/prayers/magic_mastery.png"),
	"mercy": preload("res://assets/icons/prayers/mercy.png"),
	"wrath": preload("res://assets/icons/prayers/wrath.png"),
}

const PRAYER_PLACEHOLDERS: Array = [
	{"name": "Wisdom", "icon": preload("res://assets/icons/prayers/wisdom.png")},
	{"name": "Protection", "icon": preload("res://assets/icons/prayers/protection.png")},
	{"name": "Vision", "icon": preload("res://assets/icons/prayers/vision.png")},
	{"name": "Energy", "icon": preload("res://assets/icons/prayers/energy.png")},
	{"name": "Holy Light", "icon": preload("res://assets/icons/prayers/holy_light.png")},
	{"name": "Melee Boost", "icon": preload("res://assets/icons/prayers/melee_boost.png")},
	{"name": "Strength Boost", "icon": preload("res://assets/icons/prayers/strength_boost.png")},
	{"name": "Wrath", "icon": preload("res://assets/icons/prayers/wrath.png")},
]

const WEAPONS: Dictionary = {
	"iron_sword": SWORD,
	"bronze_sword": BRONZE_SWORD,
	"steel_sword": STEEL_SWORD,
	"mithril_sword": MITHRIL_SWORD,
	"adamantite_sword": ADAMANTITE_SWORD,
	"bronze_dagger": BRONZE_DAGGER,
	"iron_dagger": IRON_DAGGER,
	"steel_dagger": STEEL_DAGGER,
	"mithril_dagger": MITHRIL_DAGGER,
	"adamantite_dagger": ADAMANTITE_DAGGER,
	"shortbow": BOW,
	"oak_shortbow": OAK_SHORTBOW,
	"willow_shortbow": WILLOW_SHORTBOW,
	"maple_shortbow": MAPLE_SHORTBOW,
	"yew_shortbow": YEW_SHORTBOW,
	"mace": MACE,
	"battle_axe": BATTLE_AXE,
	"apprentice_wand": WAND,
	"moonspun_wand": MOONSPUN_WAND,
	"mages_staff": STAFF,
	"enchanted_staff": ENCHANTED_STAFF,
	"stardew_staff": STARDEW_STAFF,
	"spear": SPEAR,
	"halberd": HALBERD,
	"one_handed_crossbow": CROSSBOW,
}

const ITEMS: Dictionary = {
	"iron_dirk": preload("res://assets/icons/equipment/weapons/iron_dirk.png"),
	"iron_sword": SWORD,
	"bronze_sword": BRONZE_SWORD,
	"steel_sword": STEEL_SWORD,
	"mithril_sword": MITHRIL_SWORD,
	"adamantite_sword": ADAMANTITE_SWORD,
	"bronze_dagger": BRONZE_DAGGER,
	"iron_dagger": IRON_DAGGER,
	"steel_dagger": STEEL_DAGGER,
	"mithril_dagger": MITHRIL_DAGGER,
	"adamantite_dagger": ADAMANTITE_DAGGER,
	"shortbow": BOW,
	"oak_shortbow": OAK_SHORTBOW,
	"willow_shortbow": WILLOW_SHORTBOW,
	"maple_shortbow": MAPLE_SHORTBOW,
	"yew_shortbow": YEW_SHORTBOW,
	"mace": MACE,
	"battle_axe": BATTLE_AXE,
	"apprentice_wand": WAND,
	"moonspun_wand": MOONSPUN_WAND,
	"mages_staff": STAFF,
	"enchanted_staff": ENCHANTED_STAFF,
	"stardew_staff": STARDEW_STAFF,
	"spear": SPEAR,
	"halberd": HALBERD,
	"one_handed_crossbow": CROSSBOW,
	"air_rune": preload("res://assets/icons/runes/air_rune.png"),
	"water_rune": preload("res://assets/icons/runes/water_rune.png"),
	"earth_rune": preload("res://assets/icons/runes/earth_rune.png"),
	"fire_rune": preload("res://assets/icons/runes/fire_rune.png"),
	"holy_rune": preload("res://assets/icons/runes/holy_rune.png"),
	"shadow_rune": preload("res://assets/icons/runes/shadow_rune.png"),
	"focus_rune": preload("res://assets/icons/runes/focus_rune.png"),
	"wrath_rune": preload("res://assets/icons/runes/wrath_rune.png"),
	"hex_rune": preload("res://assets/icons/runes/hex_rune.png"),
	"nature_rune": preload("res://assets/icons/runes/nature_rune.png"),
	"aether_rune": preload("res://assets/icons/runes/aether_rune.png"),
	"spirit_rune": preload("res://assets/icons/runes/spirit_rune.png"),
	"vital_rune": preload("res://assets/icons/runes/vital_rune.png"),
	"runestone": preload("res://assets/icons/runes/runestone.png"),
	"bronze_arrow": preload("res://assets/icons/ranged/arrows/bronze_arrow.png"),
	"iron_arrow": preload("res://assets/icons/ranged/arrows/iron_arrow.png"),
	"steel_arrow": preload("res://assets/icons/ranged/arrows/steel_arrow.png"),
	"mithril_arrow": preload("res://assets/icons/ranged/arrows/mithril_arrow.png"),
	"adamantite_arrow": preload("res://assets/icons/ranged/arrows/adamantite_arrow.png"),
	"bronze_bolt": preload("res://assets/icons/ranged/bolts/bronze_bolt.png"),
	"iron_bolt": preload("res://assets/icons/ranged/bolts/iron_bolt.png"),
	"steel_bolt": preload("res://assets/icons/ranged/bolts/steel_bolt.png"),
	"mithril_bolt": preload("res://assets/icons/ranged/bolts/mithril_bolt.png"),
	"adamantite_bolt": preload("res://assets/icons/ranged/bolts/adamantite_bolt.png"),
	"leather": preload("res://assets/icons/items/materials/leather.png"),
	"bones": preload("res://assets/icons/items/materials/bones.png"),
	"arrow_shafts": preload("res://assets/icons/items/fletching/arrow_shafts.png"),
	"feathers": preload("res://assets/icons/items/fletching/feathers.png"),
	"iron_arrow_tips": preload("res://assets/icons/items/fletching/iron_arrow_tips.png"),
	"bronze_arrow_tips": preload("res://assets/icons/items/fletching/bronze_arrow_tips.png"),
	"steel_arrow_tips": preload("res://assets/icons/items/fletching/steel_arrow_tips.png"),
	"mithril_arrow_tips": preload("res://assets/icons/items/fletching/mithril_arrow_tips.png"),
	"adamantite_arrow_tips": preload("res://assets/icons/items/fletching/adamantite_arrow_tips.png"),
	"bowstring": preload("res://assets/icons/items/fletching/bowstring.png"),
	"unstrung_shortbow": preload("res://assets/icons/items/fletching/unstrung_shortbow.png"),
	"unstrung_oak_shortbow": preload("res://assets/icons/items/fletching/unstrung_oak_shortbow.png"),
	"unstrung_willow_shortbow": preload("res://assets/icons/items/fletching/unstrung_willow_shortbow.png"),
	"unstrung_maple_shortbow": preload("res://assets/icons/items/fletching/unstrung_maple_shortbow.png"),
	"unstrung_yew_shortbow": preload("res://assets/icons/items/fletching/unstrung_yew_shortbow.png"),
	"hide_buckler": preload("res://assets/icons/items/hide_buckler.png"),
	"silver_focus": preload("res://assets/icons/items/silver_focus.png"),
	"emberhorn_carrot": preload("res://assets/icons/items/ingredients/emberhorn_carrot.png"),
	"frostveil_cabbage": preload("res://assets/icons/items/ingredients/frostveil_cabbage.png"),
	"lantern_squash": preload("res://assets/icons/items/ingredients/lantern_squash.png"),
	"dawncrisp_apple": preload("res://assets/icons/items/ingredients/dawncrisp_apple.png"),
	"moondrop_pear": preload("res://assets/icons/items/ingredients/moondrop_pear.png"),
	"duskplum": preload("res://assets/icons/items/ingredients/duskplum.png"),
	"raw_chicken": preload("res://assets/icons/items/raw_chicken.png"),
	"raw_beef": preload("res://assets/icons/items/raw_beef.png"),
	"raw_minnow": preload("res://assets/icons/items/fish/raw_minnow.png"),
	"cooked_minnow": preload("res://assets/icons/items/fish/cooked_minnow.png"),
	"raw_trout": preload("res://assets/icons/items/fish/raw_trout.png"),
	"cooked_trout": preload("res://assets/icons/items/fish/cooked_trout.png"),
	"raw_salmon": preload("res://assets/icons/items/fish/raw_salmon.png"),
	"cooked_salmon": preload("res://assets/icons/items/fish/cooked_salmon.png"),
	"raw_tuna": preload("res://assets/icons/items/fish/raw_tuna.png"),
	"cooked_tuna": preload("res://assets/icons/items/fish/cooked_tuna.png"),
	"raw_lobster": preload("res://assets/icons/items/fish/raw_lobster.png"),
	"cooked_lobster": preload("res://assets/icons/items/fish/cooked_lobster.png"),
	"burnt_fish": preload("res://assets/icons/items/fish/burnt_fish.png"),
	"coins": COINS,
	"bronze_pickaxe": BRONZE_PICKAXE,
	"iron_pickaxe": IRON_PICKAXE,
	"steel_pickaxe": STEEL_PICKAXE,
	"mithril_pickaxe": MITHRIL_PICKAXE,
	"bronze_axe": BRONZE_AXE,
	"iron_axe": IRON_AXE,
	"steel_axe": STEEL_AXE,
	"mithril_axe": MITHRIL_AXE,
	"knife": KNIFE,
	"chisel": CHISEL,
	"sewing_needle": SEWING_NEEDLE,
	"thread": THREAD,
	"tinderbox": TINDERBOX,
	"hammer": HAMMER,
	"ring_mould": preload("res://assets/icons/items/tools/ring_mould.png"),
	"amulet_mould": preload("res://assets/icons/items/tools/amulet_mould.png"),
	"prayer_potion": PRAYER_POTION,
	"melee_potion": preload("res://assets/icons/items/consumables/melee_potion.png"),
	"greater_melee_potion": preload("res://assets/icons/items/consumables/greater_melee_potion.png"),
	"ranging_potion": preload("res://assets/icons/items/consumables/ranging_potion.png"),
	"greater_ranging_potion": preload("res://assets/icons/items/consumables/greater_ranging_potion.png"),
	"magic_potion": preload("res://assets/icons/items/consumables/magic_potion.png"),
	"greater_magic_potion": preload("res://assets/icons/items/consumables/greater_magic_potion.png"),
	"mending_draught": preload("res://assets/icons/items/consumables/mending_draught.png"),
	"surefoot_tonic": preload("res://assets/icons/items/consumables/surefoot_tonic.png"),
	"gatherers_tonic": preload("res://assets/icons/items/consumables/gatherers_tonic.png"),
	"fishing_rod": FISHING_ROD,
	"lobster_cage": LOBSTER_CAGE,
	"vial_of_water": preload("res://assets/icons/items/consumables/vial_of_water.png"),
	"flax": preload("res://assets/icons/items/materials/flax.png"),
	"glowcap": preload("res://assets/icons/items/materials/mushrooms/glowcap.png"),
	"emberel": preload("res://assets/icons/items/materials/mushrooms/emberel.png"),
	"ghostink": preload("res://assets/icons/items/materials/mushrooms/ghostink.png"),
	"miremane": preload("res://assets/icons/items/materials/mushrooms/miremane.png"),
	"ironstalk": preload("res://assets/icons/items/materials/mushrooms/ironstalk.png"),
	"dreamveil": preload("res://assets/icons/items/materials/mushrooms/dreamveil.png"),
	"black_trumpet": preload("res://assets/icons/items/materials/mushrooms/black_trumpet.png"),
	"dawnpetal": preload("res://assets/icons/items/materials/herbs/dawnpetal.png"),
	"nightbloom": preload("res://assets/icons/items/materials/herbs/nightbloom.png"),
	"ashmint": preload("res://assets/icons/items/materials/herbs/ashmint.png"),
	"fire_pepper": preload("res://assets/icons/items/materials/spices/fire_pepper.png"),
	"cinnabark": preload("res://assets/icons/items/materials/spices/cinnabark.png"),
	"star_anise": preload("res://assets/icons/items/materials/spices/star_anise.png"),
	"golden_saffron": preload("res://assets/icons/items/materials/spices/golden_saffron.png"),
	"swiftleaf": preload("res://assets/icons/items/materials/herbs/swiftleaf.png"),
	"bloodfern": preload("res://assets/icons/items/materials/herbs/bloodfern.png"),
	"silverthorn": preload("res://assets/icons/items/materials/herbs/silverthorn.png"),
	"stormsage": preload("res://assets/icons/items/materials/herbs/stormsage.png"),
	"witchbloom": preload("res://assets/icons/items/materials/herbs/witchbloom.png"),
	"starwort": preload("res://assets/icons/items/materials/herbs/starwort.png"),
	"whisperweed": preload("res://assets/icons/items/materials/herbs/whisperweed.png"),
	"sacred_dust": preload("res://assets/icons/items/ingredients/sacred_dust.png"),
	"fish_oil": preload("res://assets/icons/items/ingredients/fish_oil.png"),
	"pine_resin": preload("res://assets/icons/items/ingredients/pine_resin.png"),
	"pearlscale": preload("res://assets/icons/items/ingredients/pearlscale.png"),
	"hollow_marrow": preload("res://assets/icons/items/ingredients/hollow_marrow.png"),
	"minor_healing_potion": preload("res://assets/icons/items/consumables/minor_healing_potion.png"),
	"murky_brew": preload("res://assets/icons/items/consumables/murky_brew.png"),
	"normal_logs": NORMAL_LOGS,
	"oak_logs": OAK_LOGS,
	"willow_logs": preload("res://assets/icons/logs/willow_logs.png"),
	"maple_logs": preload("res://assets/icons/logs/maple_logs.png"),
	"yew_logs": preload("res://assets/icons/logs/yew_logs.png"),
	"copper_ore": COPPER_ORE,
	"gold_ore": preload("res://assets/icons/items/materials/gold_ore.png"),
	"uncut_sapphire": preload("res://assets/icons/items/materials/uncut_sapphire.png"),
	"sapphire": preload("res://assets/icons/items/materials/sapphire.png"),
	"uncut_emerald": preload("res://assets/icons/items/materials/uncut_emerald.png"),
	"emerald": preload("res://assets/icons/items/materials/emerald.png"),
	"uncut_ruby": preload("res://assets/icons/items/materials/uncut_ruby.png"),
	"ruby": preload("res://assets/icons/items/materials/ruby.png"),
	"uncut_diamond": preload("res://assets/icons/items/materials/uncut_diamond.png"),
	"diamond": preload("res://assets/icons/items/materials/diamond.png"),
	"uncut_opal": preload("res://assets/icons/items/materials/uncut_opal.png"),
	"opal": preload("res://assets/icons/items/materials/opal.png"),
	"uncut_topaz": preload("res://assets/icons/items/materials/uncut_topaz.png"),
	"topaz": preload("res://assets/icons/items/materials/topaz.png"),
	"uncut_aquamarine": preload("res://assets/icons/items/materials/uncut_aquamarine.png"),
	"aquamarine": preload("res://assets/icons/items/materials/aquamarine.png"),
	"uncut_amethyst": preload("res://assets/icons/items/materials/uncut_amethyst.png"),
	"amethyst": preload("res://assets/icons/items/materials/amethyst.png"),
	"uncut_onyx": preload("res://assets/icons/items/materials/uncut_onyx.png"),
	"onyx": preload("res://assets/icons/items/materials/onyx.png"),
	"tin_ore": TIN_ORE,
	"iron_ore": IRON_ORE,
	"coal": COAL,
	"mithril_ore": MITHRIL_ORE,
	"silver_ore": SILVER_ORE,
	"clay": CLAY,
	"adamantite_ore": ADAMANTITE_ORE,
	"bronze_bar": BRONZE_BAR,
	"iron_bar": IRON_BAR,
	"mithril_bar": MITHRIL_BAR,
	"gold_bar": preload("res://assets/icons/items/materials/gold_bar.png"),
	"silver_bar": preload("res://assets/icons/bars/silver_bar.png"),
	"steel_bar": preload("res://assets/icons/items/materials/steel_bar.png"),
	"adamantite_bar": preload("res://assets/icons/items/materials/adamantite_bar.png"),
	"training_helm": TRAINING_HELM,
	"bronze_helm": BRONZE_HELM,
	"bronze_platebody": BRONZE_PLATE,
	"bronze_shield": preload("res://assets/icons/equipment/armour/bronze_shield.png"), "bronze_legs": preload("res://assets/icons/equipment/armour/bronze_legs.png"), "bronze_gloves": preload("res://assets/icons/equipment/armour/bronze_gloves.png"), "bronze_boots": preload("res://assets/icons/equipment/armour/bronze_boots.png"),
	"iron_helm": IRON_HELM,
	"iron_platebody": IRON_PLATE,
	"iron_shield": preload("res://assets/icons/equipment/armour/iron_shield.png"), "iron_legs": preload("res://assets/icons/equipment/armour/iron_legs.png"), "iron_gloves": preload("res://assets/icons/equipment/armour/iron_gloves.png"), "iron_boots": preload("res://assets/icons/equipment/armour/iron_boots.png"),
	"steel_helm": STEEL_HELM,
	"steel_platebody": STEEL_PLATE,
	"steel_shield": preload("res://assets/icons/equipment/armour/steel_shield.png"), "steel_legs": preload("res://assets/icons/equipment/armour/steel_legs.png"), "steel_gloves": preload("res://assets/icons/equipment/armour/steel_gloves.png"), "steel_boots": preload("res://assets/icons/equipment/armour/steel_boots.png"),
	"mithril_helm": MITHRIL_HELM,
	"mithril_platebody": MITHRIL_PLATE,
	"mithril_shield": preload("res://assets/icons/equipment/armour/mithril_shield.png"), "mithril_legs": preload("res://assets/icons/equipment/armour/mithril_legs.png"), "mithril_gloves": preload("res://assets/icons/equipment/armour/mithril_gloves.png"), "mithril_boots": preload("res://assets/icons/equipment/armour/mithril_boots.png"),
	"adamantite_helm": ADAMANTITE_HELM,
	"adamantite_platebody": ADAMANTITE_PLATE,
	"adamantite_shield": preload("res://assets/icons/equipment/armour/adamantite_shield.png"), "adamantite_legs": preload("res://assets/icons/equipment/armour/adamantite_legs.png"), "adamantite_gloves": preload("res://assets/icons/equipment/armour/adamantite_gloves.png"), "adamantite_boots": preload("res://assets/icons/equipment/armour/adamantite_boots.png"),
	"training_plate": TRAINING_PLATE,
	"swift_helm": SWIFT_HELM,
	"swift_body": SWIFT_BODY,
	"swift_boots": SWIFT_BOOTS,
	"apprentice_hood": preload("res://assets/icons/equipment/armour/apprentice_hood.png"), "apprentice_robe_top": preload("res://assets/icons/equipment/armour/apprentice_robe_top.png"), "apprentice_gloves": preload("res://assets/icons/equipment/armour/apprentice_gloves.png"), "apprentice_bottoms": preload("res://assets/icons/equipment/armour/apprentice_bottoms.png"), "apprentice_boots": preload("res://assets/icons/equipment/armour/apprentice_boots.png"),
	"mages_hood": preload("res://assets/icons/equipment/armour/mages_hood.png"), "mages_robe_top": preload("res://assets/icons/equipment/armour/mages_robe_top.png"), "mages_gloves": preload("res://assets/icons/equipment/armour/mages_gloves.png"), "mages_bottoms": preload("res://assets/icons/equipment/armour/mages_bottoms.png"), "mages_boots": preload("res://assets/icons/equipment/armour/mages_boots.png"),
	"moonspun_hood": preload("res://assets/icons/equipment/armour/moonspun_hood.png"), "moonspun_robe_top": preload("res://assets/icons/equipment/armour/moonspun_robe_top.png"), "moonspun_gloves": preload("res://assets/icons/equipment/armour/moonspun_gloves.png"), "moonspun_bottoms": preload("res://assets/icons/equipment/armour/moonspun_bottoms.png"), "moonspun_boots": preload("res://assets/icons/equipment/armour/moonspun_boots.png"),
	"enchanted_hood": preload("res://assets/icons/equipment/armour/enchanted_hood.png"), "enchanted_robe_top": preload("res://assets/icons/equipment/armour/enchanted_robe_top.png"), "enchanted_gloves": preload("res://assets/icons/equipment/armour/enchanted_gloves.png"), "enchanted_bottoms": preload("res://assets/icons/equipment/armour/enchanted_bottoms.png"), "enchanted_boots": preload("res://assets/icons/equipment/armour/enchanted_boots.png"),
	"stardew_hood": preload("res://assets/icons/equipment/armour/stardew_hood.png"), "stardew_robe_top": preload("res://assets/icons/equipment/armour/stardew_robe_top.png"), "stardew_gloves": preload("res://assets/icons/equipment/armour/stardew_gloves.png"), "stardew_bottoms": preload("res://assets/icons/equipment/armour/stardew_bottoms.png"), "stardew_boots": preload("res://assets/icons/equipment/armour/stardew_boots.png"),
	"novice_ranger_hood": preload("res://assets/icons/equipment/armour/novice_ranger_hood.png"), "novice_ranger_body": preload("res://assets/icons/equipment/armour/novice_ranger_body.png"), "novice_ranger_gloves": preload("res://assets/icons/equipment/armour/novice_ranger_gloves.png"), "novice_ranger_legs": preload("res://assets/icons/equipment/armour/novice_ranger_legs.png"), "novice_ranger_boots": preload("res://assets/icons/equipment/armour/novice_ranger_boots.png"),
	"scout_hood": preload("res://assets/icons/equipment/armour/scout_hood.png"), "scout_body": preload("res://assets/icons/equipment/armour/scout_body.png"), "scout_gloves": preload("res://assets/icons/equipment/armour/scout_gloves.png"), "scout_legs": preload("res://assets/icons/equipment/armour/scout_legs.png"), "scout_boots": preload("res://assets/icons/equipment/armour/scout_boots.png"),
	"tracker_hood": preload("res://assets/icons/equipment/armour/tracker_hood.png"), "tracker_body": preload("res://assets/icons/equipment/armour/tracker_body.png"), "tracker_gloves": preload("res://assets/icons/equipment/armour/tracker_gloves.png"), "tracker_legs": preload("res://assets/icons/equipment/armour/tracker_legs.png"), "tracker_boots": preload("res://assets/icons/equipment/armour/tracker_boots.png"),
	"hunter_hood": preload("res://assets/icons/equipment/armour/hunter_hood.png"), "hunter_body": preload("res://assets/icons/equipment/armour/hunter_body.png"), "hunter_gloves": preload("res://assets/icons/equipment/armour/hunter_gloves.png"), "hunter_legs": preload("res://assets/icons/equipment/armour/hunter_legs.png"), "hunter_boots": preload("res://assets/icons/equipment/armour/hunter_boots.png"),
	"marksman_hood": preload("res://assets/icons/equipment/armour/marksman_hood.png"), "marksman_body": preload("res://assets/icons/equipment/armour/marksman_body.png"), "marksman_gloves": preload("res://assets/icons/equipment/armour/marksman_gloves.png"), "marksman_legs": preload("res://assets/icons/equipment/armour/marksman_legs.png"), "marksman_boots": preload("res://assets/icons/equipment/armour/marksman_boots.png"),
	"vanguard_cape": preload("res://assets/icons/equipment/capes/vanguard_cape.png"),
	"wayfarer_cape": preload("res://assets/icons/equipment/capes/wayfarer_cape.png"),
	"arcanist_cape": preload("res://assets/icons/equipment/capes/arcanist_cape.png"),
	"ruby_amulet": preload("res://assets/icons/equipment/amulets/ruby_amulet.png"),
	"emerald_amulet": preload("res://assets/icons/equipment/amulets/emerald_amulet.png"),
	"sapphire_amulet": preload("res://assets/icons/equipment/amulets/sapphire_amulet.png"),
	"amulet_of_fury": preload("res://assets/icons/equipment/amulets/amulet_of_fury.png"),
	"diamond_amulet": preload("res://assets/icons/equipment/amulets/diamond_amulet.png"),
	"standard_spellbook": STANDARD_SPELLBOOK,
	"skin_bible": preload("res://assets/icons/equipment/spellbooks/skin_bible.png"),
	"holy_book": preload("res://assets/icons/equipment/spellbooks/holy_book.png"),
	"clerics_tome": preload("res://assets/icons/equipment/spellbooks/clerics_tome.png"),
	"ruby_ring": preload("res://assets/icons/equipment/rings/ruby_ring.png"),
	"emerald_ring": preload("res://assets/icons/equipment/rings/emerald_ring.png"),
	"sapphire_ring": preload("res://assets/icons/equipment/rings/sapphire_ring.png"),
	"diamond_ring": preload("res://assets/icons/equipment/rings/diamond_ring.png"),
	"ring_of_might": preload("res://assets/icons/equipment/rings/ring_of_might.png"),
	"ring_of_marksmanship": preload("res://assets/icons/equipment/rings/ring_of_marksmanship.png"),
	"ring_of_sorcery": preload("res://assets/icons/equipment/rings/ring_of_sorcery.png"),
	"tyrants_ring": preload("res://assets/icons/equipment/rings/tyrants_ring.png"),
	"ranged_tyrants_ring": preload("res://assets/icons/equipment/rings/ranged_tyrants_ring.png"),
	"mage_tyrants_ring": preload("res://assets/icons/equipment/rings/mage_tyrants_ring.png"),
}

const SKILLS: Dictionary = {
	"Attack": preload("res://assets/icons/skills/attack.png"),
	"Strength": preload("res://assets/icons/skills/strength.png"),
	"Defence": preload("res://assets/icons/skills/defence.png"),
	"Range": preload("res://assets/icons/skills/range.png"),
	"Magic": preload("res://assets/icons/skills/magic.png"),
	"Prayer": preload("res://assets/icons/skills/prayer.png"),
	"Vitality": preload("res://assets/icons/skills/vitality.png"),
	"Agility": preload("res://assets/icons/skills/agility.png"),
	"Mining": preload("res://assets/icons/skills/mining.png"),
	"Smithing": preload("res://assets/icons/skills/smithing.png"),
	"Crafting": preload("res://assets/icons/skills/crafting.png"),
	"Woodcutting": preload("res://assets/icons/skills/woodcutting.png"),
	"Runecrafting": preload("res://assets/icons/skills/runecrafting.png"),
	"Herblore": preload("res://assets/icons/skills/herblore.png"),
	"Fletching": preload("res://assets/icons/skills/fletching.png"),
	"Fishing": preload("res://assets/icons/skills/fishing.png"),
	"Cooking": preload("res://assets/icons/skills/cooking.png"),
	"Farming": preload("res://assets/icons/skills/farming.png"),
	"Thieving": preload("res://assets/icons/skills/thieving.png"),
	"Construction": preload("res://assets/icons/skills/construction.png"),
	"Firemaking": preload("res://assets/icons/skills/firemaking.png"),
	"Hunter": preload("res://assets/icons/skills/hunter.png"),
	"Slayer": preload("res://assets/icons/skills/slayer.png"),
}
