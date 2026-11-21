package protocol

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
)

const (
	CurrentVersion            = 16
	MessageAuthenticate       = "authenticate"
	MessageRegisterAccount    = "register_account"
	MessageLogoutAccount      = "logout_account"
	MessageMoveTo             = "move_to"
	MessageEngageTarget       = "engage_target"
	MessageDisengage          = "disengage"
	MessageEquipItem          = "equip_item"
	MessageUnequipItem        = "unequip_item"
	MessageCombatStyle        = "set_combat_style"
	MessageExperienceLock     = "set_experience_lock"
	MessageDebugSetSkill      = "debug_set_skill"
	MessageSetPrayer          = "set_prayer"
	MessageSetSpell           = "set_spell"
	MessagePickupItem         = "pickup_item"
	MessageDropItem           = "drop_item"
	MessageMoveInventoryItem  = "move_inventory_item"
	MessageSetDeathProtection = "set_death_protection"
	MessageConsumeItem        = "consume_item"
	MessageBrew               = "brew"
	MessageFletch             = "fletch"
	MessageAlchemy            = "alchemy"
	MessageCutGem             = "cut_gem"
	MessageLightFire          = "light_fire"
	MessageGather             = "gather"
	MessageBankDeposit        = "bank_deposit"
	MessageBankWithdraw       = "bank_withdraw"
	MessageBankExpand         = "bank_expand"
	MessageMerchantSell       = "merchant_sell"
	MessageMerchantBuy        = "merchant_buy"
	MessageAmmunitionDeposit  = "ammunition_deposit"
	MessageAmmunitionWithdraw = "ammunition_withdraw"
	MessageRingDeposit        = "ring_deposit"
	MessageRingWithdraw       = "ring_withdraw"
	MessageRuneDeposit        = "rune_deposit"
	MessageRuneWithdraw       = "rune_withdraw"
	MessageSendChat           = "send_chat"
	MessageWelcome            = "welcome"
	MessageAccountSession     = "account_session"
	MessageAccountLoggedOut   = "account_logged_out"
	MessageSnapshot           = "snapshot"
	MessageError              = "error"
	MessageChat               = "chat_message"

	MessageBankDepositInventory = "bank_deposit_inventory"
	MessageBankDepositEquipment = "bank_deposit_equipment"
)

type Position struct {
	X float64 `json:"x"`
	Y float64 `json:"y"`
	Z float64 `json:"z"`
}

type ClientMessage struct {
	Type            string    `json:"type"`
	Sequence        uint64    `json:"sequence"`
	Destination     *Position `json:"destination"`
	TargetID        string    `json:"target_id,omitempty"`
	ItemID          string    `json:"item_id,omitempty"`
	ItemIDs         []string  `json:"item_ids,omitempty"`
	EquipmentKeys   []string  `json:"equipment_keys,omitempty"`
	InventorySlots  []int     `json:"inventory_slots,omitempty"`
	InstanceID      string    `json:"instance_id,omitempty"`
	DropID          string    `json:"drop_id,omitempty"`
	DropSlot        *int      `json:"drop_slot,omitempty"`
	FromSlot        int       `json:"from_slot,omitempty"`
	ToSlot          int       `json:"to_slot,omitempty"`
	CombatStyle     string    `json:"combat_style,omitempty"`
	PrayerID        string    `json:"prayer_id,omitempty"`
	SpellID         string    `json:"spell_id,omitempty"`
	SpotID          string    `json:"spot_id,omitempty"`
	RecipeID        string    `json:"recipe_id,omitempty"`
	BankSlot        int       `json:"bank_slot,omitempty"`
	InventorySlot   int       `json:"inventory_slot,omitempty"`
	AmmunitionSlot  int       `json:"ammunition_slot,omitempty"`
	RingSlot        int       `json:"ring_slot,omitempty"`
	RuneSlot        int       `json:"rune_slot,omitempty"`
	Quantity        int       `json:"quantity,omitempty"`
	Active          bool      `json:"active,omitempty"`
	SkillID         string    `json:"skill_id,omitempty"`
	Level           int       `json:"level,omitempty"`
	Experience      int64     `json:"experience,omitempty"`
	SetExperience   bool      `json:"set_experience,omitempty"`
	GuestToken      string    `json:"guest_token,omitempty"`
	SessionToken    string    `json:"session_token,omitempty"`
	Email           string    `json:"email,omitempty"`
	Password        string    `json:"password,omitempty"`
	ProtocolVersion int       `json:"protocol_version,omitempty"`
	ClientVersion   string    `json:"client_version,omitempty"`
	Channel         string    `json:"channel,omitempty"`
	Text            string    `json:"text,omitempty"`
}

