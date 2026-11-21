package simulation

import (
	"math"
	"testing"
	"time"
)

func TestSupplyChestsAreSplitAndDoNotOverlap(t *testing.T) {
	wantIDs := map[string]bool{
		TestMeleeChestID: true, TestRangedChestID: true, TestMagicChestID: true,
		TestOresChestID: true, TestWoodcuttingChestID: true, TestToolsChestID: true,
		TestHerbsChestID: true, TestCraftingChestID: true, TestFoodChestID: true,
		TestBossRewardsChestID: true, TestFletchingChestID: true,
		TestSpicesChestID: true, TestSecondariesChestID: true, TestMushroomsChestID: true, TestPotionsChestID: true,
	}
	if len(testSupplyChests) != len(wantIDs) {
		t.Fatalf("test supply chest count = %d, want %d", len(testSupplyChests), len(wantIDs))
	}
	for index, chest := range testSupplyChests {
		if !wantIDs[chest.ID] || chest.Name == "" {
			t.Errorf("unexpected test chest: %+v", chest)
		}
		delete(wantIDs, chest.ID)
		for otherIndex := index + 1; otherIndex < len(testSupplyChests); otherIndex++ {
			other := testSupplyChests[otherIndex]
			dx := chest.Position.X - other.Position.X
			dz := chest.Position.Z - other.Position.Z
			if math.Hypot(dx, dz) <= chest.Range+other.Range {
				t.Errorf("test chests %q and %q have overlapping ranges", chest.ID, other.ID)
			}
		}
	}
}

func TestProductionWorldSnapshotHidesDebugFixtures(t *testing.T) {
	world := NewWorld()
	world.SetDebugContentEnabled(false)
	world.SetTestSupplyChestsEnabled(false)
	snapshot := world.Snapshot()
	if len(snapshot.BankChests) != 1 || snapshot.BankChests[0].ID != StarterBankChestID {
		t.Fatalf("production bank chests = %+v", snapshot.BankChests)
	}
	for _, spot := range snapshot.GatheringSpots {
		if spot.Station == craftingStationDebugSkills {
			t.Fatalf("production gathering spots include debug shrine: %+v", spot)
		}
	}
}

func TestSupplyChestsCanBeEnabledWithoutOtherDebugFixtures(t *testing.T) {
	world := NewWorld()
	world.SetDebugContentEnabled(false)
	world.SetTestSupplyChestsEnabled(true)

	snapshot := world.Snapshot()
	if got, want := len(snapshot.BankChests), 1+len(testSupplyChests); got != want {
		t.Fatalf("bank chest count = %d, want %d", got, want)
	}
	for _, spot := range snapshot.GatheringSpots {
		if spot.Station == craftingStationDebugSkills {
			t.Fatalf("gathering spots include debug shrine: %+v", spot)
		}
	}
}

func TestBankExpansionPricesCompoundTowardFiveMillion(t *testing.T) {
	want := []int{1000, 1700, 2900, 4800, 8000}
	for index, wantCost := range want {
		capacity := BankCapacity + index*BankExpansionSize
		if got := BankExpansionCost(capacity); got != wantCost {
			t.Errorf("BankExpansionCost(%d) = %d, want %d", capacity, got, wantCost)
		}
	}
	if got := BankExpansionCost(MaximumBankCapacity - BankExpansionSize); got != 5_392_600 {
		t.Fatalf("final bank expansion cost = %d, want 5392600", got)
	}
	if got := BankExpansionCost(MaximumBankCapacity); got != 0 {
		t.Fatalf("cost at maximum capacity = %d, want 0", got)
	}
}

func TestPurchaseBankExpansionUsesInventoryAndBankCoins(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatal(err)
	}
	player := world.players["player-one"]
	player.inventory.add(ItemCoins, 600)
	player.bank.add(InventoryItem{ItemID: ItemCoins, Quantity: 400})
	bankRevision := player.bank.revision
	if err := world.PurchaseBankExpansion("player-one", 1); err != nil {
		t.Fatalf("PurchaseBankExpansion() returned an unexpected error: %v", err)
	}
	if player.bank.capacity != 150 || player.inventory.quantity(ItemCoins) != 0 {
		t.Fatalf("state after expansion = capacity %d, inventory %+v", player.bank.capacity, player.inventory)
	}
	if player.bank.revision <= bankRevision {
		t.Fatalf("bank revision after expansion = %d, want greater than %d", player.bank.revision, bankRevision)
	}
	if coins := snapshotBank(player.bank); len(coins.Items) != 0 || coins.NextExpansionCost != 1700 {
		t.Fatalf("bank after expansion = %+v", coins)
	}
}

