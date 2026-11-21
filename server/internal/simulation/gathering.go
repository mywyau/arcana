package simulation

import (
	"fmt"
	"sort"
)

const (
	starterFishingSpotID          = "starter_pond"
	starterTroutSpotID            = "trout_pond"
	starterSalmonSpotID           = "salmon_pond"
	starterTunaSpotID             = "tuna_pond"
	starterLobsterSpotID          = "lobster_pond"
	starterCookingRangeID         = "starter_cooking_range"
	starterFurnaceID              = "starter_furnace"
	starterAnvilID                = "starter_anvil"
	gatheringRange                = 2.5
	fishingInterval               = 4
	fishingExperience             = 10
	cookingInterval               = 4
	cookingExperience             = 10
	starterCopperVeinID           = "starter_copper_vein"
	starterTinVeinID              = "starter_tin_vein"
	starterIronVeinID             = "starter_iron_vein"
	starterCoalVeinID             = "starter_coal_vein"
	starterMithrilVeinID          = "starter_mithril_vein"
	starterGoldVeinID             = "starter_gold_vein"
	starterSilverVeinID           = "starter_silver_vein"
	starterClayDepositID          = "starter_clay_deposit"
	starterAdamantiteVeinID       = "starter_adamantite_vein"
	starterNormalTreeID           = "starter_normal_tree"
	starterOakTreeID              = "starter_oak_tree"
	starterWillowTreeID           = "starter_willow_tree"
	starterMapleTreeID            = "starter_maple_tree"
	starterYewTreeID              = "starter_yew_tree"
	starterAgilityObstacleID      = "starter_balance_beam"
	starterPrayerAltarID          = "starter_prayer_altar"
	warPrayerAltarID              = "war_prayer_altar"
	debugSkillShrineID            = "debug_skill_shrine"
	miningInterval                = 4
	miningExperience              = 10
	copperVeinCapacity            = 20
	tinVeinCapacity               = 20
	copperRechargePulses          = 20
	ironVeinCapacity              = 16
	coalVeinCapacity              = 12
	mithrilVeinCapacity           = 8
	goldVeinCapacity              = 10
	silverVeinCapacity            = 12
	clayDepositCapacity           = 20
	adamantiteVeinCapacity        = 6
	normalTreeCapacity            = 10
	oakTreeCapacity               = 8
	willowTreeCapacity            = 8
	mapleTreeCapacity             = 6
	yewTreeCapacity               = 4
	minnowSpotCapacity            = 20
	troutSpotCapacity             = 16
	salmonSpotCapacity            = 14
	tunaSpotCapacity              = 10
	lobsterSpotCapacity           = 8
	minnowRechargePulses          = 18
	troutRechargePulses           = 24
	salmonRechargePulses          = 28
	tunaRechargePulses            = 36
	lobsterRechargePulses         = 48
	renewableRechargeSlowdown     = 2
	agilityObstacleExperience     = 50
	agilityObstacleInterval       = 5
	agilityBeamHalfLength         = 3.25
	agilityEndpointTolerance      = 0.15
	prayerBoneExperience          = 10
	prayerRestoreRecipeID         = "restore_prayer"
	prayerSacrificeBonesID        = "sacrifice_bones"
	prayerAdoptCommonID           = "adopt_common_litany"
	prayerAdoptWarID              = "adopt_war_covenant"
	baseGatheringSuccessChance    = 0.60
	gatheringChancePerLevel       = 0.04
	maximumGatheringSuccessChance = 0.95
)

type craftingStationID string

type timedActionKind uint8

const (
	timedActionUnknown timedActionKind = iota
	timedActionGathering
	timedActionProduction
	timedActionWorldInteraction
)

const (
	craftingStationFishing      craftingStationID = "fishing"
	craftingStationCooking      craftingStationID = "cooking"
	craftingStationSmelting     craftingStationID = "smelting"
	craftingStationForging      craftingStationID = "forging"
	craftingStationPrayer       craftingStationID = "prayer_altar"
	craftingStationRunecrafting craftingStationID = "runecrafting"
	craftingStationDebugSkills  craftingStationID = "debug_skills"
)