type ServerMessage struct {
	Type              string                     `json:"type"`
	PlayerID          string                     `json:"player_id,omitempty"`
	GuestToken        string                     `json:"guest_token,omitempty"`
	SessionToken      string                     `json:"session_token,omitempty"`
	AccountEmail      string                     `json:"account_email,omitempty"`
	CharacterName     string                     `json:"character_name,omitempty"`
	ProductionRecipes []ProductionRecipeSnapshot `json:"production_recipes,omitempty"`
	Spellbooks        []SpellbookCatalogSnapshot `json:"spellbooks,omitempty"`
	Spells            []SpellCatalogSnapshot     `json:"spells,omitempty"`
	Prayers           []PrayerCatalogSnapshot    `json:"prayers,omitempty"`
	PrayerSets        []PrayerSetCatalogSnapshot `json:"prayer_sets,omitempty"`
	SkillGuide        []SkillGuideEntrySnapshot  `json:"skill_guide,omitempty"`
	Snapshot          *WorldSnapshot             `json:"snapshot,omitempty"`
	Error             *ErrorMessage              `json:"error,omitempty"`
	Chat              *ChatMessage               `json:"chat,omitempty"`
}

type ChatMessage struct {
	ID           uint64 `json:"id"`
	Channel      string `json:"channel"`
	SenderID     string `json:"sender_id"`
	SenderName   string `json:"sender_name"`
	Text         string `json:"text"`
	SentAtUnixMS int64  `json:"sent_at_unix_ms"`
}

type SkillGuideEntrySnapshot struct {
	ID            string `json:"id"`
	Skill         string `json:"skill"`
	Category      string `json:"category"`
	Action        string `json:"action"`
	Name          string `json:"name"`
	RequiredLevel int    `json:"required_level"`
}

type PrayerCatalogSnapshot struct {
	ID                       string  `json:"id"`
	Name                     string  `json:"name"`
	RequiredLevel            int     `json:"required_level"`
	MeleeDamageBonus         float64 `json:"melee_damage_bonus"`
	RangedDamageBonus        float64 `json:"ranged_damage_bonus"`
	MagicDamageBonus         float64 `json:"magic_damage_bonus"`
	HealthRegeneration       float64 `json:"health_regeneration"`
	MeleeHitChanceBonus      float64 `json:"melee_hit_chance_bonus"`
	RangedHitChanceBonus     float64 `json:"ranged_hit_chance_bonus"`
	MagicHitChanceBonus      float64 `json:"magic_hit_chance_bonus"`
	DamageReduction          float64 `json:"damage_reduction"`
	MeleeProtection          float64 `json:"melee_protection"`
	RangedProtection         float64 `json:"ranged_protection"`
	MagicProtection          float64 `json:"magic_protection"`
	EmergencyHealthThreshold float64 `json:"emergency_health_threshold"`
	EmergencyHealFraction    float64 `json:"emergency_heal_fraction"`
	EmergencyPrayerCost      int     `json:"emergency_prayer_cost"`
	DeathBurstDamageFraction float64 `json:"death_burst_damage_fraction"`
	DeathBurstRadius         float64 `json:"death_burst_radius"`
	DodgeBonus               float64 `json:"dodge_bonus"`
	DrainAmount              int     `json:"drain_amount"`
	DrainIntervalPulses      uint64  `json:"drain_interval_pulses"`
	DrainIntervalSeconds     float64 `json:"drain_interval_seconds"`
	ExclusiveGroup           string  `json:"exclusive_group,omitempty"`
}

type PrayerSetCatalogSnapshot struct {
	ID        string   `json:"id"`
	Name      string   `json:"name"`
	PrayerIDs []string `json:"prayer_ids"`
}

type SpellbookCatalogSnapshot struct {
	ID              string `json:"id"`
	Name            string `json:"name"`
	EquipmentItemID string `json:"equipment_item_id,omitempty"`
}

type SpellCatalogSnapshot struct {
	ID                 string     `json:"id"`
	BookID             string     `json:"book_id"`
	Name               string     `json:"name"`
	IconID             string     `json:"icon_id"`
	CastMode           string     `json:"cast_mode"`
	TargetType         string     `json:"target_type"`
	EffectType         string     `json:"effect_type"`
	Element            string     `json:"element"`
	RequiredMagicLevel int        `json:"required_magic_level"`
	Costs              []ItemCost `json:"costs"`
	BasePower          int        `json:"base_power"`
	AccuracyBonus      int        `json:"accuracy_bonus"`
	Range              float64    `json:"range"`
	DamageVariance     float64    `json:"damage_variance"`
	AttackInterval     uint64     `json:"attack_interval"`
}

type ProductionRecipeSnapshot struct {
	Station        string     `json:"station"`
	Group          string     `json:"group,omitempty"`
	ID             string     `json:"id"`
	Name           string     `json:"name"`
	RequiredLevel  int        `json:"required_level"`
	Costs          []ItemCost `json:"costs"`
	RewardItem     string     `json:"reward_item"`
	RewardQuantity int        `json:"reward_quantity"`
	RewardXP       int64      `json:"reward_xp,omitempty"`
	Interval       uint64     `json:"interval"`
	RequiredTool   string     `json:"required_tool,omitempty"`
}

type ItemCost struct {
	ItemID   string `json:"item_id"`
	Quantity int    `json:"quantity"`
}

