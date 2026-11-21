class_name BankWindow
extends Node

signal withdrawal_requested(bank_slot: int, quantity: int)
signal item_context_requested(event: InputEvent, bank_slot: int, quantity: int)
signal deposit_all_requested(equipment: bool)
signal expansion_requested
signal supply_requested(drop_id: String)

const INVENTORY_SLOT_SCRIPT: Script = preload("res://scripts/inventory_slot.gd")

# Tabs are presentation only. Each filtered slot still requests its original server drop.
const SUPPLY_FILTERS: Dictionary = {
	"test_ores_chest": {"Ores": ["*_ore", "coal", "clay"], "Bars": ["*_bar"], "Gems": ["uncut_*"]},
	"test_food_chest": {
		"Raw Fish": ["raw_minnow", "raw_trout", "raw_salmon", "raw_tuna", "raw_lobster"],
		"Cooked Fish": ["cooked_minnow", "cooked_trout", "cooked_salmon", "cooked_tuna", "cooked_lobster"],
		"Other Ingredients": ["*"],
	},
	"test_crafting_chest": {"Jewellery": ["*_ring", "ring_of_*", "*amulet*"], "Gems": ["*"]},
	"test_fletching_chest": {"Arrow Tips": ["*_arrow_tips"], "Components": ["*"]},
	"test_tools_chest": {
		"Mining": ["*_pickaxe"], "Woodcutting": ["*_axe"], "Fishing": ["fishing_rod", "lobster_cage"],
		"Materials": ["thread", "flax", "leather"], "Tools": ["*"],
	},
	"test_potions_chest": {
		"Combat": ["*melee_potion", "*ranging_potion", "*magic_potion"],
		"Recovery": ["prayer_potion", "minor_healing_potion", "mending_draught"], "Other": ["*"],
	},
	"test_boss_rewards_chest": {"Tyrant Rings": ["*tyrants_ring"], "Rings": ["ring_of_*"], "Coins": ["coins"]},
}
const COMBAT_CHESTS := ["test_melee_chest", "test_ranged_chest", "test_magic_chest"]

var _hud: PanelContainer
var _title: Label
var _hint: Label
var _summary: Label
var _expand_button: Button
var _deposit_buttons: HBoxContainer
var _grid: GridContainer
var _item_icons: Dictionary
var _empty_slot_icon: Texture2D
var _supply_tabs: TabBar
var _armour_slots: Dictionary
var _test_supply_signature: String = ""


func configure(
		hud: PanelContainer,
		title: Label,
		hint: Label,
		summary: Label,
		expand_button: Button,
		grid: GridContainer,
		item_icons: Dictionary,
		empty_slot_icon: Texture2D,
		armour_slots: Dictionary,
) -> void:
	_hud = hud
	_title = title
	_hint = hint
	_summary = summary
	_expand_button = expand_button
	_grid = grid
	_item_icons = item_icons
	_empty_slot_icon = empty_slot_icon
	_armour_slots = armour_slots
	_supply_tabs = TabBar.new()
	_supply_tabs.visible = false
	_supply_tabs.clip_tabs = true
	_expand_button.get_parent().add_child(_supply_tabs)
	_expand_button.get_parent().move_child(_supply_tabs, _expand_button.get_index())
	_supply_tabs.tab_changed.connect(_filter_supply_grid)
	_deposit_buttons = HBoxContainer.new()
	_expand_button.get_parent().add_child(_deposit_buttons)
	_expand_button.get_parent().move_child(_deposit_buttons, _expand_button.get_index())
	for equipment: bool in [false, true]:
		var button := Button.new()
		button.text = "Deposit equipment" if equipment else "Deposit inventory"
		button.tooltip_text = "Bank all worn items, rings, ammunition and runes." if equipment else "Bank every item in your inventory."
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(deposit_all_requested.emit.bind(equipment))
		_deposit_buttons.add_child(button)
	if not _expand_button.pressed.is_connected(_on_expansion_pressed):
		_expand_button.pressed.connect(_on_expansion_pressed)


