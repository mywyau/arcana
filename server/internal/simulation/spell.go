package simulation

import (
	"fmt"
	"sort"
)

type SpellID string

const (
	SpellWindBolt                SpellID = "wind_bolt"
	SpellWaterBolt               SpellID = "water_bolt"
	SpellEarthBolt               SpellID = "earth_bolt"
	SpellFireBolt                SpellID = "fire_bolt"
	SpellHolyBolt                SpellID = "holy_bolt"
	SpellDarkBolt                SpellID = "dark_bolt"
	windBoltAttackIntervalPulses         = 5
)

type SpellCommand struct {
	PlayerID PlayerID
	Sequence uint64
	SpellID  SpellID
}

func spellDefinitionForStyle(player *playerState, spell SpellDefinition) SpellDefinition {
	if player == nil {
		return spell
	}
	weapon, exists := weaponDefinition(player.equippedWeapon)
	if !exists || weapon.MagicStrength <= 0 {
		return spell
	}
	spell.AttackInterval = uint64(max(2, int(spell.AttackInterval)+weapon.CastIntervalModifier))
	spell.Range = max(0.1, spell.Range+weapon.CastRangeModifier)
	spell.DamageVariance = max(0.0, min(1.0, spell.DamageVariance+weapon.CastVarianceModifier))
	switch player.combatStyle {
	case CombatStyleRapid:
		spell.AttackInterval = max(2, spell.AttackInterval-1)
		spell.DamageVariance += wideStyleDamageVarianceBonus
	case CombatStyleAccurate:
		spell.AccuracyBonus += accurateStyleAccuracyBonus
		spell.DamageVariance = max(0, spell.DamageVariance-accurateStyleDamageVarianceReduction)
	case CombatStyleLongRange:
		spell.Range += longRangeStyleRangeBonus
		spell.DamageVariance += wideStyleDamageVarianceBonus
	}
	return spell
}

func spellAccuracyParts(player *playerState, spell SpellDefinition) (skillAndSpell, gear int) {
	level := 1
	focusAccuracy := 0
	if player != nil {
		level = effectiveCombatSkillLevel(player, SkillMagic)
		if weapon, exists := weaponDefinition(player.equippedWeapon); exists && weapon.MagicStrength > 0 {
			focusAccuracy = weapon.AccuracyBonus
		}
		focusAccuracy += equippedOffenceBonusesForPlayer(player).MagicAccuracy
	}
	return level + spell.AccuracyBonus, focusAccuracy
}

func spellAccuracyScore(player *playerState, spell SpellDefinition) int {
	skill, gear := spellAccuracyParts(player, spell)
	return skill + gear
}

func targetSpellDodgeChance(player *playerState, target *TargetSnapshot, spell SpellDefinition) float64 {
	return calculatedDodgeChance(
		spellAccuracyScore(player, spell),
		targetEvasion(target),
		target.DodgeRate,
	)
}

func targetSpellAccuracyChance(player *playerState, target *TargetSnapshot, spell SpellDefinition) float64 {
	skill, gear := spellAccuracyParts(player, spell)
	return offensiveAccuracyChance(skill, gear, target, DamageTypeMagic, prayerSpellHitChanceBonus(player))
}

func targetSpellHitChance(player *playerState, target *TargetSnapshot, spell SpellDefinition) float64 {
	return targetSpellAccuracyChance(player, target, spell) * (1 - targetSpellDodgeChance(player, target, spell))
}

func spellPoweredDamage(player *playerState, spell SpellDefinition) float64 {
	level := 1
	focusStrength := 0
	damagePenalty := 0.0
	if player != nil {
		level = effectiveCombatSkillLevel(player, SkillMagic)
		if weapon, exists := weaponDefinition(player.equippedWeapon); exists {
			focusStrength = weapon.MagicStrength
			damagePenalty = weapon.DamagePenalty
		}
		focusStrength += equippedOffenceBonusesForPlayer(player).MagicStrength
	}
	damage := float64(spell.BasePower+focusStrength) + float64(level-1)*skillDamagePointsPerLevel
	if player != nil {
		damage *= 1 + activePrayerBonuses(player).MagicDamage
	}
	return damage * (1 - damagePenalty)
}

func elementalDamageMultiplier(target *TargetSnapshot, element MagicElement) float64 {
	if target == nil {
		return 1
	}
	return resistanceMultiplier(target.Elements, element)
}

func resistanceMultiplier(resistances ElementalResistances, element MagicElement) float64 {
	return 1 - float64(clampResistance(elementalResistance(resistances, element)))/100
}

func clampResistance(value int) int {
	return max(-90, min(value, 90))
}

func elementalResistance(resistances ElementalResistances, element MagicElement) int {
	switch element {
	case MagicElementAir:
		return resistances.Air
	case MagicElementWater:
		return resistances.Water
	case MagicElementEarth:
		return resistances.Earth
	case MagicElementFire:
		return resistances.Fire
	case MagicElementHoly:
		return resistances.Holy
	case MagicElementDark:
		return resistances.Dark
	default:
		return 0
	}
}