type WorldSnapshot struct {
	Tick                           uint64                       `json:"tick"`
	ActionPulse                    uint64                       `json:"action_pulse"`
	EnvironmentIncluded            bool                         `json:"environment_included,omitempty"`
	EnvironmentDefinitionsIncluded bool                         `json:"environment_definitions_included,omitempty"`
	FullReconciliation             bool                         `json:"full_reconciliation,omitempty"`
	Targets                        []TargetSnapshot             `json:"targets,omitempty"`
	TargetUpdates                  []TargetUpdate               `json:"target_updates,omitempty"`
	RemovedTargetIDs               []string                     `json:"removed_target_ids,omitempty"`
	Drops                          []DropSnapshot               `json:"drops,omitempty"`
	Fires                          []FireSnapshot               `json:"fires,omitempty"`
	CombatEvents                   []CombatEvent                `json:"combat_events"`
	GatheringSpots                 []GatheringSpotSnapshot      `json:"gathering_spots,omitempty"`
	GatheringSpotStates            []GatheringSpotStateSnapshot `json:"gathering_spot_states,omitempty"`
	BankChests                     []BankChestSnapshot          `json:"bank_chests,omitempty"`
	Merchants                      []MerchantSnapshot           `json:"merchants,omitempty"`
	MerchantStocks                 []MerchantStockStateSnapshot `json:"merchant_stocks,omitempty"`
	Players                        []PlayerSnapshot             `json:"players"`
	PlayerUpdates                  []PlayerUpdate               `json:"player_updates,omitempty"`
	RemovedPlayerIDs               []string                     `json:"removed_player_ids,omitempty"`
}

type CombatEvent struct {
	ID       uint64 `json:"id"`
	Pulse    uint64 `json:"pulse"`
	Type     string `json:"type"`
	SourceID string `json:"source_id"`
	TargetID string `json:"target_id"`
	Amount   int    `json:"amount"`
	SpellID  string `json:"spell_id,omitempty"`
}

type TargetSnapshot struct {
	ID                   string   `json:"id"`
	Name                 string   `json:"name"`
	Kind                 string   `json:"kind"`
	Position             Position `json:"position"`
	Health               int      `json:"health"`
	MaximumHealth        int      `json:"maximum_health"`
	TargetID             string   `json:"target_id"`
	NextAttackPulse      uint64   `json:"next_attack_pulse"`
	Defeated             bool     `json:"defeated"`
	RespawnAtPulse       uint64   `json:"respawn_at_pulse"`
	DodgeRate            float64  `json:"dodge_rate"`
	Accuracy             int      `json:"accuracy"`
	Evasion              int      `json:"evasion"`
	AttackType           string   `json:"attack_type"`
	CombatLevel          int      `json:"combat_level"`
	TelegraphType        string   `json:"telegraph_type,omitempty"`
	TelegraphPosition    Position `json:"telegraph_position"`
	TelegraphRadius      float64  `json:"telegraph_radius,omitempty"`
	TelegraphImpactPulse uint64   `json:"telegraph_impact_pulse,omitempty"`
	VulnerableUntilPulse uint64   `json:"vulnerable_until_pulse,omitempty"`
}

// TargetUpdate contains only public target fields which changed since this
// connection's previous snapshot. Pointer fields preserve meaningful zero
// values such as zero health or an empty combat target.
type TargetUpdate struct {
	ID                   string    `json:"id"`
	Name                 *string   `json:"name,omitempty"`
	Kind                 *string   `json:"kind,omitempty"`
	Position             *Position `json:"position,omitempty"`
	Health               *int      `json:"health,omitempty"`
	MaximumHealth        *int      `json:"maximum_health,omitempty"`
	TargetID             *string   `json:"target_id,omitempty"`
	NextAttackPulse      *uint64   `json:"next_attack_pulse,omitempty"`
	Defeated             *bool     `json:"defeated,omitempty"`
	RespawnAtPulse       *uint64   `json:"respawn_at_pulse,omitempty"`
	DodgeRate            *float64  `json:"dodge_rate,omitempty"`
	Accuracy             *int      `json:"accuracy,omitempty"`
	Evasion              *int      `json:"evasion,omitempty"`
	AttackType           *string   `json:"attack_type,omitempty"`
	CombatLevel          *int      `json:"combat_level,omitempty"`
	TelegraphType        *string   `json:"telegraph_type,omitempty"`
	TelegraphPosition    *Position `json:"telegraph_position,omitempty"`
	TelegraphRadius      *float64  `json:"telegraph_radius,omitempty"`
	TelegraphImpactPulse *uint64   `json:"telegraph_impact_pulse,omitempty"`
	VulnerableUntilPulse *uint64   `json:"vulnerable_until_pulse,omitempty"`
}

type DropSnapshot struct {
	ID            string   `json:"id"`
	Position      Position `json:"position"`
	ItemID        string   `json:"item_id"`
	Quantity      int      `json:"quantity"`
	InstanceID    string   `json:"instance_id,omitempty"`
	Reinforcement int      `json:"reinforcement,omitempty"`
	Infinite      bool     `json:"infinite,omitempty"`
}

type FireSnapshot struct {
	ID       string   `json:"id"`
	Position Position `json:"position"`
	LogItem  string   `json:"log_item"`
}