type GatheringSpotSnapshot struct {
	ID            string
	Name          string
	Skill         SkillID
	Position      Position
	Range         float64
	RequiredLevel int
	CurrentAmount int
	MaximumAmount int
	Station       craftingStationID
	RecipeID      string
}

type gatheringSpotDefinition struct {
	GatheringSpotSnapshot
	ActionKind            timedActionKind
	RewardItem            string
	RewardQuantity        int
	RewardXP              int64
	Interval              uint64
	Costs                 []ItemCost
	ActiveResult          string
	RewardResult          string
	MissingResult         string
	DepletedResult        string
	RequiredTool          string
	BaseSuccessChance     float64
	SuccessChancePerLevel float64
	MaximumSuccessChance  float64
	UnsuccessfulResult    string
	BonusRewards          []gatheringBonusReward
	RechargePulses        uint64
	NextRecharge          uint64
}

type gatheringBonusReward struct {
	ItemID string
	Chance float64
}

var miningGemRewards = []gatheringBonusReward{
	{ItemID: ItemUncutSapphire, Chance: 0.04},
	{ItemID: ItemUncutEmerald, Chance: 0.02},
	{ItemID: ItemUncutRuby, Chance: 0.01},
	{ItemID: ItemUncutDiamond, Chance: 0.004},
	{ItemID: ItemUncutOpal, Chance: 0.025},
	{ItemID: ItemUncutTopaz, Chance: 0.015},
	{ItemID: ItemUncutAquamarine, Chance: 0.0125},
	{ItemID: ItemUncutAmethyst, Chance: 0.005},
	{ItemID: ItemUncutOnyx, Chance: 0.001},
}

type GatherCommand struct {
	PlayerID   PlayerID
	Sequence   uint64
	SpotID     string
	RecipeID   string
	InstanceID string
	Quantity   int
}

type pendingGather struct {
	command             GatherCommand
	path                []Position
	interactionPosition Position
	completionPosition  Position
	traversal           bool
}

func agilityBeamEndpoints(center Position) (Position, Position) {
	left := center
	left.X -= agilityBeamHalfLength
	right := center
	right.X += agilityBeamHalfLength
	return left, right
}

