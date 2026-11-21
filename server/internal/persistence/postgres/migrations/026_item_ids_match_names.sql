-- Keep instance IDs, container slots, quantities and reinforcement intact.
CREATE TEMP TABLE item_id_renames (
    old_id TEXT PRIMARY KEY,
    new_id TEXT NOT NULL UNIQUE
) ON COMMIT DROP;

INSERT INTO item_id_renames (old_id, new_id) VALUES
    ('amulet_embers', 'sapphire_amulet'),
    ('amulet_ferocity', 'ruby_amulet'),
    ('amulet_fury', 'amulet_of_fury'),
    ('amulet_hawk', 'emerald_amulet'),
    ('blank_rune', 'runestone'),
    ('bow', 'shortbow'),
    ('cinnamon_bark', 'cinnabark'),
    ('crossbow', 'one_handed_crossbow'),
    ('dagger', 'bronze_dagger'),
    ('dark_rune', 'shadow_rune'),
    ('ember_pepper', 'fire_pepper'),
    ('ghost_ink', 'ghostink'),
    ('mage_robe_boots', 'mages_boots'),
    ('mage_robe_bottoms', 'mages_bottoms'),
    ('mage_robe_gloves', 'mages_gloves'),
    ('mage_robe_hood', 'mages_hood'),
    ('mage_robe_top', 'mages_robe_top'),
    ('moonleaf', 'nightbloom'),
    ('novice_robe_boots', 'apprentice_boots'),
    ('novice_robe_bottoms', 'apprentice_bottoms'),
    ('novice_robe_gloves', 'apprentice_gloves'),
    ('novice_robe_hood', 'apprentice_hood'),
    ('novice_robe_top', 'apprentice_robe_top'),
    ('staff', 'mages_staff'),
    ('sunleaf', 'dawnpetal'),
    ('sword', 'iron_sword'),
    ('wand', 'apprentice_wand');

UPDATE characters AS saved
SET equipped_weapon = ids.new_id
FROM item_id_renames AS ids
WHERE saved.equipped_weapon = ids.old_id;

UPDATE character_inventory AS saved
SET item_id = ids.new_id
FROM item_id_renames AS ids
WHERE saved.item_id = ids.old_id;

UPDATE character_bank_items AS saved
SET item_id = ids.new_id
FROM item_id_renames AS ids
WHERE saved.item_id = ids.old_id;

UPDATE character_equipment AS saved
SET item_id = ids.new_id
FROM item_id_renames AS ids
WHERE saved.item_id = ids.old_id;

UPDATE character_rune_pouch AS saved
SET item_id = ids.new_id
FROM item_id_renames AS ids
WHERE saved.item_id = ids.old_id;

UPDATE character_equipment_protection AS saved
SET equipment_key = 'rune:' || ids.new_id
FROM item_id_renames AS ids
WHERE saved.equipment_key = 'rune:' || ids.old_id;