type GatheringSpotSnapshot struct {
	ID            string   `json:"id"`
	Name          string   `json:"name"`
	Skill         string   `json:"skill"`
	Position      Position `json:"position"`
	Range         float64  `json:"range"`
	RequiredLevel int      `json:"required_level"`
	CurrentAmount int      `json:"current_amount"`
	MaximumAmount int      `json:"maximum_amount"`
	Station       string   `json:"station,omitempty"`
	RecipeID      string   `json:"recipe_id,omitempty"`
}

type GatheringSpotStateSnapshot struct {
	ID            string `json:"id"`
	CurrentAmount int    `json:"current_amount"`
	MaximumAmount int    `json:"maximum_amount"`
}

type BankChestSnapshot struct {
	ID       string   `json:"id"`
	Name     string   `json:"name"`
	Position Position `json:"position"`
	Range    float64  `json:"range"`
}

type MerchantSnapshot struct {
	ID       string   `json:"id"`
	Name     string   `json:"name"`
	Position Position `json:"position"`
	Range    float64  `json:"range"`
}

type MerchantStockStateSnapshot struct {
	ID    string                  `json:"id"`
	Stock []MerchantStockSnapshot `json:"stock"`
}

type MerchantStockSnapshot struct {
	ItemID        string `json:"item_id"`
	Quantity      int    `json:"quantity"`
	InstanceID    string `json:"instance_id,omitempty"`
	Reinforcement int    `json:"reinforcement,omitempty"`
	BuyPrice      int    `json:"buy_price"`
}