func newGatheringSpots() map[string]gatheringSpotDefinition {
	spots := map[string]gatheringSpotDefinition{
		// Fishing grounds: spaced far enough apart that each pond reads as its
		// own resource while still forming one obvious testing area.
		starterFishingSpotID: fishingSpot(starterFishingSpotID, "Minnow Pond", Position{X: -55, Z: 22}, ItemRawMinnow, minnowSpotCapacity, minnowRechargePulses),
		starterTroutSpotID:   fishingSpot(starterTroutSpotID, "Trout Pond", Position{X: -43, Z: 22}, ItemRawTrout, troutSpotCapacity, troutRechargePulses),
		starterSalmonSpotID:  fishingSpot(starterSalmonSpotID, "Salmon Pond", Position{X: -31, Z: 22}, ItemRawSalmon, salmonSpotCapacity, salmonRechargePulses),
		starterTunaSpotID:    fishingSpot(starterTunaSpotID, "Tuna Fishing Spot", Position{X: -49, Z: 10}, ItemRawTuna, tunaSpotCapacity, tunaRechargePulses),
		starterLobsterSpotID: fishingSpot(starterLobsterSpotID, "Lobster Fishing Spot", Position{X: -37, Z: 10}, ItemRawLobster, lobsterSpotCapacity, lobsterRechargePulses),
		starterCookingRangeID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: starterCookingRangeID, Name: "Cooking Range", Skill: SkillCooking,
				Position: Position{X: -24, Z: -20}, Range: gatheringRange, RequiredLevel: 1,
				Station: craftingStationCooking,
			},
			ActionKind:   timedActionProduction,
			ActiveResult: "cooking",
		},
		starterFurnaceID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: starterFurnaceID, Name: "Furnace", Skill: SkillSmithing,
				Position: Position{X: 31, Z: -2}, Range: gatheringRange, RequiredLevel: 1,
				Station: craftingStationSmelting,
			},
			ActionKind:   timedActionProduction,
			ActiveResult: "smelting",
		},
		starterAnvilID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: starterAnvilID, Name: "Anvil", Skill: SkillSmithing,
				Position: Position{X: 41, Z: -2}, Range: gatheringRange, RequiredLevel: 1,
				Station: craftingStationForging,
			},
			ActionKind:   timedActionProduction,
			ActiveResult: "forging",
		},
		starterCopperVeinID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: starterCopperVeinID, Name: "Copper Vein", Skill: SkillMining,
				Position: Position{X: 31, Z: 9}, Range: gatheringRange, RequiredLevel: 1,
				CurrentAmount: copperVeinCapacity, MaximumAmount: copperVeinCapacity,
			},
			ActionKind: timedActionGathering,
			RewardItem: ItemCopperOre, RewardQuantity: 1, RewardXP: miningExperience,
			Interval: miningInterval, ActiveResult: "mining", RewardResult: "mined_copper_ore",
			MissingResult: "missing_pickaxe", RequiredTool: ItemBronzePickaxe,
			BaseSuccessChance: baseGatheringSuccessChance, SuccessChancePerLevel: gatheringChancePerLevel,
			MaximumSuccessChance: maximumGatheringSuccessChance, UnsuccessfulResult: "mining_unsuccessful",
			BonusRewards:   append([]gatheringBonusReward(nil), miningGemRewards...),
			RechargePulses: copperRechargePulses,
		},
		starterTinVeinID:     miningVein(starterTinVeinID, "Tin Vein", Position{X: 41, Z: 9}, 1, ItemTinOre, 10, tinVeinCapacity, 10, 4),
		starterIronVeinID:    miningVein(starterIronVeinID, "Iron Vein", Position{X: 51, Z: 9}, 2, ItemIronOre, 16, ironVeinCapacity, 12, 4),
		starterCoalVeinID:    miningVein(starterCoalVeinID, "Coal Vein", Position{X: 31, Z: 19}, 3, ItemCoal, 24, coalVeinCapacity, 16, 5),
		starterMithrilVeinID: miningVein(starterMithrilVeinID, "Mithril Vein", Position{X: 41, Z: 19}, 5, ItemMithrilOre, 40, mithrilVeinCapacity, 24, 6),
		starterGoldVeinID:    miningVein(starterGoldVeinID, "Gold Vein", Position{X: 51, Z: 19}, 4, ItemGoldOre, 32, goldVeinCapacity, 20, 5),
		starterSilverVeinID:  miningVein(starterSilverVeinID, "Silver Vein", Position{X: 31, Z: 29}, 4, ItemSilverOre, 28, silverVeinCapacity, 18, 5),
		starterClayDepositID: miningVein(starterClayDepositID, "Clay Deposit", Position{X: 41, Z: 29}, 1, ItemClay, 8, clayDepositCapacity, 8, 4),
		starterAdamantiteVeinID: miningVein(
			starterAdamantiteVeinID, "Adamantite Vein", Position{X: 51, Z: 29}, 8,
			ItemAdamantiteOre, 60, adamantiteVeinCapacity, 28, 8,
		),
		// Woodcutting grove: two loose rows immediately south of the ponds.
		starterNormalTreeID: woodcuttingTree(starterNormalTreeID, "Tree", Position{X: -55, Z: -5}, 1, ItemNormalLogs, 10, normalTreeCapacity, 8, 4),
		starterOakTreeID:    woodcuttingTree(starterOakTreeID, "Oak Tree", Position{X: -43, Z: -5}, 2, ItemOakLogs, 16, oakTreeCapacity, 12, 5),
		starterWillowTreeID: woodcuttingTree(starterWillowTreeID, "Willow Tree", Position{X: -31, Z: -5}, 3, ItemWillowLogs, 22, willowTreeCapacity, 14, 5),
		starterMapleTreeID:  woodcuttingTree(starterMapleTreeID, "Maple Tree", Position{X: -49, Z: -17}, 5, ItemMapleLogs, 34, mapleTreeCapacity, 18, 6),
		starterYewTreeID:    woodcuttingTree(starterYewTreeID, "Yew Tree", Position{X: -37, Z: -17}, 8, ItemYewLogs, 52, yewTreeCapacity, 24, 7),
		starterAgilityObstacleID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: starterAgilityObstacleID, Name: "Balance Beam", Skill: SkillAgility,
				Position: Position{X: -36, Z: 32}, Range: gatheringRange, RequiredLevel: 1,
			},
			ActionKind: timedActionWorldInteraction,
			RewardXP:   agilityObstacleExperience, Interval: agilityObstacleInterval,
			ActiveResult: "balancing", RewardResult: "completed_agility_obstacle",
		},
		starterPrayerAltarID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: starterPrayerAltarID, Name: "Prayer Altar", Skill: SkillPrayer,
				Position: Position{X: 28, Z: -22}, Range: gatheringRange, RequiredLevel: 1,
				Station: craftingStationPrayer, RecipeID: prayerAdoptCommonID,
			},
			ActionKind: timedActionWorldInteraction,
			Interval:   1, ActiveResult: "praying", RewardResult: "prayer_restored",
		},
		warPrayerAltarID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: warPrayerAltarID, Name: "War Altar", Skill: SkillPrayer,
				Position: Position{X: 40, Z: -22}, Range: gatheringRange, RequiredLevel: 1,
				Station: craftingStationPrayer, RecipeID: prayerAdoptWarID,
			},
			ActionKind: timedActionWorldInteraction,
			Interval:   1, ActiveResult: "praying", RewardResult: "prayer_restored",
		},
		debugSkillShrineID: {
			GatheringSpotSnapshot: GatheringSpotSnapshot{
				ID: debugSkillShrineID, Name: "Test Skill Shrine", Skill: SkillAttack,
				Position: Position{X: 40, Z: -34}, Range: gatheringRange, RequiredLevel: 1,
				Station: craftingStationDebugSkills,
			},
			ActionKind: timedActionWorldInteraction,
		},
	}
	for _, altar := range runecraftingAltars {
		spots[altar.ID] = runecraftingAltar(altar)
	}
	return spots
}