func TestBankDepositsWholeStackAndWithdrawsRequestedQuantity(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	player := world.players["player-one"]
	player.inventory.add(ItemAirRune, 3)
	initialBankRevision := player.bank.revision

	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, Deposit: true, ItemID: ItemAirRune, InventorySlot: 0,
	}); err != nil {
		t.Fatalf("QueueBankTransfer(deposit) returned an unexpected error: %v", err)
	}
	world.Step(time.Millisecond)
	snapshot := mustPlayer(t, world, "player-one")
	if snapshot.Inventory.itemsQuantity(ItemAirRune) != 0 || len(snapshot.Bank.Items) != 1 || snapshot.Bank.Items[0].Quantity != 3 {
		t.Fatalf("state after deposits = inventory %+v, bank %+v", snapshot.Inventory, snapshot.Bank)
	}
	if snapshot.BankRevision <= initialBankRevision {
		t.Fatalf("bank revision after deposit = %d, want greater than %d", snapshot.BankRevision, initialBankRevision)
	}
	depositRevision := snapshot.BankRevision

	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 2, BankSlot: snapshot.Bank.Items[0].Slot, Quantity: 2,
	}); err != nil {
		t.Fatalf("QueueBankTransfer(withdraw) returned an unexpected error: %v", err)
	}
	world.Step(time.Millisecond)
	snapshot = mustPlayer(t, world, "player-one")
	if snapshot.Inventory.itemsQuantity(ItemAirRune) != 2 || snapshot.Bank.Items[0].Quantity != 1 || snapshot.LastBankSequence != 2 {
		t.Fatalf("state after withdrawal = %+v", snapshot)
	}
	if snapshot.BankRevision <= depositRevision {
		t.Fatalf("bank revision after withdrawal = %d, want greater than %d", snapshot.BankRevision, depositRevision)
	}
}

func TestBankRevisionChangesOnlyAfterSuccessfulMutations(t *testing.T) {
	bank := newEmptyBank()
	initial := bank.revision
	if !bank.add(InventoryItem{ItemID: ItemAirRune, Quantity: 2}) || bank.revision <= initial {
		t.Fatalf("bank revision after add = %d, want greater than %d", bank.revision, initial)
	}
	afterAdd := bank.revision
	if _, removed := bank.removeQuantity(0, 3); removed || bank.revision != afterAdd {
		t.Fatalf("failed removal changed bank revision from %d to %d", afterAdd, bank.revision)
	}
	if _, removed := bank.removeQuantity(0, 1); !removed || bank.revision <= afterAdd {
		t.Fatalf("bank revision after removal = %d, want greater than %d", bank.revision, afterAdd)
	}
}

func TestBankResourceStackHasOneSlotAndIntegerMaximum(t *testing.T) {
	bank := newEmptyBank()
	if !bank.add(InventoryItem{ItemID: ItemAirRune, Quantity: MaximumBankStackQuantity - 1}) ||
		!bank.add(InventoryItem{ItemID: ItemAirRune, Quantity: 1}) {
		t.Fatal("bank rejected a resource stack within its maximum")
	}
	if len(bank.items) != 1 || bank.items[0].Quantity != MaximumBankStackQuantity {
		t.Fatalf("maximum bank stack = %+v", bank.items)
	}
	if bank.add(InventoryItem{ItemID: ItemAirRune, Quantity: 1}) {
		t.Fatal("bank accepted a resource stack above its maximum")
	}
	if len(bank.items) != 1 || bank.items[0].Quantity != MaximumBankStackQuantity {
		t.Fatalf("rejected deposit changed bank stack = %+v", bank.items)
	}
}

func TestBankRejectsInvalidWithdrawQuantityAtomically(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	player := world.players["player-one"]
	player.bank.add(InventoryItem{ItemID: ItemAirRune, Quantity: 3})
	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, BankSlot: 0, Quantity: 4,
	}); err == nil {
		t.Fatal("QueueBankTransfer() error = nil above available quantity")
	}
	if player.inventory.quantity(ItemAirRune) != 0 || player.bank.items[0].Quantity != 3 {
		t.Fatalf("rejected withdrawal changed state: inventory %+v, bank %+v", player.inventory, player.bank)
	}
}

func TestBankSnapshotRejectsResourceSplitAcrossSlots(t *testing.T) {
	_, err := bankFromSnapshot(BankSnapshot{Capacity: BankCapacity, Items: []InventoryItem{
		{Slot: 0, ItemID: ItemAirRune, Quantity: 2},
		{Slot: 1, ItemID: ItemAirRune, Quantity: 3},
	}})
	if err == nil {
		t.Fatal("bankFromSnapshot() error = nil for a resource split across slots")
	}
}

func TestBankDepositsOnlyTheClickedInventoryStack(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	player := world.players["player-one"]
	player.inventory.add(ItemNormalLogs, 15)
	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, Deposit: true, ItemID: ItemNormalLogs, InventorySlot: 1,
	}); err != nil {
		t.Fatalf("QueueBankTransfer() returned an unexpected error: %v", err)
	}
	world.Step(time.Millisecond)
	snapshot := mustPlayer(t, world, "player-one")
	if snapshot.Inventory.itemsQuantity(ItemNormalLogs) != 10 || len(snapshot.Bank.Items) != 1 || snapshot.Bank.Items[0].Quantity != 5 {
		t.Fatalf("state after clicked-stack deposit = inventory %+v, bank %+v", snapshot.Inventory, snapshot.Bank)
	}
}