type PlayerSnapshot struct {
	ID                           string                   `json:"id"`
	Position                     Position                 `json:"position"`
	Destination                  *Position                `json:"destination,omitempty"`
	Path                         []Position               `json:"path,omitempty"`
	Speed                        float64                  `json:"speed"`
	LastCommandSequence          uint64                   `json:"last_command_sequence,omitempty"`
	LastCommandTick              uint64                   `json:"last_command_tick,omitempty"`
	NavigationLocation           *NavigationLocation      `json:"navigation_location,omitempty"`
	LastActionSequence           uint64                   `json:"last_action_sequence,omitempty"`
	LastActionPulse              uint64                   `json:"last_action_pulse,omitempty"`
	LastActionResult             string                   `json:"last_action_result,omitempty"`
	CombatTarget                 string                   `json:"combat_target,omitempty"`
	InPvPZone                    bool                     `json:"in_pvp_zone,omitempty"`
	NextAttackPulse              uint64                   `json:"next_attack_pulse,omitempty"`
	AutoApproaching              bool                     `json:"auto_approaching,omitempty"`
	AutoPickingUp                bool                     `json:"auto_picking_up,omitempty"`
	Health                       int                      `json:"health"`
	MaximumHealth                int                      `json:"maximum_health"`
	Prayer                       int                      `json:"prayer,omitempty"`
	MaximumPrayer                int                      `json:"maximum_prayer,omitempty"`
	Defeated                     bool                     `json:"defeated"`
	RespawnAtPulse               uint64                   `json:"respawn_at_pulse"`
	EquippedWeapon               string                   `json:"equipped_weapon"`
	EquippedWeaponInstanceID     string                   `json:"equipped_weapon_instance_id,omitempty"`
	EquippedWeaponReinforcement  int                      `json:"equipped_weapon_reinforcement,omitempty"`
	EquippedArmour               map[string]string        `json:"equipped_armour"`
	EquippedArmourInstances      map[string]string        `json:"equipped_armour_instances,omitempty"`
	EquippedArmourReinforcements map[string]int           `json:"equipped_armour_reinforcements,omitempty"`
	EquippedSpellbook            string                   `json:"equipped_spellbook,omitempty"`
	ActiveSpellbook              string                   `json:"active_spellbook,omitempty"`
	LastEquipmentSequence        uint64                   `json:"last_equipment_sequence,omitempty"`
	LastEquipmentPulse           uint64                   `json:"last_equipment_pulse,omitempty"`
	EquipmentRevision            uint64                   `json:"equipment_revision,omitempty"`
	CombatStyle                  string                   `json:"combat_style,omitempty"`
	LastCombatStyleSequence      uint64                   `json:"last_combat_style_sequence,omitempty"`
	ActivePrayers                []string                 `json:"active_prayers,omitempty"`
	ActivePrayerSet              string                   `json:"active_prayer_set,omitempty"`
	LastPrayerSequence           uint64                   `json:"last_prayer_sequence,omitempty"`
	SelectedSpell                string                   `json:"selected_spell,omitempty"`
	LastSpellSequence            uint64                   `json:"last_spell_sequence,omitempty"`
	DodgeRate                    float64                  `json:"dodge_rate,omitempty"`
	CombatLevel                  int                      `json:"combat_level"`
	CombatStats                  *CombatStatsSnapshot     `json:"combat_stats,omitempty"`
	CombatMatchup                *CombatMatchupSnapshot   `json:"combat_matchup,omitempty"`
	ExperienceLocked             bool                     `json:"experience_locked,omitempty"`
	LastExperienceLockSequence   uint64                   `json:"last_experience_lock_sequence,omitempty"`
	Inventory                    *InventorySnapshot       `json:"inventory,omitempty"`
	InventoryRevision            uint64                   `json:"inventory_revision,omitempty"`
	Bank                         *InventorySnapshot       `json:"bank,omitempty"`
	BankRevision                 uint64                   `json:"bank_revision,omitempty"`
	AmmunitionPouch              *AmmunitionPouchSnapshot `json:"ammunition_pouch,omitempty"`
	AmmunitionPouchRevision      uint64                   `json:"ammunition_pouch_revision,omitempty"`
	LastAmmunitionSequence       uint64                   `json:"last_ammunition_sequence,omitempty"`
	RingRack                     *RingRackSnapshot        `json:"ring_rack,omitempty"`
	RingRackRevision             uint64                   `json:"ring_rack_revision,omitempty"`
	LastRingSequence             uint64                   `json:"last_ring_sequence,omitempty"`
	RunePouch                    *RunePouchSnapshot       `json:"rune_pouch,omitempty"`
	RunePouchRevision            uint64                   `json:"rune_pouch_revision,omitempty"`
	LastRuneSequence             uint64                   `json:"last_rune_sequence,omitempty"`
	LastBankSequence             uint64                   `json:"last_bank_sequence,omitempty"`
	LastMerchantSequence         uint64                   `json:"last_merchant_sequence,omitempty"`
	LastPickupCompletedSequence  uint64                   `json:"last_pickup_completed_sequence,omitempty"`
	AlchemyConversions           uint64                   `json:"alchemy_conversions,omitempty"`
	LastPickupSequence           uint64                   `json:"last_pickup_sequence,omitempty"`
	LastDropSequence             uint64                   `json:"last_drop_sequence,omitempty"`
	LastInventoryMoveSequence    uint64                   `json:"last_inventory_move_sequence,omitempty"`
	ProtectedEquipment           []string                 `json:"protected_equipment,omitempty"`
	ProtectedInventorySlots      []int                    `json:"protected_inventory_slots,omitempty"`
	LastDeathProtectionSequence  uint64                   `json:"last_death_protection_sequence,omitempty"`
	LastConsumeSequence          uint64                   `json:"last_consume_sequence,omitempty"`
	NextFoodConsumePulse         uint64                   `json:"next_food_consume_pulse,omitempty"`
	NextPotionConsumePulse       uint64                   `json:"next_potion_consume_pulse,omitempty"`
	LastBrewSequence             uint64                   `json:"last_brew_sequence,omitempty"`
	BrewRemaining                int                      `json:"brew_remaining,omitempty"`
	NextBrewPulse                uint64                   `json:"next_brew_pulse,omitempty"`
	BrewingResult                string                   `json:"brewing_result,omitempty"`
	BrewingRevision              uint64                   `json:"brewing_revision,omitempty"`
	LastFletchSequence           uint64                   `json:"last_fletch_sequence,omitempty"`
	LastAlchemySequence          uint64                   `json:"last_alchemy_sequence,omitempty"`
	AlchemyRemaining             int                      `json:"alchemy_remaining,omitempty"`
	AlchemyResult                string                   `json:"alchemy_result,omitempty"`
	LastGemCutSequence           uint64                   `json:"last_gem_cut_sequence,omitempty"`
	LastFireSequence             uint64                   `json:"last_fire_sequence,omitempty"`
	LastDebugSkillSequence       uint64                   `json:"last_debug_skill_sequence,omitempty"`
	FletchRemaining              int                      `json:"fletch_remaining,omitempty"`
	NextFletchPulse              uint64                   `json:"next_fletch_pulse,omitempty"`
	FletchingResult              string                   `json:"fletching_result,omitempty"`
	FletchingRevision            uint64                   `json:"fletching_revision,omitempty"`
	GatheringSpot                string                   `json:"gathering_spot,omitempty"`
	GatheringResult              string                   `json:"gathering_result,omitempty"`
	NextGatherPulse              uint64                   `json:"next_gather_pulse,omitempty"`
	LastGatherSequence           uint64                   `json:"last_gather_sequence,omitempty"`
	GatheringRevision            uint64                   `json:"gathering_revision,omitempty"`
	Skills                       []SkillSnapshot          `json:"skills,omitempty"`
	SkillsRevision               uint64                   `json:"skills_revision,omitempty"`
	ActiveCombatBoosts           *[]ActiveCombatBoost     `json:"active_combat_boosts,omitempty"`
	CombatBoostsRevision         uint64                   `json:"combat_boosts_revision,omitempty"`
	ActiveStatuses               []ActiveStatus           `json:"active_statuses"`
	StatusesRevision             uint64                   `json:"statuses_revision,omitempty"`
}