func fishingSpot(id, name string, position Position, recipeID string, capacity int, recharge uint64) gatheringSpotDefinition {
	recipe, exists := fishingRecipes[recipeID]
	if !exists {
		panic(fmt.Sprintf("fishing spot %q uses unknown recipe %q", id, recipeID))
	}
	requiredTool := ItemFishingRod
	missingResult := "missing_fishing_rod"
	if recipeID == ItemRawLobster {
		requiredTool = ItemLobsterCage
		missingResult = "missing_lobster_cage"
	}
	return gatheringSpotDefinition{
		GatheringSpotSnapshot: GatheringSpotSnapshot{
			ID: id, Name: name, Skill: SkillFishing, Position: position, Range: gatheringRange,
			RequiredLevel: recipe.RequiredLevel, Station: craftingStationFishing, RecipeID: recipeID,
			CurrentAmount: capacity, MaximumAmount: capacity,
		},
		ActionKind:   timedActionGathering,
		ActiveResult: "fishing", RequiredTool: requiredTool, MissingResult: missingResult,
		DepletedResult: "fishing_spot_depleted", RechargePulses: recharge,
		BaseSuccessChance: baseGatheringSuccessChance, SuccessChancePerLevel: gatheringChancePerLevel,
		MaximumSuccessChance: maximumGatheringSuccessChance, UnsuccessfulResult: "fishing_unsuccessful",
	}
}

func miningVein(id, name string, position Position, level int, reward string, xp int64, capacity int, recharge, interval uint64) gatheringSpotDefinition {
	bonusRewards := []gatheringBonusReward(nil)
	if reward != ItemClay {
		bonusRewards = append(bonusRewards, miningGemRewards...)
	}
	return gatheringSpotDefinition{
		GatheringSpotSnapshot: GatheringSpotSnapshot{
			ID: id, Name: name, Skill: SkillMining, Position: position, Range: gatheringRange,
			RequiredLevel: level, CurrentAmount: capacity, MaximumAmount: capacity,
		},
		ActionKind: timedActionGathering,
		RewardItem: reward, RewardQuantity: 1, RewardXP: xp, Interval: interval,
		ActiveResult: "mining", RewardResult: "mined_" + reward,
		MissingResult: "missing_pickaxe", RequiredTool: ItemBronzePickaxe,
		RechargePulses:    slowedRenewableRecharge(recharge),
		BaseSuccessChance: baseGatheringSuccessChance, SuccessChancePerLevel: gatheringChancePerLevel,
		MaximumSuccessChance: maximumGatheringSuccessChance, UnsuccessfulResult: "mining_unsuccessful",
		BonusRewards: bonusRewards,
	}
}

