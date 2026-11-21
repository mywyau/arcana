package postgres

import (
	"context"
	"os"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/mywyau/arcana/server/internal/account"
	"github.com/mywyau/arcana/server/internal/identity"
	"github.com/mywyau/arcana/server/internal/simulation"
)

func TestStoreGuestAndCharacterRoundTrip(t *testing.T) {
	databaseURL := os.Getenv("ARCANA_TEST_DATABASE_URL")
	if databaseURL == "" {
		t.Skip("ARCANA_TEST_DATABASE_URL is not set")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	store, err := Open(ctx, databaseURL)
	if err != nil {
		t.Fatalf("Open() returned an unexpected error: %v", err)
	}
	t.Cleanup(func() {
		if closeErr := store.Close(); closeErr != nil {
			t.Errorf("close integration store: %v", closeErr)
		}
	})
	if err := store.Migrate(ctx); err != nil {
		t.Fatalf("Migrate() returned an unexpected error: %v", err)
	}
	if err := store.Migrate(ctx); err != nil {
		t.Fatalf("second Migrate() returned an unexpected error: %v", err)
	}

	manager, err := identity.NewGuestManager(store)
	if err != nil {
		t.Fatalf("NewGuestManager() returned an unexpected error: %v", err)
	}
	guest, err := manager.Authenticate(ctx, "")
	if err != nil {
		t.Fatalf("create guest identity: %v", err)
	}
	accountID := ""
	t.Cleanup(func() {
		cleanupCtx, cleanupCancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cleanupCancel()
		if accountID != "" {
			if _, cleanupErr := store.database.ExecContext(
				cleanupCtx,
				"DELETE FROM accounts WHERE account_id = $1",
				accountID,
			); cleanupErr != nil {
				t.Errorf("clean up integration account: %v", cleanupErr)
			}
		}
		if _, cleanupErr := store.database.ExecContext(
			cleanupCtx,
			"DELETE FROM guest_identities WHERE player_id = $1",
			guest.PlayerID,
		); cleanupErr != nil {
			t.Errorf("clean up integration guest: %v", cleanupErr)
		}
	})

	want := simulation.DefaultPersistentPlayerState()
	want.Position = simulation.Position{X: 7.5, Y: 3, Z: -2.25}
	want.Health = 73
	want.Prayer = 42
	want.ActivePrayerSet = simulation.PrayerSetWar
	want.EquippedWeapon = simulation.WeaponBow
	want.EquippedWeaponInstanceID = "integration-bow-instance"
	want.EquippedWeaponReinforcement = 1
	want.CombatStyle = simulation.CombatStyleLongRange
	want.Skills = []simulation.PersistentSkillState{{ID: simulation.SkillAttack, Experience: 125}}
	want.Inventory.Items = []simulation.InventoryItem{
		{Slot: 0, ItemID: "coins", Quantity: 3},
	}
	want.Bank.Items = []simulation.InventoryItem{
		{Slot: 0, ItemID: simulation.ItemAirRune, Quantity: 250},
	}
	want.AmmunitionPouch.UnlockedSlots = 4
	want.AmmunitionPouch.Items = []simulation.InventoryItem{
		{Slot: 0, ItemID: simulation.ItemIronArrow, Quantity: 120},
		{Slot: 3, ItemID: simulation.ItemIronBolt, Quantity: 45},
	}
	want.RingRack.Items = []simulation.InventoryItem{
		{Slot: 0, ItemID: simulation.ItemRubyRing, Quantity: 1, InstanceID: "integration-ring-instance"},
	}
	want.RunePouch.Items = []simulation.InventoryItem{
		{Slot: 0, ItemID: simulation.ItemFireRune, Quantity: 75},
	}
	want.RunePouch.UnlockedSlots = 4
	want.ProtectedInventorySlots = []int{0}
	want.ProtectedEquipment = []string{"gear:integration-bow-instance", "gear:integration-ring-instance", "rune:fire_rune"}
	want.EquippedSpellbook = simulation.ItemStandardSpellbook
	if err := store.Save(ctx, guest.PlayerID, want); err != nil {
		t.Fatalf("Save() returned an unexpected error: %v", err)
	}

	secondStore, err := Open(ctx, databaseURL)
	if err != nil {
		t.Fatalf("open second store: %v", err)
	}
	defer secondStore.Close()
	loaded, found, err := secondStore.Load(ctx, guest.PlayerID)
	if err != nil || !found {
		t.Fatalf("Load() = found %t, error %v", found, err)
	}
	if !reflect.DeepEqual(loaded, want) {
		t.Fatalf("loaded state = %+v, want %+v", loaded, want)
	}

	accountID = "account-" + strings.TrimPrefix(guest.PlayerID, "guest-")
	passwordHash, err := account.NewPasswordHasher().Hash("integration-test-password")
	if err != nil {
		t.Fatalf("hash integration password: %v", err)
	}
	wantAccount := account.Account{
		ID:            accountID,
		Email:         accountID + "@example.invalid",
		CharacterName: "Integration Hero",
		PasswordHash:  passwordHash,
		PlayerID:      guest.PlayerID,
	}
	if err := store.CreateAccount(ctx, wantAccount); err != nil {
		t.Fatalf("CreateAccount() returned an unexpected error: %v", err)
	}
	loadedAccount, found, err := secondStore.FindAccountByEmail(ctx, strings.ToUpper(wantAccount.Email))
	if err != nil || !found {
		t.Fatalf("FindAccountByEmail() = found %t, error %v", found, err)
	}
	if !reflect.DeepEqual(loadedAccount, wantAccount) {
		t.Fatalf("loaded account = %+v, want %+v", loadedAccount, wantAccount)
	}
	accountManager, err := account.NewManager(secondStore, secondStore)
	if err != nil {
		t.Fatalf("create account manager: %v", err)
	}
	loggedIn, err := accountManager.Login(ctx, wantAccount.Email, "integration-test-password")
	if err != nil {
		t.Fatalf("Login() returned an unexpected error: %v", err)
	}
	accountSession, err := accountManager.AuthenticateSession(ctx, loggedIn.SessionToken)
	if err != nil || accountSession.PlayerID != guest.PlayerID {
		t.Fatalf("AuthenticateSession() = %+v, error %v", accountSession, err)
	}

	secondManager, err := identity.NewGuestManager(secondStore)
	if err != nil {
		t.Fatalf("create second guest manager: %v", err)
	}
	resumed, err := secondManager.Authenticate(ctx, guest.Token)
	if err != nil {
		t.Fatalf("resume guest identity: %v", err)
	}
	if resumed.PlayerID != guest.PlayerID || resumed.Token != "" {
		t.Fatalf("resumed identity = %+v, want player ID %q", resumed, guest.PlayerID)
	}
}

func TestItemIDMigrationPreservesStoredEquipmentAndRunes(t *testing.T) {
	databaseURL := os.Getenv("ARCANA_TEST_DATABASE_URL")
	if databaseURL == "" {
		t.Skip("ARCANA_TEST_DATABASE_URL is not set")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()
	store, err := Open(ctx, databaseURL)
	if err != nil {
		t.Fatal(err)
	}
	defer store.Close()
	tx, err := store.database.BeginTx(ctx, nil)
	if err != nil {
		t.Fatal(err)
	}
	defer tx.Rollback()

	// Limit the migration to fixture tables on this connection.
	_, err = tx.ExecContext(ctx, `
		SET LOCAL search_path TO pg_temp;
		CREATE TEMP TABLE characters (equipped_weapon text, equipped_weapon_instance_id text);
		CREATE TEMP TABLE character_equipment (item_id text, instance_id text, reinforcement int);
		CREATE TEMP TABLE character_inventory (item_id text, slot int, quantity int);
		CREATE TEMP TABLE character_bank_items (item_id text, slot int, quantity int);
		CREATE TEMP TABLE character_rune_pouch (item_id text UNIQUE, slot int, quantity int);
		CREATE TEMP TABLE character_equipment_protection (equipment_key text PRIMARY KEY);
		INSERT INTO characters VALUES ('sword', 'sword');
		INSERT INTO character_equipment VALUES ('amulet_ferocity', 'instance1', 3);
		INSERT INTO character_inventory VALUES ('sunleaf', 8, 12);
		INSERT INTO character_bank_items VALUES ('dagger', 3, 1);
		INSERT INTO character_rune_pouch VALUES ('dark_rune', 1, 80);
		INSERT INTO character_equipment_protection VALUES ('rune:dark_rune'), ('gear:sword');
	`)
	if err != nil {
		t.Fatal(err)
	}
	migration, err := migrations.ReadFile("migrations/026_item_ids_match_names.sql")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := tx.ExecContext(ctx, string(migration)); err != nil {
		t.Fatal(err)
	}
	var preserved bool
	err = tx.QueryRowContext(ctx, `SELECT
		EXISTS (SELECT FROM characters WHERE equipped_weapon = 'iron_sword' AND equipped_weapon_instance_id = 'sword') AND
		EXISTS (SELECT FROM character_equipment WHERE item_id = 'ruby_amulet' AND instance_id = 'instance1' AND reinforcement = 3) AND
		EXISTS (SELECT FROM character_inventory WHERE item_id = 'dawnpetal' AND slot = 8 AND quantity = 12) AND
		EXISTS (SELECT FROM character_bank_items WHERE item_id = 'bronze_dagger' AND slot = 3 AND quantity = 1) AND
		EXISTS (SELECT FROM character_rune_pouch WHERE item_id = 'shadow_rune' AND slot = 1 AND quantity = 80) AND
		(SELECT count(*) FROM character_equipment_protection WHERE equipment_key IN ('rune:shadow_rune', 'gear:sword')) = 2`).Scan(&preserved)
	if err != nil || !preserved {
		t.Fatalf("item migration preserved fixture data = %t, err = %v", preserved, err)
	}
}