// PlayerUpdate is the public, field-level delta for a remote player. Private
// state continues to be carried only by the receiving player's full entry in
// WorldSnapshot.Players.
type PlayerUpdate struct {
	ID               string             `json:"id"`
	Position         *Position          `json:"position,omitempty"`
	Speed            *float64           `json:"speed,omitempty"`
	CombatTarget     *string            `json:"combat_target,omitempty"`
	InPvPZone        *bool              `json:"in_pvp_zone,omitempty"`
	Health           *int               `json:"health,omitempty"`
	MaximumHealth    *int               `json:"maximum_health,omitempty"`
	Defeated         *bool              `json:"defeated,omitempty"`
	RespawnAtPulse   *uint64            `json:"respawn_at_pulse,omitempty"`
	EquippedWeapon   *string            `json:"equipped_weapon,omitempty"`
	EquippedArmour   *map[string]string `json:"equipped_armour,omitempty"`
	CombatLevel      *int               `json:"combat_level,omitempty"`
	ActiveStatuses   *[]ActiveStatus    `json:"active_statuses,omitempty"`
	StatusesRevision *uint64            `json:"statuses_revision,omitempty"`
}

type ActiveStatus struct {
	EffectID       string `json:"effect_id"`
	SourceID       string `json:"source_id,omitempty"`
	AppliedAtPulse uint64 `json:"applied_at_pulse"`
	ExpiresAtPulse uint64 `json:"expires_at_pulse"`
}

type ActiveCombatBoost struct {
	PotionID       string `json:"potion_id,omitempty"`
	Skill          string `json:"skill"`
	Levels         int    `json:"levels"`
	ExpiresAtPulse uint64 `json:"expires_at_pulse"`
}

type CombatStatsSnapshot struct {
	Weapon                  string               `json:"weapon"`
	Style                   string               `json:"style"`
	Spell                   string               `json:"spell"`
	AccuracySkill           string               `json:"accuracy_skill"`
	AccuracyLevel           int                  `json:"accuracy_level"`
	WeaponAccuracyBonus     int                  `json:"weapon_accuracy_bonus"`
	EquipmentAccuracyBonus  int                  `json:"equipment_accuracy_bonus"`
	EquipmentOffence        OffenceBonuses       `json:"equipment_offence"`
	StyleAccuracyBonus      int                  `json:"style_accuracy_bonus"`
	SpellAccuracyBonus      int                  `json:"spell_accuracy_bonus"`
	PrayerHitChanceBonus    float64              `json:"prayer_hit_chance_bonus"`
	TotalAccuracy           int                  `json:"total_accuracy"`
	DamageSkill             string               `json:"damage_skill"`
	DamageLevel             int                  `json:"damage_level"`
	StrengthBonus           int                  `json:"strength_bonus"`
	EquipmentStrengthBonus  int                  `json:"equipment_strength_bonus"`
	AmmunitionStrengthBonus int                  `json:"ammunition_strength_bonus"`
	SpellPower              int                  `json:"spell_power"`
	SkillDamageBonus        float64              `json:"skill_damage_bonus"`
	PrayerDamageBonus       float64              `json:"prayer_damage_bonus"`
	PrayerDamageReduction   float64              `json:"prayer_damage_reduction"`
	BaseAttackInterval      uint64               `json:"base_attack_interval"`
	AttackInterval          uint64               `json:"attack_interval"`
	AttackIntervalModifier  int                  `json:"attack_interval_modifier"`
	MinimumDamage           int                  `json:"minimum_damage"`
	MaximumDamage           int                  `json:"maximum_damage"`
	DefenceLevel            int                  `json:"defence_level"`
	ElementalResistances    ElementalResistances `json:"elemental_resistances"`
	DefenceBonuses          DefenceBonuses       `json:"defence_bonuses"`
	AgilityLevel            int                  `json:"agility_level"`
	EquipmentEvasionBonus   int                  `json:"equipment_evasion_bonus"`
	TotalEvasion            int                  `json:"total_evasion"`
	ArmourDamageReduction   float64              `json:"armour_damage_reduction"`
	MaximumHealthBonus      int                  `json:"maximum_health_bonus"`
}

type CombatMatchupSnapshot struct {
	TargetID            string  `json:"target_id"`
	PlayerHitChance     float64 `json:"player_hit_chance"`
	PlayerMinimumDamage int     `json:"player_minimum_damage"`
	PlayerMaximumDamage int     `json:"player_maximum_damage"`
	PlayerAttackRange   float64 `json:"player_attack_range"`
	TargetHitChance     float64 `json:"target_hit_chance"`
	TargetMinimumDamage int     `json:"target_minimum_damage"`
	TargetMaximumDamage int     `json:"target_maximum_damage"`
	TargetAttackRange   float64 `json:"target_attack_range"`
}

type ElementalResistances struct {
	Air   int `json:"air"`
	Water int `json:"water"`
	Earth int `json:"earth"`
	Fire  int `json:"fire"`
	Holy  int `json:"holy"`
	Dark  int `json:"dark"`
}

type DefenceBonuses struct {
	Stab   int `json:"stab"`
	Slash  int `json:"slash"`
	Crush  int `json:"crush"`
	Ranged int `json:"ranged"`
	Magic  int `json:"magic"`
}

type OffenceBonuses struct {
	MeleeAccuracy  int `json:"melee_accuracy"`
	RangedAccuracy int `json:"ranged_accuracy"`
	MagicAccuracy  int `json:"magic_accuracy"`
	MeleeStrength  int `json:"melee_strength"`
	RangedStrength int `json:"ranged_strength"`
	MagicStrength  int `json:"magic_strength"`
}