func woodcuttingTree(id, name string, position Position, level int, reward string, xp int64, capacity int, recharge, interval uint64) gatheringSpotDefinition {
	return gatheringSpotDefinition{
		GatheringSpotSnapshot: GatheringSpotSnapshot{
			ID: id, Name: name, Skill: SkillWoodcutting, Position: position, Range: gatheringRange,
			RequiredLevel: level, CurrentAmount: capacity, MaximumAmount: capacity,
		},
		ActionKind: timedActionGathering,
		RewardItem: reward, RewardQuantity: 1, RewardXP: xp, Interval: interval,
		ActiveResult: "woodcutting", RewardResult: "chopped_" + reward,
		MissingResult: "missing_axe", DepletedResult: "tree_depleted",
		RequiredTool: ItemBronzeAxe, RechargePulses: slowedRenewableRecharge(recharge),
		BaseSuccessChance: baseGatheringSuccessChance, SuccessChancePerLevel: gatheringChancePerLevel,
		MaximumSuccessChance: maximumGatheringSuccessChance, UnsuccessfulResult: "woodcutting_unsuccessful",
	}
}

func slowedRenewableRecharge(basePulses uint64) uint64 {
	return basePulses * renewableRechargeSlowdown
}

func (w *World) QueueGather(command GatherCommand) error {
	if command.Sequence == 0 {
		return fmt.Errorf("gather sequence must be positive")
	}
	if command.Quantity < 0 || command.Quantity > 10_000 {
		return fmt.Errorf("gather quantity must be between 0 and 10000")
	}
	w.mu.Lock()
	defer w.mu.Unlock()
	spot, exists := w.gatheringSpots[command.SpotID]
	if !exists {
		return fmt.Errorf("gathering spot %q does not exist", command.SpotID)
	}
	player, exists := w.players[command.PlayerID]
	if !exists {
		return fmt.Errorf("player %q does not exist", command.PlayerID)
	}
	if player.defeated {
		return fmt.Errorf("player %q is defeated", command.PlayerID)
	}
	if err := statusActionError(player, statusActionGather, w.combat.pulse); err != nil {
		return err
	}
	if command.Sequence <= player.lastGatherSequence {
		return fmt.Errorf("gather sequence %d is not newer than %d", command.Sequence, player.lastGatherSequence)
	}
	if pending, exists := w.pendingGathering[command.PlayerID]; exists && command.Sequence <= pending.command.Sequence {
		return fmt.Errorf("gather sequence %d is not newer than pending sequence %d", command.Sequence, pending.command.Sequence)
	}
	// Natural resources validate requirements after the authoritative approach.
	// Production stations keep their early validation because selecting a recipe
	// is a separate UI action. Fishing is a direct world interaction, despite
	// using a station ID to select its recipe.
	if spot.Station != "" && spot.Station != craftingStationFishing &&
		SkillLevelForExperience(player.skills[spot.Skill]) < spot.RequiredLevel {
		return fmt.Errorf("%s level %d is required", spot.Skill, spot.RequiredLevel)
	}
	if err := w.validateTimedAction(player, spot, &command); err != nil {
		return err
	}
	if spot.Station == craftingStationForging {
		if _, reinforcement := reinforcementRecipe(command.RecipeID); reinforcement {
			if command.Quantity > 1 {
				return fmt.Errorf("equipment upgrades must be made one at a time")
			}
			command.Quantity = 1
		}
	}
	if usesProductionBatch(spot.Station) && command.Quantity > maximumProductionBatchSize {
		return fmt.Errorf("production quantity cannot exceed %d", maximumProductionBatchSize)
	}
	if command.Quantity > 0 && !usesProductionBatch(spot.Station) {
		return fmt.Errorf("quantity is not supported for gathering spot %q", spot.ID)
	}
	interactionPosition := spot.Position
	completionPosition := spot.Position
	traversal := spot.ID == starterAgilityObstacleID
	approachDistance := spot.Range
	if traversal {
		left, right := agilityBeamEndpoints(spot.Position)
		interactionPosition, completionPosition = left, right
		if distance(player.position, right) < distance(player.position, left) {
			interactionPosition, completionPosition = right, left
		}
		approachDistance = agilityEndpointTolerance
	}
	path := []Position{interactionPosition}
	if distance(player.position, interactionPosition) > approachDistance {
		if err := statusActionError(player, statusActionMove, w.combat.pulse); err != nil {
			return err
		}
	}
	if distance(player.position, interactionPosition) > approachDistance && w.pathfinder != nil {
		var err error
		if traversal {
			path, err = w.pathfinder.FindPath(player.position, interactionPosition)
		} else {
			path, err = w.pathfinder.FindPathWithinRange(player.position, interactionPosition, spot.Range-0.25)
		}
		if err != nil {
			return fmt.Errorf("find gathering path: %w", err)
		}
	}
	if len(path) == 0 {
		return fmt.Errorf("find gathering path: empty path")
	}
	delete(w.pendingMoves, command.PlayerID)
	delete(w.pendingPickups, command.PlayerID)
	delete(w.combat.pendingTargets, command.PlayerID)
	player.autoPickingUp = false
	player.combatTarget = ""
	player.autoApproaching = false
	w.pendingGathering[command.PlayerID] = pendingGather{
		command: command, path: clonePositions(path),
		interactionPosition: interactionPosition,
		completionPosition:  completionPosition,
		traversal:           traversal,
	}
	return nil
}