func canPayItemCosts(inventory inventoryState, costs []ItemCost) bool {
	totals := make(map[string]int, len(costs))
	for _, cost := range costs {
		if cost.ItemID == "" || cost.Quantity <= 0 {
			return false
		}
		totals[cost.ItemID] += cost.Quantity
	}
	for itemID, quantity := range totals {
		if inventory.quantity(itemID) < quantity {
			return false
		}
	}
	return true
}

func payItemCosts(inventory *inventoryState, costs []ItemCost) bool {
	if inventory == nil || !canPayItemCosts(*inventory, costs) {
		return false
	}
	totals := make(map[string]int, len(costs))
	for _, cost := range costs {
		totals[cost.ItemID] += cost.Quantity
	}
	for itemID, quantity := range totals {
		inventory.remove(itemID, quantity)
	}
	return true
}

func activeSpellbook(player *playerState) SpellbookID {
	if player == nil || player.equippedSpellbook == "" {
		return ""
	}
	item, exists := itemDefinition(player.equippedSpellbook)
	if !exists || item.Kind != ItemKindSpellbook {
		return ""
	}
	return item.Spellbook
}

// QueueSpell records a spell selection for the next action pulse. Spell
// selection deliberately does not require a particular weapon.
func (w *World) QueueSpell(command SpellCommand) error {
	if command.Sequence == 0 {
		return fmt.Errorf("spell sequence must be positive")
	}
	definition := SpellDefinition{}
	if command.SpellID != "" {
		var exists bool
		definition, exists = spellDefinition(command.SpellID)
		if !exists {
			return fmt.Errorf("spell %q does not exist", command.SpellID)
		}
		if definition.CastMode != SpellCastAutocast {
			return fmt.Errorf("spell %q cannot be selected for autocast", command.SpellID)
		}
		if definition.EffectType != SpellEffectDirectDamage {
			return fmt.Errorf("spell %q does not have an autocast effect handler", command.SpellID)
		}
	}

	w.mu.Lock()
	defer w.mu.Unlock()
	if _, leaving := w.pendingLeaves[command.PlayerID]; leaving {
		return fmt.Errorf("player %q is leaving", command.PlayerID)
	}
	player, exists := w.players[command.PlayerID]
	if !exists {
		player, exists = w.pendingJoins[command.PlayerID]
		if !exists {
			return fmt.Errorf("player %q does not exist", command.PlayerID)
		}
	}
	if player.defeated {
		return fmt.Errorf("player %q is defeated", command.PlayerID)
	}
	if command.SpellID != "" {
		if err := statusActionError(player, statusActionCast, w.combat.pulse); err != nil {
			return err
		}
	}
	magicLevel := SkillLevelForExperience(player.skills[SkillMagic])
	if command.SpellID != "" && definition.BookID != activeSpellbook(player) {
		return fmt.Errorf("spell %q is not in the equipped spellbook", command.SpellID)
	}
	if command.SpellID != "" && magicLevel < definition.RequiredMagicLevel {
		return fmt.Errorf("spell %q requires Magic level %d", command.SpellID, definition.RequiredMagicLevel)
	}
	if command.Sequence <= player.lastSpellSequence {
		return fmt.Errorf("spell sequence %d is not newer than %d", command.Sequence, player.lastSpellSequence)
	}
	if pending, found := w.combat.pendingSpells[command.PlayerID]; found && command.Sequence <= pending.Sequence {
		return fmt.Errorf("spell sequence %d is not newer than pending sequence %d", command.Sequence, pending.Sequence)
	}
	w.combat.pendingSpells[command.PlayerID] = command
	return nil
}

func (w *World) applySpellCommands() {
	playerIDs := make([]PlayerID, 0, len(w.combat.pendingSpells))
	for id := range w.combat.pendingSpells {
		playerIDs = append(playerIDs, id)
	}
	sort.Slice(playerIDs, func(i, j int) bool { return playerIDs[i] < playerIDs[j] })
	for _, id := range playerIDs {
		command := w.combat.pendingSpells[id]
		if player, exists := w.players[id]; exists && !player.defeated {
			if command.SpellID == "" {
				player.selectedSpell = ""
				player.lastSpellSequence = command.Sequence
			} else if _, blocked := statusBlockingAction(player, statusActionCast, w.combat.pulse); blocked {
				player.lastSpellSequence = command.Sequence
				player.lastActionResult = "silenced"
			} else if definition, found := spellDefinition(command.SpellID); found &&
				definition.CastMode == SpellCastAutocast &&
				definition.EffectType == SpellEffectDirectDamage &&
				definition.BookID == activeSpellbook(player) &&
				SkillLevelForExperience(player.skills[SkillMagic]) >= definition.RequiredMagicLevel {
				player.selectedSpell = command.SpellID
				player.lastSpellSequence = command.Sequence
			}
		}
		delete(w.combat.pendingSpells, id)
	}
}