type SkillSnapshot struct {
	ID                     string `json:"id"`
	Experience             int64  `json:"experience"`
	Level                  int    `json:"level"`
	CurrentLevelExperience int64  `json:"current_level_experience"`
	NextLevelExperience    int64  `json:"next_level_experience"`
}

type InventorySnapshot struct {
	Capacity          int             `json:"capacity"`
	NextExpansionCost int             `json:"next_expansion_cost,omitempty"`
	Items             []InventoryItem `json:"items"`
}

type AmmunitionPouchSnapshot struct {
	Capacity      int             `json:"capacity"`
	UnlockedSlots int             `json:"unlocked_slots"`
	Items         []InventoryItem `json:"items"`
}

type RingRackSnapshot struct {
	Capacity int             `json:"capacity"`
	Items    []InventoryItem `json:"items"`
}

type RunePouchSnapshot struct {
	Capacity      int             `json:"capacity"`
	UnlockedSlots int             `json:"unlocked_slots"`
	Items         []InventoryItem `json:"items"`
}

type InventoryItem struct {
	Slot          int    `json:"slot"`
	ItemID        string `json:"item_id"`
	Quantity      int    `json:"quantity"`
	InstanceID    string `json:"instance_id,omitempty"`
	Reinforcement int    `json:"reinforcement,omitempty"`
	AlchemyCoins  int    `json:"alchemy_coins,omitempty"`
	SellPrice     int    `json:"sell_price,omitempty"`
}

type NavigationLocation struct {
	Kind string `json:"kind"`
	ID   string `json:"id"`
}

type ErrorMessage struct {
	Code    string `json:"code"`
	Message string `json:"message"`
}