func (w *World) startPendingGathering() {
	for id, pending := range w.pendingGathering {
		player, exists := w.players[id]
		if !exists || player.defeated {
			delete(w.pendingGathering, id)
			continue
		}
		spot, exists := w.gatheringSpots[pending.command.SpotID]
		if !exists {
			delete(w.pendingGathering, id)
			continue
		}
		player.lastGatherSequence = pending.command.Sequence
		player.gatheringSpot = spot.ID
		player.gatheringRecipe = pending.command.RecipeID
		player.gatheringInstanceID = pending.command.InstanceID
		player.productionBatch = productionBatch{}
		if usesProductionBatch(spot.Station) {
			player.productionBatch = newProductionBatch(pending.command.Quantity)
		}
		player.gatheringInteractionPosition = pending.interactionPosition
		player.gatheringCompletionPosition = pending.completionPosition
		player.gatheringTraversal = pending.traversal
		interval := timedActionInterval(spot, player.gatheringRecipe)
		player.nextGatherPulse = w.combat.pulse + interval
		interactionRange := spot.Range
		if pending.traversal {
			interactionRange = agilityEndpointTolerance
		}
		if distance(player.position, pending.interactionPosition) > interactionRange {
			player.destination = positionPointer(pending.path[len(pending.path)-1])
			player.path = clonePositions(pending.path)
			player.gatheringResult = "approaching"
		} else {
			stopPlayer(player)
			player.gatheringResult = spot.ActiveResult
		}
		player.gatheringRevision++
		delete(w.pendingGathering, id)
	}
}