func show_personal(
		items: Array,
		capacity: int,
		next_expansion_cost: int,
		inventory_coin_quantity: int,
) -> void:
	_supply_tabs.hide()
	_title.text = "Personal Bank"
	_hint.text = "Click an inventory item to deposit one • click a bank item to withdraw one"
	_hud.visible = true
	_expand_button.visible = true
	_deposit_buttons.visible = true
	_test_supply_signature = ""
	render_personal(items, capacity, next_expansion_cost, inventory_coin_quantity)


func show_test_supply(chest_id: String, chest_name: String, supplies: Array[Dictionary], force: bool = false) -> void:
	_title.text = chest_name
	_hint.text = "Click a supply to take its stack"
	_hud.visible = true
	_expand_button.visible = false
	_deposit_buttons.visible = false
	var signature := "%s:%s" % [chest_id, JSON.stringify(supplies)]
	if not force and signature == _test_supply_signature:
		return
	var selected := "All"
	if not force and _test_supply_signature.begins_with(chest_id + ":") and _supply_tabs.current_tab >= 0:
		selected = _supply_tabs.get_tab_title(_supply_tabs.current_tab)
	_test_supply_signature = signature
	_clear_grid()
	var categories: Array[String] = []
	for supply: Dictionary in supplies:
		var category := _supply_category(chest_id, str(supply.get("item_id", "")))
		if category not in categories:
			categories.append(category)
		var slot := _create_supply_slot(supply)
		slot.set_meta("category", category)
		_grid.add_child(slot)
	categories.sort()
	_supply_tabs.set_block_signals(true)
	_supply_tabs.clear_tabs()
	_supply_tabs.add_tab("All")
	for category: String in categories:
		_supply_tabs.add_tab(category)
	_supply_tabs.current_tab = categories.find(selected) + 1
	_supply_tabs.visible = categories.size() > 1
	_supply_tabs.set_block_signals(false)
	_filter_supply_grid(_supply_tabs.current_tab, force or selected != _supply_tabs.get_tab_title(_supply_tabs.current_tab))


func _supply_category(chest_id: String, item_id: String) -> String:
	if chest_id in COMBAT_CHESTS:
		if IconCatalog.WEAPONS.has(item_id) or item_id == "iron_dirk":
			return "Weapons"
		match str(_armour_slots.get(item_id, "")):
			"neck": return "Amulets"
			"cape": return "Capes"
			"left_hand": return "Offhands"
			"head", "body", "hands", "legs", "feet": return "Armour"
		if item_id.ends_with("_rune") or item_id == "runestone":
			return "Runes"
		if item_id.ends_with("_bolt") or item_id.ends_with("_arrow"):
			return "Ammo"
		if item_id in ["standard_spellbook", "skin_bible", "holy_book", "clerics_tome"]:
			return "Spellbooks"
	var filters: Dictionary = SUPPLY_FILTERS.get(chest_id, {})
	for category: String in filters:
		for pattern: String in filters[category]:
			if item_id.match(pattern):
				return category
	return "Other"


func _filter_supply_grid(tab: int, reset_scroll: bool = true) -> void:
	var category := _supply_tabs.get_tab_title(tab)
	var count := 0
	for slot: Control in _grid.get_children():
		slot.visible = tab == 0 or slot.get_meta("category") == category
		if slot.visible:
			count += 1
	_summary.text = "%d supplies" % count if count != 1 else "1 supply"
	var scroll := _grid.get_parent() as ScrollContainer
	if reset_scroll and scroll != null:
		scroll.scroll_vertical = 0


func render_personal(
		items: Array,
		capacity: int,
		next_expansion_cost: int,
		inventory_coin_quantity: int,
) -> void:
	if _grid == null:
		return
	_clear_grid()
	var items_by_slot: Dictionary = {}
	var bank_coin_quantity: int = 0
	for payload: Variant in items:
		if typeof(payload) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = payload
		var item_id: String = str(item.get("item_id", ""))
		if item_id == "coins":
			bank_coin_quantity += int(item.get("quantity", 0))
		var slot: int = int(item.get("slot", -1))
		if slot >= 0 and slot < capacity:
			items_by_slot[slot] = item
	_summary.text = "%d/%d slots used" % [items_by_slot.size(), capacity]
	_update_expansion_button(
		next_expansion_cost,
		inventory_coin_quantity + bank_coin_quantity,
	)
	for slot: int in range(capacity):
		_grid.add_child(_create_slot(slot, items_by_slot.get(slot, {}) as Dictionary))


