package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"runtime"
	"syscall"
	"time"

	"github.com/mywyau/arcana/server/internal/account"
	"github.com/mywyau/arcana/server/internal/character"
	"github.com/mywyau/arcana/server/internal/identity"
	"github.com/mywyau/arcana/server/internal/navigation"
	postgrespersistence "github.com/mywyau/arcana/server/internal/persistence/postgres"
	"github.com/mywyau/arcana/server/internal/serverconfig"
	"github.com/mywyau/arcana/server/internal/serverhealth"
	"github.com/mywyau/arcana/server/internal/servermetrics"
	"github.com/mywyau/arcana/server/internal/simulation"
	httpaccount "github.com/mywyau/arcana/server/internal/transport/httpaccount"
	websockettransport "github.com/mywyau/arcana/server/internal/transport/websocket"
)

const (
	tickInterval     = 50 * time.Millisecond
	snapshotInterval = 100 * time.Millisecond
	metricsInterval  = 30 * time.Second
)

type testSupply struct {
	itemID   string
	quantity int
}

func main() {
	config, err := serverconfig.Load(os.Getenv)
	if err != nil {
		log.Fatal(err)
	}
	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	world := simulation.NewWorldWithPathfinder(navigation.NewPrototypeMap())
	world.SetDebugContentEnabled(config.DebugContentEnabled)
	world.SetTestSupplyChestsEnabled(config.TestSupplyChestsEnabled)
	if err := world.AddStarterToolSpawns(); err != nil {
		log.Fatal(err)
	}
	meleeSupplies := []testSupply{
		{simulation.ItemIronDirk, 1},
		{itemID: string(simulation.WeaponSword), quantity: 1},
		{itemID: string(simulation.WeaponBronzeDagger), quantity: 1},
		{itemID: string(simulation.WeaponIronDagger), quantity: 1},
		{itemID: string(simulation.WeaponSteelDagger), quantity: 1},
		{itemID: string(simulation.WeaponMithrilDagger), quantity: 1},
		{itemID: string(simulation.WeaponAdamantiteDagger), quantity: 1},
		{itemID: string(simulation.WeaponSpear), quantity: 1},
		{itemID: string(simulation.WeaponHalberd), quantity: 1},
		{itemID: string(simulation.WeaponMace), quantity: 1},
		{itemID: string(simulation.WeaponBattleAxe), quantity: 1},
		{itemID: string(simulation.WeaponSteelSword), quantity: 1},
		{itemID: simulation.ItemSwiftHelm, quantity: 1},
		{itemID: simulation.ItemSwiftBody, quantity: 1},
		{itemID: simulation.ItemSwiftBoots, quantity: 1},
		{itemID: simulation.ItemBronzePlate, quantity: 1},
		{itemID: simulation.ItemIronHelm, quantity: 1},
		{itemID: simulation.ItemIronPlate, quantity: 1},
		{itemID: string(simulation.WeaponMithrilSword), quantity: 1},
		{itemID: simulation.ItemMithrilHelm, quantity: 1},
		{itemID: simulation.ItemMithrilPlate, quantity: 1},
		{itemID: simulation.ItemBronzeShield, quantity: 1}, {itemID: simulation.ItemBronzeLegs, quantity: 1},
		{itemID: simulation.ItemBronzeGloves, quantity: 1}, {itemID: simulation.ItemBronzeBoots, quantity: 1},
		{itemID: simulation.ItemIronShield, quantity: 1}, {itemID: simulation.ItemIronLegs, quantity: 1},
		{itemID: simulation.ItemIronGloves, quantity: 1}, {itemID: simulation.ItemIronBoots, quantity: 1},
		{itemID: simulation.ItemSteelHelm, quantity: 1}, {itemID: simulation.ItemSteelPlate, quantity: 1},
		{itemID: simulation.ItemSteelShield, quantity: 1}, {itemID: simulation.ItemSteelLegs, quantity: 1},
		{itemID: simulation.ItemSteelGloves, quantity: 1}, {itemID: simulation.ItemSteelBoots, quantity: 1},
		{itemID: simulation.ItemMithrilShield, quantity: 1}, {itemID: simulation.ItemMithrilLegs, quantity: 1},
		{itemID: simulation.ItemMithrilGloves, quantity: 1}, {itemID: simulation.ItemMithrilBoots, quantity: 1},
		{itemID: simulation.ItemAdamantiteHelm, quantity: 1}, {itemID: simulation.ItemAdamantitePlate, quantity: 1},
		{itemID: simulation.ItemAdamantiteShield, quantity: 1}, {itemID: simulation.ItemAdamantiteLegs, quantity: 1},
		{itemID: simulation.ItemAdamantiteGloves, quantity: 1}, {itemID: simulation.ItemAdamantiteBoots, quantity: 1},
		{itemID: simulation.ItemAmuletFerocity, quantity: 1},
		{itemID: simulation.ItemAmuletFury, quantity: 1},
		{itemID: simulation.ItemVanguardCape, quantity: 1},
	}
	rangedSupplies := []testSupply{
		{string(simulation.WeaponBow), 1}, {string(simulation.WeaponOakShortbow), 1},
		{string(simulation.WeaponWillowShortbow), 1}, {string(simulation.WeaponMapleShortbow), 1},
		{string(simulation.WeaponYewShortbow), 1},
		{simulation.ItemBronzeArrow, 100}, {simulation.ItemIronArrow, 100},
		{simulation.ItemSteelArrow, 100}, {simulation.ItemMithrilArrow, 100}, {simulation.ItemAdamantiteArrow, 100},
		{simulation.ItemHideBuckler, 1},
		{string(simulation.WeaponCrossbow), 1},
		{simulation.ItemBronzeBolt, 100}, {simulation.ItemIronBolt, 100},
		{simulation.ItemSteelBolt, 100}, {simulation.ItemMithrilBolt, 100}, {simulation.ItemAdamantiteBolt, 100},
		{simulation.ItemNoviceRangerHood, 1}, {simulation.ItemNoviceRangerBody, 1},
		{simulation.ItemNoviceRangerGloves, 1}, {simulation.ItemNoviceRangerLegs, 1}, {simulation.ItemNoviceRangerBoots, 1},
		{simulation.ItemScoutHood, 1}, {simulation.ItemScoutBody, 1}, {simulation.ItemScoutGloves, 1}, {simulation.ItemScoutLegs, 1}, {simulation.ItemScoutBoots, 1},
		{simulation.ItemTrackerHood, 1}, {simulation.ItemTrackerBody, 1}, {simulation.ItemTrackerGloves, 1}, {simulation.ItemTrackerLegs, 1}, {simulation.ItemTrackerBoots, 1},
		{simulation.ItemHunterHood, 1}, {simulation.ItemHunterBody, 1}, {simulation.ItemHunterGloves, 1}, {simulation.ItemHunterLegs, 1}, {simulation.ItemHunterBoots, 1},
		{simulation.ItemMarksmanHood, 1}, {simulation.ItemMarksmanBody, 1}, {simulation.ItemMarksmanGloves, 1}, {simulation.ItemMarksmanLegs, 1}, {simulation.ItemMarksmanBoots, 1},
		{simulation.ItemAmuletHawk, 1},
		{simulation.ItemWayfarerCape, 1},
	}
	magicSupplies := []testSupply{
		{simulation.ItemSilverFocus, 1},
		{string(simulation.WeaponWand), 1}, {string(simulation.WeaponMoonspunWand), 1},
		{string(simulation.WeaponStaff), 1}, {string(simulation.WeaponEnchantedStaff), 1}, {string(simulation.WeaponStardewStaff), 1},
		{simulation.ItemStandardSpellbook, 1},
		{simulation.ItemSkinBible, 1}, {simulation.ItemHolyBook, 1},
		{simulation.ItemClericsTome, 1},
		{simulation.ItemAirRune, 50}, {simulation.ItemWaterRune, 50}, {simulation.ItemEarthRune, 50},
		{simulation.ItemFireRune, 50}, {simulation.ItemHolyRune, 50}, {simulation.ItemShadowRune, 50},
		{simulation.ItemFocusRune, 250},
		{simulation.ItemWrathRune, 100}, {simulation.ItemHexRune, 100},
		{simulation.ItemNatureRune, 100}, {simulation.ItemAetherRune, 100},
		{simulation.ItemSpiritRune, 100}, {simulation.ItemVitalRune, 100},
		{simulation.ItemBlankRune, 100},
		{simulation.ItemNoviceRobeHood, 1}, {simulation.ItemNoviceRobeTop, 1},
		{simulation.ItemNoviceRobeGloves, 1}, {simulation.ItemNoviceRobeBottoms, 1}, {simulation.ItemNoviceRobeBoots, 1},
		{simulation.ItemMageRobeHood, 1}, {simulation.ItemMageRobeTop, 1}, {simulation.ItemMageRobeGloves, 1}, {simulation.ItemMageRobeBottoms, 1}, {simulation.ItemMageRobeBoots, 1},
		{simulation.ItemMoonspunHood, 1}, {simulation.ItemMoonspunTop, 1}, {simulation.ItemMoonspunGloves, 1}, {simulation.ItemMoonspunBottoms, 1}, {simulation.ItemMoonspunBoots, 1},
		{simulation.ItemEnchantedHood, 1}, {simulation.ItemEnchantedTop, 1}, {simulation.ItemEnchantedGloves, 1}, {simulation.ItemEnchantedBottoms, 1}, {simulation.ItemEnchantedBoots, 1},
		{simulation.ItemStardewHood, 1}, {simulation.ItemStardewTop, 1}, {simulation.ItemStardewGloves, 1}, {simulation.ItemStardewBottoms, 1}, {simulation.ItemStardewBoots, 1},
		{simulation.ItemAmuletEmbers, 1},
		{simulation.ItemArcanistCape, 1},
	}
	oresSupplies := []testSupply{
		{simulation.ItemCopperOre, 20}, {simulation.ItemTinOre, 20}, {simulation.ItemIronOre, 20},
		{simulation.ItemCoal, 20}, {simulation.ItemMithrilOre, 20}, {simulation.ItemGoldOre, 20},
		{simulation.ItemSilverOre, 20}, {simulation.ItemClay, 20}, {simulation.ItemAdamantiteOre, 20},
		{simulation.ItemUncutSapphire, 10}, {simulation.ItemUncutEmerald, 10},
		{simulation.ItemUncutRuby, 10}, {simulation.ItemUncutDiamond, 10},
		{simulation.ItemUncutOpal, 10}, {simulation.ItemUncutTopaz, 10},
		{simulation.ItemUncutAquamarine, 10},
		{simulation.ItemUncutAmethyst, 10}, {simulation.ItemUncutOnyx, 10},
		{simulation.ItemBronzeBar, 20}, {simulation.ItemIronBar, 20},
		{simulation.ItemMithrilBar, 20}, {simulation.ItemGoldBar, 20},
		{simulation.ItemSteelBar, 20}, {simulation.ItemSilverBar, 20}, {simulation.ItemAdamantiteBar, 20},
	}
	toolsSupplies := []testSupply{
		{simulation.ItemThread, 50}, {simulation.ItemFlax, 25}, {simulation.ItemLeather, 25},
		{simulation.ItemBronzePickaxe, 1}, {simulation.ItemIronPickaxe, 1},
		{simulation.ItemSteelPickaxe, 1}, {simulation.ItemMithrilPickaxe, 1},
		{simulation.ItemBronzeAxe, 1}, {simulation.ItemIronAxe, 1},
		{simulation.ItemSteelAxe, 1}, {simulation.ItemMithrilAxe, 1},
		{simulation.ItemKnife, 1}, {simulation.ItemChisel, 1}, {simulation.ItemSewingNeedle, 1},
		{simulation.ItemTinderbox, 1}, {simulation.ItemHammer, 1},
		{simulation.ItemRingMould, 1},
		{simulation.ItemAmuletMould, 1},
		{simulation.ItemFishingRod, 1}, {simulation.ItemLobsterCage, 1},
	}
	spicesSupplies := []testSupply{
		{simulation.ItemEmberPepper, 25},
		{simulation.ItemCinnamonBark, 25},
		{simulation.ItemStarAnise, 25},
		{simulation.ItemGoldenSaffron, 25},
	}
	herbsSupplies := []testSupply{
		{simulation.ItemSunleaf, 10}, {simulation.ItemMoonleaf, 10},
		{simulation.ItemAshmint, 10}, {simulation.ItemSwiftleaf, 10},
		{simulation.ItemBloodfern, 10}, {simulation.ItemSilverthorn, 10},
		{simulation.ItemStormsage, 10}, {simulation.ItemWitchbloom, 10},
		{simulation.ItemStarwort, 10}, {simulation.ItemWhisperweed, 10},
	}
	secondariesSupplies := []testSupply{
		{simulation.ItemBones, 25},
		{simulation.ItemVialOfWater, 25},
		{simulation.ItemSacredDust, 25}, {simulation.ItemFishOil, 25},
		{simulation.ItemPineResin, 25}, {simulation.ItemPearlscale, 25}, {simulation.ItemHollowMarrow, 25},
	}
	potionsSupplies := []testSupply{
		{simulation.ItemPrayerPotion, 5}, {simulation.ItemMinorHealingPotion, 5}, {simulation.ItemMurkyBrew, 5},
		{simulation.ItemMeleePotion, 5}, {simulation.ItemRangingPotion, 5}, {simulation.ItemMagicPotion, 5},
		{simulation.ItemGreaterMeleePotion, 5}, {simulation.ItemGreaterRangingPotion, 5}, {simulation.ItemGreaterMagicPotion, 5},
		{simulation.ItemMendingDraught, 5}, {simulation.ItemSurefootTonic, 5}, {simulation.ItemGatherersTonic, 5},
	}
	mushroomsSupplies := []testSupply{
		{simulation.ItemGlowcap, 10}, {simulation.ItemEmberel, 10}, {simulation.ItemGhostInk, 10},
		{simulation.ItemMiremane, 10}, {simulation.ItemIronstalk, 10}, {simulation.ItemDreamveil, 10},
		{simulation.ItemBlackTrumpet, 10},
	}
	craftingSupplies := []testSupply{
		{simulation.ItemRubyRing, 1}, {simulation.ItemEmeraldRing, 1},
		{simulation.ItemSapphireRing, 1}, {simulation.ItemDiamondRing, 1},
		{simulation.ItemSapphire, 10}, {simulation.ItemEmerald, 10}, {simulation.ItemRuby, 10}, {simulation.ItemDiamond, 10},
		{simulation.ItemOpal, 10}, {simulation.ItemTopaz, 10}, {simulation.ItemAmethyst, 10}, {simulation.ItemOnyx, 10},
		{simulation.ItemAquamarine, 10},
	}
	fletchingSupplies := []testSupply{
		{simulation.ItemBowstring, 50}, {simulation.ItemFeathers, 200}, {simulation.ItemArrowShafts, 200},
		{simulation.ItemBronzeArrowTips, 200}, {simulation.ItemIronArrowTips, 200},
		{simulation.ItemSteelArrowTips, 200}, {simulation.ItemMithrilArrowTips, 200}, {simulation.ItemAdamantiteArrowTips, 200},
	}
	woodcuttingSupplies := []testSupply{
		{simulation.ItemNormalLogs, 10}, {simulation.ItemOakLogs, 10}, {simulation.ItemWillowLogs, 10},
		{simulation.ItemMapleLogs, 10}, {simulation.ItemYewLogs, 10},
	}
	foodSupplies := []testSupply{
		{simulation.ItemEmberhornCarrot, 10},
		{simulation.ItemFrostveilCabbage, 10},
		{simulation.ItemLanternSquash, 10},
		{simulation.ItemDawncrispApple, 10},
		{simulation.ItemMoondropPear, 10},
		{simulation.ItemDuskplum, 10},
		{simulation.ItemRawMinnow, 10}, {simulation.ItemCookedMinnow, 10},
		{simulation.ItemRawTrout, 10}, {simulation.ItemCookedTrout, 10},
		{simulation.ItemRawSalmon, 10}, {simulation.ItemCookedSalmon, 10},
		{simulation.ItemRawTuna, 10}, {simulation.ItemCookedTuna, 10},
		{simulation.ItemRawLobster, 10}, {simulation.ItemCookedLobster, 10},
	}
	bossRewardSupplies := []testSupply{
		{simulation.ItemCoins, 1000},
		{simulation.ItemRingOfMight, 1},
		{simulation.ItemRingOfMarksmanship, 1},
		{simulation.ItemRingOfSorcery, 1},
		{simulation.ItemTyrantsRing, 1},
		{simulation.ItemRangedTyrantsRing, 1},
		{simulation.ItemMageTyrantsRing, 1},
	}
	debugSupplyGroups := []struct {
		position simulation.Position
		items    []testSupply
	}{
		{simulation.TestMeleeChestPosition, meleeSupplies},
		{simulation.TestRangedChestPosition, rangedSupplies},
		{simulation.TestMagicChestPosition, magicSupplies},
		{simulation.TestOresChestPosition, oresSupplies},
		{simulation.TestWoodcuttingChestPosition, woodcuttingSupplies},
		{simulation.TestFletchingChestPosition, fletchingSupplies},
		{simulation.TestToolsChestPosition, toolsSupplies},
		{simulation.TestHerbsChestPosition, herbsSupplies},
		{simulation.TestSpicesChestPosition, spicesSupplies},
		{simulation.TestSecondariesChestPosition, secondariesSupplies},
		{simulation.TestMushroomsChestPosition, mushroomsSupplies},
		{simulation.TestPotionsChestPosition, potionsSupplies},
		{simulation.TestCraftingChestPosition, craftingSupplies},
		{simulation.TestFoodChestPosition, foodSupplies},
		{simulation.TestBossRewardsPosition, bossRewardSupplies},
	}
	if config.TestSupplyChestsEnabled {
		for _, group := range debugSupplyGroups {
			for _, supply := range group.items {
				if err := world.AddTestSupply(group.position, supply.itemID, supply.quantity); err != nil {
					log.Fatal(err)
				}
			}
		}
	}
	runner, err := simulation.NewRunner(world, tickInterval)
	if err != nil {
		log.Fatal(err)
	}
	performanceMetrics := servermetrics.NewCollector(time.Now())
	runner.SetTickObserver(performanceMetrics.RecordTick)
	var readinessChecker serverhealth.Checker
	var guestIdentities *identity.GuestManager
	var characters character.Repository
	var accountManager *account.Manager
	databaseURL := config.DatabaseURL
	if databaseURL == "" {
		guestIdentities, err = identity.NewGuestManager(identity.NewMemoryGuestRepository())
		if err != nil {
			log.Fatal(err)
		}
		characters = character.NewMemoryRepository()
		accountRepository := account.NewMemoryRepository()
		accountManager, err = account.NewManager(accountRepository, accountRepository)
		if err != nil {
			log.Fatal(err)
		}
		log.Print("DATABASE_URL is not set; guest identities and characters are in memory")
	} else {
		startupCtx, cancelStartup := context.WithTimeout(ctx, 10*time.Second)
		store, openErr := postgrespersistence.Open(startupCtx, databaseURL)
		if openErr != nil {
			cancelStartup()
			log.Fatal(openErr)
		}
		if migrateErr := store.Migrate(startupCtx); migrateErr != nil {
			cancelStartup()
			store.Close()
			log.Fatal(migrateErr)
		}
		cancelStartup()
		defer store.Close()
		readinessChecker = store

		guestIdentities, err = identity.NewGuestManager(store)
		if err != nil {
			log.Fatal(err)
		}
		accountManager, err = account.NewManager(store, store)
		if err != nil {
			log.Fatal(err)
		}
		characters = store
		log.Print("PostgreSQL persistence is enabled")
	}
	handler, err := websockettransport.NewHandlerWithRepositoriesAndOptions(
		world,
		snapshotInterval,
		guestIdentities,
		characters,
		websockettransport.HandlerOptions{
			AllowDebugCommands: config.DebugContentEnabled,
			AllowedOrigins:     config.AllowedOrigins,
			AccountManager:     accountManager,
			RequireAccounts:    !config.GuestAuthenticationEnabled,
			PerformanceMetrics: performanceMetrics,
			VisibilityRadius:   config.VisibilityRadius,
			MaxVisiblePlayers:  config.MaxVisiblePlayers,
		},
	)
	if err != nil {
		log.Fatal(err)
	}
	accountHTTP, err := httpaccount.NewHandlerWithOptions(
		accountManager,
		guestIdentities,
		characters,
		httpaccount.HandlerOptions{TrustProxyHeaders: config.TrustProxyHeaders},
	)
	if err != nil {
		log.Fatal(err)
	}

	mux := http.NewServeMux()
	mux.Handle("/ws", handler)
	accountHTTP.RegisterRoutes(mux)
	mux.Handle("/health", serverhealth.Liveness())
	mux.Handle("/ready", serverhealth.Readiness(readinessChecker))
	server := &http.Server{
		Addr:              config.ListenAddress,
		Handler:           mux,
		ReadHeaderTimeout: 5 * time.Second,
	}

	log.Printf(
		"simulation started in %s mode with a %s tick interval, %s snapshot interval, %.1f visibility radius, and %d visible-player budget (debug content: %t, test supply chests: %t)",
		config.Environment, tickInterval, snapshotInterval, config.VisibilityRadius, config.MaxVisiblePlayers,
		config.DebugContentEnabled, config.TestSupplyChestsEnabled,
	)
	go runner.Run(ctx)
	go reportPerformance(ctx, performanceMetrics, metricsInterval)

	serverErrors := make(chan error, 1)
	go func() {
		serverErrors <- server.ListenAndServe()
	}()
	log.Printf("WebSocket endpoint listening on %s/ws", config.ListenAddress)
	log.Printf("Health endpoints listening on %s/health and /ready", config.ListenAddress)

	select {
	case <-ctx.Done():
	case err := <-serverErrors:
		if !errors.Is(err, http.ErrServerClosed) {
			log.Printf("HTTP server stopped unexpectedly: %v", err)
		}
		stop()
	}

	shutdownCtx, cancelShutdown := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancelShutdown()
	if err := handler.SaveAll(shutdownCtx); err != nil {
		log.Printf("save characters during shutdown: %v", err)
	}
	if err := server.Shutdown(shutdownCtx); err != nil {
		log.Printf("HTTP server shutdown: %v", err)
	}
	log.Printf("simulation stopped after %d ticks", world.Tick())
}

func reportPerformance(ctx context.Context, metrics *servermetrics.Collector, interval time.Duration) {
	ticker := time.NewTicker(interval)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case now := <-ticker.C:
			var memory runtime.MemStats
			runtime.ReadMemStats(&memory)
			window := metrics.SnapshotAndReset(now)
			log.Print(window.Summary(memory.HeapAlloc, uint64(memory.NumGC)))
		}
	}
}