func TestBankPreservesEquipmentInstanceMetadata(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	player := world.players["player-one"]
	player.inventory.add(string(WeaponBronzeSword), 1)
	item := player.inventory.items[0]
	player.inventory.items[0].Reinforcement = 1

	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, Deposit: true,
		ItemID: item.ItemID, InstanceID: item.InstanceID,
	}); err != nil {
		t.Fatalf("QueueBankTransfer() returned an unexpected error: %v", err)
	}
	world.Step(time.Millisecond)
	snapshot := mustPlayer(t, world, "player-one")
	if len(snapshot.Bank.Items) != 1 || snapshot.Bank.Items[0].InstanceID != item.InstanceID || snapshot.Bank.Items[0].Reinforcement != 1 {
		t.Fatalf("banked equipment = %+v", snapshot.Bank.Items)
	}
}

func TestBankRejectsTransfersOutsideInteractionRange(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", Position{}, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	world.players["player-one"].inventory.add(ItemAirRune, 1)
	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, Deposit: true, ItemID: ItemAirRune,
	}); err == nil {
		t.Fatal("QueueBankTransfer() error = nil outside bank range")
	}
}

func TestBankRejectsEquippedItem(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	player := world.players["player-one"]
	player.inventory.add(string(WeaponBronzeSword), 1)
	item := player.inventory.items[0]
	player.equippedWeapon = WeaponBronzeSword
	player.equippedWeaponInstanceID = item.InstanceID
	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, Deposit: true,
		ItemID: item.ItemID, InstanceID: item.InstanceID,
	}); err == nil {
		t.Fatal("QueueBankTransfer() error = nil for equipped item")
	}
}

func TestBankRejectsTransfersDuringCombat(t *testing.T) {
	world := NewWorld()
	if err := world.AddPlayer("player-one", starterBankChest.Position, 4); err != nil {
		t.Fatalf("AddPlayer() returned an unexpected error: %v", err)
	}
	player := world.players["player-one"]
	player.inventory.add(ItemAirRune, 1)
	player.combatTarget = dummyTargetID
	if err := world.QueueBankTransfer(BankTransferCommand{
		PlayerID: "player-one", Sequence: 1, Deposit: true, ItemID: ItemAirRune,
	}); err == nil {
		t.Fatal("QueueBankTransfer() error = nil during combat")
	}
}

func TestBulkBankDepositsAreSeparateAndAtomic(t *testing.T) {
	w := NewWorld()
	mustAddEmptyPlayer(t, w, "p", starterBankChest.Position)
	p := w.players["p"]
	p.inventory.add(ItemCoins, 99)
	p.inventory.add(ItemBronzeBar, 2)
	p.equippedWeapon = WeaponDagger
	p.equippedWeaponInstanceID = "dagger"
	p.equippedWeaponReinforcement = 2
	p.equippedArmour[ArmourSlotLeftHand] = ItemIronDirk
	p.equippedArmourInstances[ArmourSlotLeftHand] = "dirk"
	p.equippedSpellbook = ItemStandardSpellbook
	p.ringRack.add(ItemRubyRing, 1)
	p.runePouch.add(ItemFocusRune, 10)
	p.ammunitionPouch.add(ItemBronzeBolt, 5)
	p.bank.capacity = 1
	for _, equipment := range []bool{false, true} {
		if err := w.DepositAll("p", 1, equipment); err == nil {
			t.Fatal("partial deposit succeeded")
		}
		if len(p.bank.items) != 0 || len(equippedItems(p)) != 6 || len(p.inventory.items) != 2 {
			t.Fatal("failed deposit mutated state")
		}
	}
	p.bank.capacity = BankCapacity
	if err := w.DepositAll("p", 1, true); err != nil {
		t.Fatal(err)
	}
	if len(p.bank.items) != 6 || len(equippedItems(p)) != 0 || len(p.inventory.items) != 2 {
		t.Fatal("equipment deposit moved wrong contents")
	}
	if err := w.DepositAll("p", 1, false); err == nil {
		t.Fatal("accepted stale deposit")
	}
	if err := w.DepositAll("p", 2, false); err != nil {
		t.Fatal(err)
	}
	if len(p.inventory.items) != 0 || len(p.bank.items) != 8 {
		t.Fatal("inventory deposit failed")
	}
	for _, item := range p.bank.items {
		if item.ItemID == string(WeaponDagger) && (item.InstanceID != "dagger" || item.Reinforcement != 2) {
			t.Fatal("lost instance metadata")
		}
	}
	p.position = Position{}
	if err := w.DepositAll("p", 3, false); err == nil {
		t.Fatal("deposit from outside personal bank range")
	}
}