func _clear_grid() -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()


func _update_expansion_button(next_expansion_cost: int, available_coins: int) -> void:
	if next_expansion_cost <= 0:
		_expand_button.text = "Maximum bank capacity reached"
		_expand_button.disabled = true
		return
	_expand_button.text = "Buy +50 bank slots • %d coins" % next_expansion_cost
	_expand_button.disabled = available_coins < next_expansion_cost


func _create_slot(slot: int, item: Dictionary) -> Button:
	var slot_button: Variant = INVENTORY_SLOT_SCRIPT.new()
	_style_chest_slot(slot_button)
	slot_button.focus_mode = Control.FOCUS_NONE
	slot_button.text = ""
	if item.is_empty():
		slot_button.configure(slot, false, true)
		slot_button.icon = _empty_slot_icon
		slot_button.expand_icon = true
		slot_button.disabled = true
		slot_button.modulate = Color(0.6, 0.64, 0.68)
		return slot_button
	var item_id: String = str(item.get("item_id", ""))
	var quantity: int = int(item.get("quantity", 1))
	var reinforcement: int = int(item.get("reinforcement", 0))
	slot_button.configure(slot, true, true)
	slot_button.icon = _item_icons.get(item_id, _empty_slot_icon) as Texture2D
	slot_button.expand_icon = true
	slot_button.set_stack_quantity(quantity)
	slot_button.set_reinforcement(reinforcement)
	slot_button.tooltip_text = "%s%s ×%d • left-click: take 1 • right-click: options" % [
		IconCatalog.item_display_name(item_id),
		" +%d" % reinforcement if reinforcement > 0 else "",
		quantity,
	]
	slot_button.pressed.connect(_on_slot_pressed.bind(slot))
	slot_button.gui_input.connect(_on_slot_input.bind(slot, quantity))
	return slot_button


func _create_supply_slot(supply: Dictionary) -> Button:
	var drop_id: String = str(supply.get("drop_id", ""))
	var item_id: String = str(supply.get("item_id", ""))
	var quantity: int = int(supply.get("quantity", 1))
	var slot_button: Variant = INVENTORY_SLOT_SCRIPT.new()
	_style_chest_slot(slot_button)
	slot_button.focus_mode = Control.FOCUS_NONE
	slot_button.text = ""
	slot_button.configure(0, true, true)
	slot_button.icon = _item_icons.get(item_id, _empty_slot_icon) as Texture2D
	slot_button.expand_icon = true
	slot_button.set_stack_quantity(quantity)
	slot_button.tooltip_text = "%s ×%d • click to take the stack" % [IconCatalog.item_display_name(item_id), quantity]
	slot_button.pressed.connect(_on_supply_pressed.bind(drop_id))
	return slot_button


func _style_chest_slot(slot_button: Button) -> void:
	slot_button.custom_minimum_size = Vector2(72, 64)
	slot_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var empty := StyleBoxEmpty.new()
	for state: String in ["normal", "focus", "disabled"]:
		slot_button.add_theme_stylebox_override(state, empty)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.72, 0.73, 0.90, 0.38)
	hover.border_color = Color(0.55, 0.52, 0.82, 0.85)
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(8)
	slot_button.add_theme_stylebox_override("hover", hover)
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.62, 0.64, 0.86, 0.55)
	slot_button.add_theme_stylebox_override("pressed", pressed)
	slot_button.add_theme_stylebox_override("hover_pressed", pressed)


func _on_slot_pressed(bank_slot: int) -> void:
	withdrawal_requested.emit(bank_slot, 1)


func _on_slot_input(event: InputEvent, bank_slot: int, quantity: int) -> void:
	item_context_requested.emit(event, bank_slot, quantity)


func _on_expansion_pressed() -> void:
	expansion_requested.emit()


func _on_supply_pressed(drop_id: String) -> void:
	supply_requested.emit(drop_id)