func DecodeClientMessage(data []byte) (ClientMessage, error) {
	decoder := json.NewDecoder(bytes.NewReader(data))
	decoder.DisallowUnknownFields()

	var message ClientMessage
	if err := decoder.Decode(&message); err != nil {
		return ClientMessage{}, fmt.Errorf("decode message: %w", err)
	}
	if err := decoder.Decode(&struct{}{}); err != io.EOF {
		return ClientMessage{}, fmt.Errorf("message must contain one JSON value")
	}

	if message.Type != MessageAuthenticate && message.Type != MessageRegisterAccount && message.Type != MessageLogoutAccount && message.Type != MessageMoveTo && message.Type != MessageEngageTarget &&
		message.Type != MessageDisengage && message.Type != MessageEquipItem && message.Type != MessageUnequipItem &&
		message.Type != MessagePickupItem && message.Type != MessageDropItem &&
		message.Type != MessageMoveInventoryItem && message.Type != MessageSetDeathProtection && message.Type != MessageCombatStyle &&
		message.Type != MessageExperienceLock && message.Type != MessageDebugSetSkill &&
		message.Type != MessageSetPrayer && message.Type != MessageSetSpell &&
		message.Type != MessageConsumeItem && message.Type != MessageBrew && message.Type != MessageFletch && message.Type != MessageAlchemy && message.Type != MessageCutGem && message.Type != MessageLightFire && message.Type != MessageGather &&
		message.Type != MessageBankDeposit && message.Type != MessageBankWithdraw && message.Type != MessageBankExpand && message.Type != MessageBankDepositInventory && message.Type != MessageBankDepositEquipment &&
		message.Type != MessageMerchantSell && message.Type != MessageMerchantBuy &&
		message.Type != MessageAmmunitionDeposit && message.Type != MessageAmmunitionWithdraw &&
		message.Type != MessageRingDeposit && message.Type != MessageRingWithdraw &&
		message.Type != MessageRuneDeposit && message.Type != MessageRuneWithdraw &&
		message.Type != MessageSendChat {
		return ClientMessage{}, fmt.Errorf("unsupported message type %q", message.Type)
	}
	if message.Type != MessageAuthenticate && message.Sequence == 0 {
		return ClientMessage{}, fmt.Errorf("sequence must be positive")
	}
	if message.Type == MessageRegisterAccount && (message.Email == "" || message.Password == "") {
		return ClientMessage{}, fmt.Errorf("email and password are required")
	}
	if message.Type == MessageMoveTo && message.Destination == nil {
		return ClientMessage{}, fmt.Errorf("destination is required")
	}
	if message.Type == MessageEngageTarget && message.TargetID == "" {
		return ClientMessage{}, fmt.Errorf("target ID is required")
	}
	if (message.Type == MessageEquipItem || message.Type == MessageUnequipItem ||
		message.Type == MessageConsumeItem || message.Type == MessageCutGem || message.Type == MessageLightFire) && message.ItemID == "" {
		return ClientMessage{}, fmt.Errorf("item ID is required")
	}
	if message.Type == MessageConsumeItem && message.InventorySlot < 0 {
		return ClientMessage{}, fmt.Errorf("inventory slot cannot be negative")
	}
	if message.Type == MessagePickupItem && message.DropID == "" {
		return ClientMessage{}, fmt.Errorf("drop ID is required")
	}
	if message.Type == MessageDropItem && message.ItemID == "" {
		return ClientMessage{}, fmt.Errorf("item ID is required")
	}
	if message.Type == MessageDropItem && message.DropSlot != nil && *message.DropSlot < 0 {
		return ClientMessage{}, fmt.Errorf("drop slot cannot be negative")
	}
	if message.Type == MessageMoveInventoryItem && message.FromSlot == message.ToSlot {
		return ClientMessage{}, fmt.Errorf("inventory slots must be different")
	}
	if message.Type == MessageCombatStyle && message.CombatStyle == "" {
		return ClientMessage{}, fmt.Errorf("combat style is required")
	}
	if message.Type == MessageSetPrayer && message.PrayerID == "" {
		return ClientMessage{}, fmt.Errorf("prayer ID is required")
	}
	if message.Type == MessageDebugSetSkill && message.SkillID == "" {
		return ClientMessage{}, fmt.Errorf("skill ID is required")
	}
	if message.Type == MessageDebugSetSkill && !message.SetExperience && (message.Level < 1 || message.Level > 99) {
		return ClientMessage{}, fmt.Errorf("skill level must be between 1 and 99")
	}
	if message.Type == MessageDebugSetSkill && message.SetExperience && message.Experience < 0 {
		return ClientMessage{}, fmt.Errorf("skill experience cannot be negative")
	}
	if message.Type == MessageGather && message.SpotID == "" {
		return ClientMessage{}, fmt.Errorf("gathering spot ID is required")
	}
	if message.Type == MessageGather && message.Quantity < 0 {
		return ClientMessage{}, fmt.Errorf("gather quantity cannot be negative")
	}
	if message.Type == MessageBrew {
		if message.Quantity < 0 {
			return ClientMessage{}, fmt.Errorf("brew quantity cannot be negative")
		}
		if len(message.ItemIDs) < 2 || len(message.ItemIDs) > 3 {
			return ClientMessage{}, fmt.Errorf("brewing requires two or three items")
		}
		for _, itemID := range message.ItemIDs {
			if itemID == "" {
				return ClientMessage{}, fmt.Errorf("brewing item IDs cannot be empty")
			}
		}
	}
	if message.Type == MessageAlchemy {
		cancel := message.Quantity == 0 && message.ItemID == "" && !message.Active
		if !cancel && (message.ItemID == "" || message.InventorySlot < 0 || message.Quantity < 1 || message.Quantity > 20 || (!message.Active && message.Quantity != 1)) {
			return ClientMessage{}, fmt.Errorf("invalid Alchemy selection")
		}
	}
	if message.Type == MessageFletch {
		if message.RecipeID == "" {
			return ClientMessage{}, fmt.Errorf("fletching recipe ID is required")
		}
		if message.Quantity < 0 {
			return ClientMessage{}, fmt.Errorf("fletching quantity cannot be negative")
		}
	}
	if message.Type == MessageBankDeposit && message.ItemID == "" {
		return ClientMessage{}, fmt.Errorf("item ID is required")
	}
	if message.Type == MessageBankDeposit && message.InventorySlot < 0 {
		return ClientMessage{}, fmt.Errorf("inventory slot cannot be negative")
	}
	if message.Type == MessageBankWithdraw && message.BankSlot < 0 {
		return ClientMessage{}, fmt.Errorf("bank slot cannot be negative")
	}
	if message.Type == MessageBankWithdraw && message.Quantity < 0 {
		return ClientMessage{}, fmt.Errorf("withdraw quantity cannot be negative")
	}
	if message.Type == MessageMerchantSell && message.InventorySlot < 0 {
		return ClientMessage{}, fmt.Errorf("inventory slot cannot be negative")
	}
	if message.Type == MessageMerchantSell && message.Quantity <= 0 {
		return ClientMessage{}, fmt.Errorf("sale quantity must be positive")
	}
	if message.Type == MessageMerchantBuy && message.ItemID == "" {
		return ClientMessage{}, fmt.Errorf("item ID is required")
	}
	if message.Type == MessageMerchantBuy && message.Quantity <= 0 {
		return ClientMessage{}, fmt.Errorf("purchase quantity must be positive")
	}
	if message.Type == MessageAmmunitionDeposit && message.InventorySlot < 0 {
		return ClientMessage{}, fmt.Errorf("inventory slot cannot be negative")
	}
	if message.Type == MessageAmmunitionWithdraw && message.AmmunitionSlot < 0 {
		return ClientMessage{}, fmt.Errorf("ammunition slot cannot be negative")
	}
	if message.Type == MessageRingDeposit && (message.ItemID == "" || message.InstanceID == "") {
		return ClientMessage{}, fmt.Errorf("ring item and instance IDs are required")
	}
	if message.Type == MessageRingWithdraw && message.RingSlot < 0 {
		return ClientMessage{}, fmt.Errorf("ring slot cannot be negative")
	}
	if message.Type == MessageRuneDeposit && message.InventorySlot < 0 {
		return ClientMessage{}, fmt.Errorf("inventory slot cannot be negative")
	}
	if message.Type == MessageRuneWithdraw && message.RuneSlot < 0 {
		return ClientMessage{}, fmt.Errorf("rune slot cannot be negative")
	}
	return message, nil
}