func (w *World) resolveGatheringActions() {
	w.rechargeGatheringSpots()
	playerIDs := make([]PlayerID, 0, len(w.players))
	for id := range w.players {
		playerIDs = append(playerIDs, id)
	}
	sort.Slice(playerIDs, func(i, j int) bool { return playerIDs[i] < playerIDs[j] })
	for _, id := range playerIDs {
		player := w.players[id]
		if player.defeated {
			clearGathering(player, "")
			continue
		}
		if player.gatheringSpot == "" {
			continue
		}
		spot, exists := w.gatheringSpots[player.gatheringSpot]
		if !exists {
			clearGathering(player, "spot_missing")
			continue
		}
		interactionPosition := spot.Position
		interactionRange := spot.Range
		if player.gatheringTraversal {
			interactionPosition = player.gatheringInteractionPosition
			interactionRange = agilityEndpointTolerance
		}
		if distance(player.position, interactionPosition) > interactionRange {
			if player.destination == nil {
				clearGathering(player, "spot_unreachable")
			}
			continue
		}
		if player.destination != nil {
			stopPlayer(player)
		}
		if player.gatheringTraversal && player.gatheringResult == "approaching" {
			player.gatheringResult = spot.ActiveResult
			player.nextGatherPulse = w.combat.pulse + spot.Interval
			player.gatheringRevision++
			continue
		}
		if SkillLevelForExperience(player.skills[spot.Skill]) < spot.RequiredLevel {
			clearGathering(player, fmt.Sprintf("requires_%s_level_%d", spot.Skill, spot.RequiredLevel))
			continue
		}
		// Resolve tool requirements at the resource so the approach remains a
		// valid server-driven route even when the player lacks the tool.
		if spot.RequiredTool != "" {
			if _, found := gatheringToolBonus(player, spot.RequiredTool); !found {
				if requirement, owned := unmetGatheringToolRequirement(player, spot.RequiredTool); owned {
					clearGathering(player, fmt.Sprintf("requires_%s_level_%d", requirement.Skill, requirement.Level))
				} else {
					clearGathering(player, spot.MissingResult)
				}
				continue
			}
		}
		if w.combat.pulse < player.nextGatherPulse {
			if spot.Station == craftingStationFishing && player.gatheringResult == "approaching" {
				player.gatheringResult = spot.ActiveResult
				player.gatheringRevision++
			}
			continue
		}
		switch spot.ActionKind {
		case timedActionGathering:
			w.resolveRenewableGathering(player, spot)
		case timedActionProduction:
			w.resolveProductionAction(player, spot)
		case timedActionWorldInteraction:
			w.resolveWorldInteraction(player, spot)
		default:
			clearGathering(player, "action_kind_missing")
		}
	}
}

func (w *World) rechargeGatheringSpots() {
	for id, spot := range w.gatheringSpots {
		if spot.MaximumAmount <= 0 || spot.CurrentAmount >= spot.MaximumAmount || spot.RechargePulses == 0 || spot.NextRecharge == 0 {
			continue
		}
		for spot.CurrentAmount < spot.MaximumAmount && w.combat.pulse >= spot.NextRecharge {
			spot.CurrentAmount++
			spot.NextRecharge += spot.RechargePulses
		}
		if spot.CurrentAmount >= spot.MaximumAmount {
			spot.NextRecharge = 0
		}
		w.gatheringSpots[id] = spot
	}
}

func cloneInventory(inventory inventoryState) inventoryState {
	return inventoryState{
		capacity: inventory.capacity,
		items:    append([]InventoryItem(nil), inventory.items...),
		revision: inventory.revision,
	}
}

func clearGathering(player *playerState, result string) {
	if player == nil {
		return
	}
	changed := player.gatheringSpot != "" || player.gatheringResult != result || player.nextGatherPulse != 0
	player.gatheringSpot = ""
	player.gatheringRecipe = ""
	player.gatheringInstanceID = ""
	player.productionBatch = productionBatch{}
	player.gatheringInteractionPosition = Position{}
	player.gatheringCompletionPosition = Position{}
	player.gatheringTraversal = false
	player.nextGatherPulse = 0
	player.gatheringResult = result
	if changed {
		player.gatheringRevision++
	}
}

func (w *World) gatheringSpotSnapshots() []GatheringSpotSnapshot {
	spots := make([]GatheringSpotSnapshot, 0, len(w.gatheringSpots))
	for _, spot := range w.gatheringSpots {
		if !w.debugContentEnabled && spot.Station == craftingStationDebugSkills {
			continue
		}
		spots = append(spots, spot.GatheringSpotSnapshot)
	}
	sort.Slice(spots, func(i, j int) bool { return spots[i].ID < spots[j].ID })
	return spots
}
