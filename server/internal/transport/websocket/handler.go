package websockettransport

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"math"
	"net/http"
	"sync"
	"time"

	"github.com/coder/websocket"

	"github.com/mywyau/arcana/server/internal/account"
	"github.com/mywyau/arcana/server/internal/character"
	chatservice "github.com/mywyau/arcana/server/internal/chat"
	"github.com/mywyau/arcana/server/internal/identity"
	"github.com/mywyau/arcana/server/internal/protocol"
	"github.com/mywyau/arcana/server/internal/servermetrics"
	"github.com/mywyau/arcana/server/internal/simulation"
)

const (
	connectionReadLimit          = 4 * 1024
	playerSpeed                  = simulation.DefaultPlayerMovementSpeed
	writeTimeout                 = 2 * time.Second
	authenticationTimeout        = 5 * time.Second
	characterSaveTimeout         = 2 * time.Second
	characterSaveInterval        = 30 * time.Second
	disconnectedLogoutDelay      = 2 * time.Minute
	connectionReplacementTimeout = 5 * time.Second
	DefaultVisibilityRadius      = 40.0
	DefaultMaxVisiblePlayers     = 100
	localChatRadius              = 30.0
)

var errAccountRequired = errors.New("an account is required to enter this world")
var errIncompatibleClient = errors.New("this client is incompatible with the server; update required")
var errHTTPAccountRequired = errors.New("email and password authentication must use the account HTTP API")

type Handler struct {
	world                   *simulation.World
	snapshotInterval        time.Duration
	guestIdentities         *identity.GuestManager
	accounts                *account.Manager
	chat                    *chatservice.Service
	characters              character.Repository
	characterSaveInterval   time.Duration
	disconnectedLogoutDelay time.Duration
	allowDebug              bool
	allowGuests             bool
	metrics                 *servermetrics.Collector
	visibilityRadius        float64
	maxVisiblePlayers       int
	acceptOptions           websocket.AcceptOptions
	activeMu                sync.Mutex
	activeClients           map[simulation.PlayerID]*activeClient
	publicFrameMu           sync.Mutex
	publicFrame             *simulation.Snapshot
	publicInterest          *interestIndex
	publicFrameBuiltAt      time.Time
	pendingLogoutMu         sync.Mutex
	pendingLogouts          map[simulation.PlayerID]*pendingLogout
}

type pendingLogout struct {
	timer *time.Timer
}

type activeClient struct {
	replaced  chan struct{}
	done      chan struct{}
	responses chan<- outboundResponse
	cancel    context.CancelFunc
}

type HandlerOptions struct {
	AllowDebugCommands bool
	AllowedOrigins     []string
	AccountManager     *account.Manager
	RequireAccounts    bool
	PerformanceMetrics *servermetrics.Collector
	VisibilityRadius   float64
	MaxVisiblePlayers  int
}

type outboundResponse struct {
	message    protocol.ServerMessage
	closeAfter bool
}

type outboundWriterResult struct {
	err         error
	closeAfter  bool
	closeStatus websocket.StatusCode
	closeReason string
}

func NewHandler(world *simulation.World, snapshotInterval time.Duration) (*Handler, error) {
	return NewHandlerWithOptions(
		world, snapshotInterval, HandlerOptions{AllowDebugCommands: true},
	)
}

func NewHandlerWithOptions(
	world *simulation.World,
	snapshotInterval time.Duration,
	options HandlerOptions,
) (*Handler, error) {
	guestIdentities, err := identity.NewGuestManager(identity.NewMemoryGuestRepository())
	if err != nil {
		return nil, err
	}
	return NewHandlerWithRepositoriesAndOptions(
		world,
		snapshotInterval,
		guestIdentities,
		character.NewMemoryRepository(),
		options,
	)
}

func NewHandlerWithGuestManager(
	world *simulation.World,
	snapshotInterval time.Duration,
	guestIdentities *identity.GuestManager,
) (*Handler, error) {
	return NewHandlerWithRepositories(
		world,
		snapshotInterval,
		guestIdentities,
		character.NewMemoryRepository(),
	)
}

func NewHandlerWithRepositories(
	world *simulation.World,
	snapshotInterval time.Duration,
	guestIdentities *identity.GuestManager,
	characters character.Repository,
) (*Handler, error) {
	return NewHandlerWithRepositoriesAndOptions(
		world, snapshotInterval, guestIdentities, characters,
		HandlerOptions{AllowDebugCommands: true},
	)
}

func NewHandlerWithRepositoriesAndOptions(
	world *simulation.World,
	snapshotInterval time.Duration,
	guestIdentities *identity.GuestManager,
	characters character.Repository,
	options HandlerOptions,
) (*Handler, error) {
	if world == nil {
		return nil, fmt.Errorf("world is required")
	}
	if snapshotInterval <= 0 {
		return nil, fmt.Errorf("snapshot interval must be positive")
	}
	if guestIdentities == nil {
		return nil, fmt.Errorf("guest identity manager is required")
	}
	if characters == nil {
		return nil, fmt.Errorf("character repository is required")
	}
	visibilityRadius := options.VisibilityRadius
	if visibilityRadius == 0 {
		visibilityRadius = DefaultVisibilityRadius
	}
	if math.IsNaN(visibilityRadius) || math.IsInf(visibilityRadius, 0) || visibilityRadius < 0 {
		return nil, fmt.Errorf("visibility radius must be finite and positive")
	}
	maxVisiblePlayers := options.MaxVisiblePlayers
	if maxVisiblePlayers == 0 {
		maxVisiblePlayers = DefaultMaxVisiblePlayers
	}
	if maxVisiblePlayers < 0 {
		return nil, fmt.Errorf("maximum visible players must be positive")
	}
	accountManager := options.AccountManager
	if accountManager == nil {
		accountRepository := account.NewMemoryRepository()
		var err error
		accountManager, err = account.NewManager(accountRepository, accountRepository)
		if err != nil {
			return nil, err
		}
	}
	return &Handler{
		world: world, snapshotInterval: snapshotInterval,
		guestIdentities: guestIdentities, accounts: accountManager, characters: characters,
		chat:                    chatservice.NewService(),
		characterSaveInterval:   characterSaveInterval,
		disconnectedLogoutDelay: disconnectedLogoutDelay,
		allowDebug:              options.AllowDebugCommands,
		allowGuests:             !options.RequireAccounts,
		metrics:                 options.PerformanceMetrics,
		visibilityRadius:        visibilityRadius,
		maxVisiblePlayers:       maxVisiblePlayers,
		acceptOptions: websocket.AcceptOptions{
			OriginPatterns: append([]string(nil), options.AllowedOrigins...),
		},
		activeClients:  make(map[simulation.PlayerID]*activeClient),
		pendingLogouts: make(map[simulation.PlayerID]*pendingLogout),
	}, nil
}

func (h *Handler) ServeHTTP(response http.ResponseWriter, request *http.Request) {
	connection, err := websocket.Accept(response, request, &h.acceptOptions)
	if err != nil {
		return
	}
	defer connection.CloseNow()
	connection.SetReadLimit(connectionReadLimit)

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	authentication, err := h.authenticate(ctx, connection)
	if err != nil {
		code := "authentication_failed"
		clientError := errors.New("authentication unavailable")
		if errors.Is(err, identity.ErrInvalidGuestToken) {
			code = "invalid_guest_token"
			clientError = identity.ErrInvalidGuestToken
		} else if errors.Is(err, account.ErrInvalidSession) {
			code = "invalid_account_session"
			clientError = account.ErrInvalidSession
		} else if errors.Is(err, account.ErrInvalidCredentials) {
			code = "invalid_credentials"
			clientError = account.ErrInvalidCredentials
		} else if errors.Is(err, errAccountRequired) {
			code = "account_required"
			clientError = errAccountRequired
		} else if errors.Is(err, errIncompatibleClient) {
			code = "incompatible_client"
			clientError = errIncompatibleClient
		} else if errors.Is(err, errHTTPAccountRequired) {
			code = "account_http_required"
			clientError = errHTTPAccountRequired
		} else {
			log.Printf("authenticate WebSocket connection: %v", err)
		}
		_ = h.writeMessage(ctx, connection, errorMessage(code, clientError))
		closeReason := "authentication failed"
		if errors.Is(err, errIncompatibleClient) {
			closeReason = "incompatible client"
		}
		_ = connection.Close(websocket.StatusPolicyViolation, closeReason)
		return
	}
	playerID := simulation.PlayerID(authentication.PlayerID)
	responses := make(chan outboundResponse, 8)
	environmentRefreshes := make(chan struct{}, 1)
	client, previous := h.claimActiveClient(playerID, responses, cancel)
	immediateDeparture := false
	defer func() {
		if h.isActiveClient(playerID, client) && h.world.HasPlayerOrPending(playerID) {
			if immediateDeparture {
				h.cancelPendingLogout(playerID)
				h.removeCharacterNow(playerID)
			} else {
				h.scheduleDelayedLogout(playerID)
			}
		}
		h.releaseActiveClient(playerID, client)
	}()
	if previous != nil {
		select {
		case <-previous.done:
		case <-time.After(connectionReplacementTimeout):
			_ = h.writeMessage(ctx, connection, errorMessage(
				"connection_replacement_failed",
				errors.New("the previous connection did not close in time"),
			))
			_ = connection.Close(websocket.StatusInternalError, "replacement timed out")
			return
		}
	}
	if isClientReplaced(client) {
		h.closeReplacedClient(ctx, connection)
		return
	}
	h.cancelPendingLogout(playerID)
	if !h.world.ResumePlayer(playerID) {
		if h.world.HasPlayerOrPending(playerID) {
			h.waitForPlayerDeparture(playerID)
		}
		characterState, found, loadErr := h.characters.Load(ctx, string(playerID))
		if loadErr != nil {
			log.Printf("load character %s: %v", playerID, loadErr)
			_ = h.writeMessage(ctx, connection, errorMessage(
				"character_load_failed",
				errors.New("could not load character"),
			))
			_ = connection.Close(websocket.StatusInternalError, "could not load character")
			return
		}
		if !found {
			characterState = simulation.DefaultPersistentPlayerState()
			if saveErr := h.saveCharacterState(ctx, playerID, characterState); saveErr != nil {
				log.Printf("create character %s: %v", playerID, saveErr)
				_ = h.writeMessage(ctx, connection, errorMessage(
					"character_save_failed",
					errors.New("could not create character"),
				))
				_ = connection.Close(websocket.StatusInternalError, "could not create character")
				return
			}
		}
		if joinErr := h.world.QueueJoinWithPersistentState(playerID, characterState, playerSpeed); joinErr != nil {
			log.Printf("join character %s: %v", playerID, joinErr)
			_ = connection.Close(websocket.StatusInternalError, "could not join world")
			return
		}
	}

	if err := h.writeMessage(ctx, connection, protocol.ServerMessage{
		Type:              protocol.MessageWelcome,
		PlayerID:          string(playerID),
		GuestToken:        authentication.GuestToken,
		SessionToken:      authentication.SessionToken,
		AccountEmail:      authentication.AccountEmail,
		CharacterName:     authentication.CharacterName,
		ProductionRecipes: productionRecipeMessages(simulation.ProductionRecipeCatalog()),
		Spellbooks:        spellbookCatalogMessages(simulation.SpellbookCatalog()),
		Spells:            spellCatalogMessages(simulation.SpellCatalog()),
		Prayers:           prayerCatalogMessages(simulation.PrayerCatalog()),
		PrayerSets:        prayerSetCatalogMessages(simulation.PrayerSetCatalog()),
		SkillGuide:        skillGuideMessages(simulation.SkillGuideCatalog()),
	}); err != nil {
		return
	}
	go h.readCommands(
		ctx, cancel, connection, playerID, authentication.CharacterName,
		authentication.SessionToken, responses, environmentRefreshes,
	)
	outbound := newOutboundQueue()
	defer outbound.close()
	writerDone := make(chan outboundWriterResult, 1)
	go h.writeOutbound(ctx, connection, outbound, string(playerID), writerDone)

	ticker := time.NewTicker(h.snapshotInterval)
	defer ticker.Stop()
	saveTicker := time.NewTicker(h.characterSaveInterval)
	defer saveTicker.Stop()
	environmentSchedule := newEnvironmentSchedule(environmentSnapshotInterval)
	environmentDefinitions := environmentDefinitionState{}
	replaced := client.replaced

	for {
		select {
		case <-ctx.Done():
			return
		case <-replaced:
			replaced = nil
			if !outbound.enqueueReliable(queuedOutbound{
				message: errorMessage(
					"session_replaced",
					errors.New("this character was logged in from another client"),
				),
				closeAfter: true, closeStatus: websocket.StatusPolicyViolation, closeReason: "session replaced",
			}) {
				return
			}
		case response := <-responses:
			if !outbound.enqueueReliable(queuedOutbound{
				message: response.message, closeAfter: response.closeAfter,
				closeStatus: websocket.StatusNormalClosure, closeReason: "logged out",
			}) {
				if h.metrics != nil {
					h.metrics.RecordSlowClientDisconnect()
				}
				log.Printf("disconnect slow client %s: reliable outbound queue is full", playerID)
				return
			}
		case result := <-writerDone:
			if result.closeAfter {
				immediateDeparture = result.closeStatus == websocket.StatusNormalClosure
				_ = connection.Close(result.closeStatus, result.closeReason)
			} else if errors.Is(result.err, context.DeadlineExceeded) {
				if h.metrics != nil {
					h.metrics.RecordSlowClientDisconnect()
				}
				log.Printf("disconnect slow client %s: WebSocket write exceeded %s", playerID, writeTimeout)
			}
			return
		case <-environmentRefreshes:
			environmentSchedule.request()
		case <-ticker.C:
			now := time.Now()
			includeEnvironment := environmentSchedule.due(now)
			publicFrame, publicInterest, built, buildDuration := h.sharedPublicFrame(now)
			privatePlayer, hasPrivatePlayer := h.world.Player(playerID)
			var privatePlayerPointer *simulation.PlayerSnapshot
			if hasPrivatePlayer {
				privatePlayerPointer = &privatePlayer
			}
			queryStartedAt := time.Now()
			visibleFrame, candidateEntities, visibleEntities := filterSnapshotForPlayerWithIndexOptionsAndBudget(
				*publicFrame, publicInterest, playerID, privatePlayerPointer, h.visibilityRadius,
				includeEnvironment, h.maxVisiblePlayers,
			)
			queryDuration := time.Since(queryStartedAt)
			includeEnvironmentDefinitions := environmentDefinitions.shouldInclude(
				visibleFrame, includeEnvironment,
			)
			message := protocol.ServerMessage{
				Type: protocol.MessageSnapshot,
				Snapshot: snapshotMessageWithPrivateEnvironmentOptions(
					visibleFrame, playerID, privatePlayerPointer, includeEnvironment,
					includeEnvironmentDefinitions,
				),
			}
			if h.metrics != nil {
				h.metrics.RecordInterestQuery(
					queryDuration, candidateEntities, visibleEntities, includeEnvironment,
				)
			}
			if h.metrics != nil && built {
				h.metrics.RecordSnapshot(buildDuration, servermetrics.EntityCounts{
					Players: len(publicFrame.Players), Targets: len(publicFrame.Targets),
					Drops: len(publicFrame.Drops), Fires: len(publicFrame.Fires),
					GatheringSpots: len(publicFrame.GatheringSpots),
				})
			}
			if outbound.replaceSnapshot(message, now) && h.metrics != nil {
				h.metrics.RecordSnapshotReplacement()
			}
		case <-saveTicker.C:
			h.saveCharacter(playerID)
		}
	}
}

func skillGuideMessages(entries []simulation.SkillGuideEntrySnapshot) []protocol.SkillGuideEntrySnapshot {
	messages := make([]protocol.SkillGuideEntrySnapshot, 0, len(entries))
	for _, entry := range entries {
		messages = append(messages, protocol.SkillGuideEntrySnapshot{
			ID: entry.ID, Skill: string(entry.Skill), Category: entry.Category,
			Action: entry.Action, Name: entry.Name, RequiredLevel: entry.RequiredLevel,
		})
	}
	return messages
}

func (h *Handler) writeOutbound(
	ctx context.Context,
	connection *websocket.Conn,
	queue *outboundQueue,
	localPlayerID string,
	done chan<- outboundWriterResult,
) {
	deltaTracker := newSnapshotDeltaTracker()
	for {
		queued, ok := queue.next(ctx)
		if !ok {
			return
		}
		if queued.replaceable && queued.message.Snapshot != nil {
			deltaStats := deltaTracker.apply(queued.message.Snapshot, localPlayerID, queued.createdAt)
			deltaTracker.applyPrivateState(queued.message.Snapshot, localPlayerID, deltaStats.Full)
			if h.metrics != nil {
				h.metrics.RecordSnapshotDelta(
					deltaStats.Full,
					deltaStats.PlayerUpdates,
					deltaStats.TargetUpdates,
					deltaStats.PlayerRemovals,
					deltaStats.TargetRemovals,
				)
			}
		}
		if err := h.writeMessage(ctx, connection, queued.message); err != nil {
			done <- outboundWriterResult{err: err}
			return
		}
		if queued.closeAfter {
			done <- outboundWriterResult{
				closeAfter:  true,
				closeStatus: queued.closeStatus,
				closeReason: queued.closeReason,
			}
			return
		}
	}
}

// sharedPublicFrame builds at most one immutable public world frame per
// network interval. Connection goroutines only read the returned snapshot;
// their private player state is attached while constructing the wire message.
func (h *Handler) sharedPublicFrame(now time.Time) (*simulation.Snapshot, *interestIndex, bool, time.Duration) {
	h.publicFrameMu.Lock()
	defer h.publicFrameMu.Unlock()
	if h.publicFrame != nil && now.Sub(h.publicFrameBuiltAt) < h.snapshotInterval {
		return h.publicFrame, h.publicInterest, false, 0
	}
	startedAt := time.Now()
	frame := h.world.PublicSnapshot()
	interest := buildInterestIndex(frame, interestCellSize)
	buildDuration := time.Since(startedAt)
	h.publicFrame = &frame
	h.publicInterest = interest
	h.publicFrameBuiltAt = now
	return h.publicFrame, h.publicInterest, true, buildDuration
}

func productionRecipeMessages(recipes []simulation.ProductionRecipeSnapshot) []protocol.ProductionRecipeSnapshot {
	messages := make([]protocol.ProductionRecipeSnapshot, 0, len(recipes))
	for _, recipe := range recipes {
		message := protocol.ProductionRecipeSnapshot{
			Station: recipe.Station, Group: recipe.Group, ID: recipe.ID, Name: recipe.Name,
			RequiredLevel: recipe.RequiredLevel, RewardItem: recipe.RewardItem,
			RewardQuantity: recipe.RewardQuantity, RewardXP: recipe.RewardXP, Interval: recipe.Interval,
			RequiredTool: recipe.RequiredTool,
			Costs:        make([]protocol.ItemCost, 0, len(recipe.Costs)),
		}
		for _, cost := range recipe.Costs {
			message.Costs = append(message.Costs, protocol.ItemCost{ItemID: cost.ItemID, Quantity: cost.Quantity})
		}
		messages = append(messages, message)
	}
	return messages
}

func spellbookCatalogMessages(books []simulation.SpellbookCatalogSnapshot) []protocol.SpellbookCatalogSnapshot {
	messages := make([]protocol.SpellbookCatalogSnapshot, 0, len(books))
	for _, book := range books {
		messages = append(messages, protocol.SpellbookCatalogSnapshot{
			ID: book.ID, Name: book.Name, EquipmentItemID: book.EquipmentItemID,
		})
	}
	return messages
}

func spellCatalogMessages(spells []simulation.SpellCatalogSnapshot) []protocol.SpellCatalogSnapshot {
	messages := make([]protocol.SpellCatalogSnapshot, 0, len(spells))
	for _, spell := range spells {
		message := protocol.SpellCatalogSnapshot{
			ID: spell.ID, BookID: spell.BookID, Name: spell.Name, IconID: spell.IconID,
			CastMode: spell.CastMode, TargetType: spell.TargetType, EffectType: spell.EffectType,
			Element: spell.Element, RequiredMagicLevel: spell.RequiredMagicLevel,
			BasePower: spell.BasePower, AccuracyBonus: spell.AccuracyBonus, Range: spell.Range,
			DamageVariance: spell.DamageVariance, AttackInterval: spell.AttackInterval,
			Costs: make([]protocol.ItemCost, 0, len(spell.Costs)),
		}
		for _, cost := range spell.Costs {
			message.Costs = append(message.Costs, protocol.ItemCost{ItemID: cost.ItemID, Quantity: cost.Quantity})
		}
		messages = append(messages, message)
	}
	return messages
}

func prayerCatalogMessages(prayers []simulation.PrayerCatalogSnapshot) []protocol.PrayerCatalogSnapshot {
	messages := make([]protocol.PrayerCatalogSnapshot, 0, len(prayers))
	for _, prayer := range prayers {
		messages = append(messages, protocol.PrayerCatalogSnapshot{
			ID: prayer.ID, Name: prayer.Name, RequiredLevel: prayer.RequiredLevel,
			MeleeDamageBonus: prayer.MeleeDamageBonus, RangedDamageBonus: prayer.RangedDamageBonus,
			MagicDamageBonus: prayer.MagicDamageBonus, HealthRegeneration: prayer.HealthRegeneration,
			MeleeHitChanceBonus:  prayer.MeleeHitChanceBonus,
			RangedHitChanceBonus: prayer.RangedHitChanceBonus, MagicHitChanceBonus: prayer.MagicHitChanceBonus,
			DamageReduction: prayer.DamageReduction,
			MeleeProtection: prayer.MeleeProtection, RangedProtection: prayer.RangedProtection,
			MagicProtection:          prayer.MagicProtection,
			EmergencyHealthThreshold: prayer.EmergencyHealthThreshold,
			EmergencyHealFraction:    prayer.EmergencyHealFraction, EmergencyPrayerCost: prayer.EmergencyPrayerCost,
			DeathBurstDamageFraction: prayer.DeathBurstDamageFraction, DeathBurstRadius: prayer.DeathBurstRadius,
			DodgeBonus: prayer.DodgeBonus, DrainAmount: prayer.DrainAmount,
			DrainIntervalPulses:  prayer.DrainIntervalPulses,
			DrainIntervalSeconds: prayer.DrainIntervalSeconds,
			ExclusiveGroup:       prayer.ExclusiveGroup,
		})
	}
	return messages
}

func prayerSetCatalogMessages(sets []simulation.PrayerSetCatalogSnapshot) []protocol.PrayerSetCatalogSnapshot {
	messages := make([]protocol.PrayerSetCatalogSnapshot, 0, len(sets))
	for _, set := range sets {
		messages = append(messages, protocol.PrayerSetCatalogSnapshot{
			ID: set.ID, Name: set.Name, PrayerIDs: append([]string(nil), set.PrayerIDs...),
		})
	}
	return messages
}

func (h *Handler) saveCharacter(playerID simulation.PlayerID) {
	player, found := h.world.Player(playerID)
	if !found {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), characterSaveTimeout)
	defer cancel()
	if err := h.saveCharacterState(ctx, playerID, simulation.PersistentStateFromSnapshot(player)); err != nil {
		log.Printf("save character %s: %v", playerID, err)
	}
}

func (h *Handler) saveCharacterState(
	ctx context.Context,
	playerID simulation.PlayerID,
	state simulation.PersistentPlayerState,
) error {
	startedAt := time.Now()
	err := h.characters.Save(ctx, string(playerID), state)
	if h.metrics != nil {
		h.metrics.RecordSave(time.Since(startedAt), err)
	}
	return err
}

// SaveAll writes the durable state of every active player. It is used during
// graceful server shutdown in addition to periodic and disconnect saves.
func (h *Handler) SaveAll(ctx context.Context) error {
	var saveErrors []error
	for _, player := range h.world.Snapshot().Players {
		if err := h.saveCharacterState(
			ctx,
			player.ID,
			simulation.PersistentStateFromSnapshot(player),
		); err != nil {
			saveErrors = append(saveErrors, fmt.Errorf("save character %s: %w", player.ID, err))
		}
	}
	return errors.Join(saveErrors...)
}

type authenticatedIdentity struct {
	PlayerID      string
	GuestToken    string
	SessionToken  string
	AccountEmail  string
	CharacterName string
}

func (h *Handler) claimActiveClient(
	playerID simulation.PlayerID,
	responses chan<- outboundResponse,
	cancel context.CancelFunc,
) (*activeClient, *activeClient) {
	client := &activeClient{
		replaced: make(chan struct{}), done: make(chan struct{}),
		responses: responses, cancel: cancel,
	}
	h.activeMu.Lock()
	previous := h.activeClients[playerID]
	h.activeClients[playerID] = client
	if previous != nil {
		close(previous.replaced)
	}
	if h.metrics != nil {
		h.metrics.SetConnections(len(h.activeClients))
	}
	h.activeMu.Unlock()
	return client, previous
}

func (h *Handler) isActiveClient(playerID simulation.PlayerID, client *activeClient) bool {
	h.activeMu.Lock()
	defer h.activeMu.Unlock()
	return h.activeClients[playerID] == client
}

func (h *Handler) releaseActiveClient(playerID simulation.PlayerID, client *activeClient) {
	h.activeMu.Lock()
	if h.activeClients[playerID] == client {
		delete(h.activeClients, playerID)
	}
	close(client.done)
	if h.metrics != nil {
		h.metrics.SetConnections(len(h.activeClients))
	}
	h.activeMu.Unlock()
}

func (h *Handler) scheduleDelayedLogout(playerID simulation.PlayerID) {
	_ = h.world.QueueSuspend(playerID)
	h.saveCharacter(playerID)

	h.pendingLogoutMu.Lock()
	defer h.pendingLogoutMu.Unlock()
	if current := h.pendingLogouts[playerID]; current != nil {
		current.timer.Stop()
	}
	pending := &pendingLogout{}
	pending.timer = time.AfterFunc(h.disconnectedLogoutDelay, func() {
		h.completeDelayedLogout(playerID, pending)
	})
	h.pendingLogouts[playerID] = pending
}

func (h *Handler) cancelPendingLogout(playerID simulation.PlayerID) bool {
	h.pendingLogoutMu.Lock()
	defer h.pendingLogoutMu.Unlock()
	pending := h.pendingLogouts[playerID]
	if pending == nil {
		return false
	}
	delete(h.pendingLogouts, playerID)
	pending.timer.Stop()
	return true
}

func (h *Handler) completeDelayedLogout(playerID simulation.PlayerID, pending *pendingLogout) {
	h.pendingLogoutMu.Lock()
	if h.pendingLogouts[playerID] != pending {
		h.pendingLogoutMu.Unlock()
		return
	}
	// Hold the logout lock through saving and queuing removal so a reconnect
	// either cancels the delay first or observes a character that is leaving.
	h.saveCharacter(playerID)
	_ = h.world.QueueLeave(playerID)
	delete(h.pendingLogouts, playerID)
	h.pendingLogoutMu.Unlock()
	h.waitForPlayerDeparture(playerID)
}

func (h *Handler) removeCharacterNow(playerID simulation.PlayerID) {
	h.saveCharacter(playerID)
	_ = h.world.QueueLeave(playerID)
	h.waitForPlayerDeparture(playerID)
}

func (h *Handler) waitForPlayerDeparture(playerID simulation.PlayerID) {
	deadline := time.Now().Add(connectionReplacementTimeout)
	for time.Now().Before(deadline) {
		if !h.world.HasPlayerOrPending(playerID) {
			return
		}
		time.Sleep(h.snapshotInterval)
	}
}

func isClientReplaced(client *activeClient) bool {
	select {
	case <-client.replaced:
		return true
	default:
		return false
	}
}

func (h *Handler) closeReplacedClient(ctx context.Context, connection *websocket.Conn) {
	_ = h.writeMessage(ctx, connection, errorMessage(
		"session_replaced",
		errors.New("this character was logged in from another client"),
	))
	_ = connection.Close(websocket.StatusPolicyViolation, "session replaced")
}

func (h *Handler) authenticate(ctx context.Context, connection *websocket.Conn) (authenticatedIdentity, error) {
	authCtx, cancel := context.WithTimeout(ctx, authenticationTimeout)
	defer cancel()
	_, data, err := connection.Read(authCtx)
	if err != nil {
		return authenticatedIdentity{}, fmt.Errorf("read authentication: %w", err)
	}
	message, err := protocol.DecodeClientMessage(data)
	if err != nil {
		return authenticatedIdentity{}, err
	}
	if message.Type != protocol.MessageAuthenticate {
		return authenticatedIdentity{}, fmt.Errorf("authentication must be the first message")
	}
	if message.ProtocolVersion != protocol.CurrentVersion {
		return authenticatedIdentity{}, errIncompatibleClient
	}
	usesSession := message.SessionToken != ""
	usesCredentials := message.Email != "" || message.Password != ""
	usesGuest := message.GuestToken != ""
	methodCount := 0
	for _, used := range []bool{usesSession, usesCredentials, usesGuest} {
		if used {
			methodCount++
		}
	}
	if methodCount > 1 || (usesCredentials && (message.Email == "" || message.Password == "")) {
		return authenticatedIdentity{}, fmt.Errorf("provide exactly one authentication method")
	}
	if usesCredentials {
		return authenticatedIdentity{}, errHTTPAccountRequired
	}
	if usesSession {
		value, err := h.accounts.AuthenticateSession(ctx, message.SessionToken)
		if err != nil {
			return authenticatedIdentity{}, err
		}
		return authenticatedIdentity{
			PlayerID: value.PlayerID, SessionToken: message.SessionToken,
			AccountEmail: value.Email, CharacterName: value.CharacterName,
		}, nil
	}
	if !h.allowGuests {
		return authenticatedIdentity{}, errAccountRequired
	}
	guestIdentity, err := h.guestIdentities.Authenticate(ctx, message.GuestToken)
	if err != nil {
		return authenticatedIdentity{}, err
	}
	return authenticatedIdentity{PlayerID: guestIdentity.PlayerID, GuestToken: guestIdentity.Token}, nil
}

func (h *Handler) readCommands(
	ctx context.Context,
	cancel context.CancelFunc,
	connection *websocket.Conn,
	playerID simulation.PlayerID,
	characterName string,
	currentSessionToken string,
	responses chan<- outboundResponse,
	environmentRefreshes chan<- struct{},
) {
	defer cancel()
	if characterName == "" {
		characterName = "Guest"
	}

	for {
		_, data, err := connection.Read(ctx)
		if err != nil {
			return
		}

		message, err := protocol.DecodeClientMessage(data)
		if err != nil {
			sendResponse(ctx, responses, errorMessage("invalid_message", err))
			continue
		}

		rejectionCode := "command_rejected"
		switch message.Type {
		case protocol.MessageAuthenticate:
			rejectionCode = "invalid_message"
			err = fmt.Errorf("connection is already authenticated")
		case protocol.MessageRegisterAccount:
			rejectionCode = "invalid_message"
			err = errors.New("account registration must use the account HTTP API")
		case protocol.MessageLogoutAccount:
			rejectionCode = "account_logout_failed"
			if currentSessionToken == "" {
				err = errors.New("this connection is not logged in")
			} else {
				err = h.accounts.Logout(ctx, currentSessionToken)
				if err == nil {
					currentSessionToken = ""
					sendFinalResponse(ctx, responses, protocol.ServerMessage{
						Type: protocol.MessageAccountLoggedOut,
					})
				}
			}
		case protocol.MessageSendChat:
			rejectionCode = "chat_rejected"
			var chatMessage chatservice.Message
			chatMessage, err = h.chat.Submit(
				string(playerID), characterName, message.Channel, message.Text,
			)
			if err == nil {
				h.broadcastLocalChat(playerID, chatMessage)
			}
		case protocol.MessageMoveTo:
			destination := simulation.Position{
				X: message.Destination.X,
				Y: message.Destination.Y,
				Z: message.Destination.Z,
			}
			err = h.world.QueueMove(simulation.MoveCommand{
				PlayerID:    playerID,
				Sequence:    message.Sequence,
				Destination: destination,
			})
		case protocol.MessageEngageTarget:
			rejectionCode = "action_rejected"
			err = h.world.QueueTarget(simulation.TargetCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				TargetID: message.TargetID,
			})
		case protocol.MessageDisengage:
			rejectionCode = "action_rejected"
			err = h.world.QueueTarget(simulation.TargetCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
			})
		case protocol.MessageEquipItem:
			rejectionCode = "equipment_rejected"
			err = h.world.QueueEquip(simulation.EquipCommand{
				PlayerID:   playerID,
				Sequence:   message.Sequence,
				ItemID:     simulation.WeaponID(message.ItemID),
				InstanceID: message.InstanceID,
			})
		case protocol.MessageUnequipItem:
			rejectionCode = "equipment_rejected"
			err = h.world.QueueUnequip(simulation.UnequipCommand{
				PlayerID:   playerID,
				Sequence:   message.Sequence,
				ItemID:     message.ItemID,
				InstanceID: message.InstanceID,
			})
		case protocol.MessageCombatStyle:
			rejectionCode = "combat_style_rejected"
			err = h.world.QueueCombatStyle(simulation.CombatStyleCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				Style:    simulation.CombatStyleID(message.CombatStyle),
			})
		case protocol.MessageExperienceLock:
			rejectionCode = "experience_lock_rejected"
			err = h.world.QueueExperienceLock(simulation.ExperienceLockCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				Locked:   message.Active,
			})
		case protocol.MessageDebugSetSkill:
			rejectionCode = "debug_skill_rejected"
			if !h.allowDebug {
				err = fmt.Errorf("debug commands are disabled")
			} else {
				err = h.world.QueueDebugSetSkill(simulation.DebugSetSkillCommand{
					PlayerID:      playerID,
					Sequence:      message.Sequence,
					Skill:         simulation.SkillID(message.SkillID),
					Level:         message.Level,
					Experience:    message.Experience,
					SetExperience: message.SetExperience,
				})
			}
		case protocol.MessageSetPrayer:
			rejectionCode = "prayer_rejected"
			err = h.world.QueuePrayer(simulation.PrayerCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				PrayerID: simulation.PrayerID(message.PrayerID),
				Active:   message.Active,
			})
		case protocol.MessageSetSpell:
			rejectionCode = "spell_rejected"
			err = h.world.QueueSpell(simulation.SpellCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				SpellID:  simulation.SpellID(message.SpellID),
			})
		case protocol.MessageAlchemy:
			rejectionCode = "alchemy_rejected"
			err = h.world.QueueAlchemy(playerID, message.Sequence, message.InventorySlot, message.ItemID, message.InstanceID, message.Quantity, message.Active)
		case protocol.MessageCutGem:
			rejectionCode = "gem_cut_rejected"
			err = h.world.CutGem(playerID, message.Sequence, message.ItemID)
		case protocol.MessageLightFire:
			rejectionCode = "firemaking_rejected"
			err = h.world.LightFire(playerID, message.Sequence, message.ItemID)
		case protocol.MessagePickupItem:
			rejectionCode = "pickup_rejected"
			err = h.world.QueuePickup(simulation.PickupCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				DropID:   message.DropID,
			})
		case protocol.MessageDropItem:
			rejectionCode = "drop_rejected"
			err = h.world.QueueDropItem(simulation.DropItemCommand{
				PlayerID:      playerID,
				Sequence:      message.Sequence,
				ItemID:        message.ItemID,
				InstanceID:    message.InstanceID,
				InventorySlot: message.DropSlot,
			})
		case protocol.MessageMoveInventoryItem:
			rejectionCode = "inventory_move_rejected"
			err = h.world.QueueMoveInventoryItem(simulation.MoveInventoryItemCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				FromSlot: message.FromSlot,
				ToSlot:   message.ToSlot,
			})
		case protocol.MessageSetDeathProtection:
			rejectionCode = "death_protection_rejected"
			err = h.world.QueueSetDeathProtection(simulation.SetDeathProtectionCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				Slots:    message.InventorySlots, Equipped: message.EquipmentKeys,
			})
		case protocol.MessageConsumeItem:
			rejectionCode = "consume_rejected"
			err = h.world.QueueConsumeItem(simulation.ConsumeItemCommand{
				PlayerID:      playerID,
				Sequence:      message.Sequence,
				ItemID:        message.ItemID,
				InventorySlot: message.InventorySlot,
			})
		case protocol.MessageBrew:
			rejectionCode = "brew_rejected"
			err = h.world.QueueBrew(simulation.BrewCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				ItemIDs:  message.ItemIDs,
				Quantity: message.Quantity,
			})
		case protocol.MessageFletch:
			rejectionCode = "fletch_rejected"
			err = h.world.QueueFletch(simulation.FletchCommand{
				PlayerID: playerID,
				Sequence: message.Sequence,
				RecipeID: message.RecipeID,
				Quantity: message.Quantity,
			})
		case protocol.MessageGather:
			rejectionCode = "gather_rejected"
			err = h.world.QueueGather(simulation.GatherCommand{
				PlayerID:   playerID,
				Sequence:   message.Sequence,
				SpotID:     message.SpotID,
				RecipeID:   message.RecipeID,
				InstanceID: message.InstanceID,
				Quantity:   message.Quantity,
			})
		case protocol.MessageBankDeposit:
			rejectionCode = "bank_rejected"
			err = h.world.QueueBankTransfer(simulation.BankTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, Deposit: true,
				ItemID: message.ItemID, InstanceID: message.InstanceID, InventorySlot: message.InventorySlot,
			})
		case protocol.MessageBankWithdraw:
			rejectionCode = "bank_rejected"
			err = h.world.QueueBankTransfer(simulation.BankTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, BankSlot: message.BankSlot, Quantity: message.Quantity,
			})
		case protocol.MessageBankDepositInventory, protocol.MessageBankDepositEquipment:
			rejectionCode = "bank_rejected"
			err = h.world.DepositAll(playerID, message.Sequence, message.Type == protocol.MessageBankDepositEquipment)
		case protocol.MessageBankExpand:
			rejectionCode = "bank_rejected"
			err = h.world.PurchaseBankExpansion(playerID, message.Sequence)
		case protocol.MessageMerchantSell:
			rejectionCode = "merchant_rejected"
			err = h.world.QueueMerchantSale(simulation.MerchantSellCommand{
				PlayerID: playerID, Sequence: message.Sequence,
				InventorySlot: message.InventorySlot, Quantity: message.Quantity,
			})
		case protocol.MessageMerchantBuy:
			rejectionCode = "merchant_rejected"
			err = h.world.QueueMerchantPurchase(simulation.MerchantBuyCommand{
				PlayerID: playerID, Sequence: message.Sequence,
				ItemID: message.ItemID, InstanceID: message.InstanceID, Quantity: message.Quantity,
			})
		case protocol.MessageAmmunitionDeposit:
			rejectionCode = "ammunition_rejected"
			err = h.world.QueueAmmunitionTransfer(simulation.AmmunitionTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, Deposit: true, InventorySlot: message.InventorySlot,
			})
		case protocol.MessageAmmunitionWithdraw:
			rejectionCode = "ammunition_rejected"
			err = h.world.QueueAmmunitionTransfer(simulation.AmmunitionTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, PouchSlot: message.AmmunitionSlot,
			})
		case protocol.MessageRingDeposit:
			rejectionCode = "ring_rejected"
			err = h.world.QueueRingTransfer(simulation.RingTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, Deposit: true,
				ItemID: message.ItemID, InstanceID: message.InstanceID,
			})
		case protocol.MessageRingWithdraw:
			rejectionCode = "ring_rejected"
			err = h.world.QueueRingTransfer(simulation.RingTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, RackSlot: message.RingSlot,
			})
		case protocol.MessageRuneDeposit:
			rejectionCode = "rune_rejected"
			err = h.world.QueueRuneTransfer(simulation.RuneTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, Deposit: true, InventorySlot: message.InventorySlot,
			})
		case protocol.MessageRuneWithdraw:
			rejectionCode = "rune_rejected"
			err = h.world.QueueRuneTransfer(simulation.RuneTransferCommand{
				PlayerID: playerID, Sequence: message.Sequence, PouchSlot: message.RuneSlot,
			})
		}
		if err != nil {
			sendResponse(ctx, responses, errorMessage(rejectionCode, err))
		} else if commandMayChangeEnvironment(message.Type) {
			select {
			case environmentRefreshes <- struct{}{}:
			default:
			}
		}
	}
}

func (h *Handler) broadcastLocalChat(senderID simulation.PlayerID, message chatservice.Message) {
	sender, found := h.world.Player(senderID)
	if !found {
		return
	}
	frame, index, _, _ := h.sharedPublicFrame(time.Now())
	candidates := frame.Players
	if index != nil {
		candidateFrame, _ := index.candidateSnapshot(*frame, sender, localChatRadius, false)
		candidates = candidateFrame.Players
	}

	recipients := make(map[simulation.PlayerID]struct{}, len(candidates)+1)
	recipients[senderID] = struct{}{}
	radiusSquared := localChatRadius * localChatRadius
	for _, candidate := range candidates {
		if positionWithinRadius(sender.Position, candidate.Position, radiusSquared) {
			recipients[candidate.ID] = struct{}{}
		}
	}

	wireMessage := protocol.ServerMessage{
		Type: protocol.MessageChat,
		Chat: &protocol.ChatMessage{
			ID: message.ID, Channel: message.Channel,
			SenderID: message.SenderID, SenderName: message.SenderName,
			Text: message.Text, SentAtUnixMS: message.SentAt.UnixMilli(),
		},
	}
	type destination struct {
		responses chan<- outboundResponse
		cancel    context.CancelFunc
	}
	destinations := make([]destination, 0, len(recipients))
	h.activeMu.Lock()
	for playerID := range recipients {
		if client := h.activeClients[playerID]; client != nil {
			destinations = append(destinations, destination{client.responses, client.cancel})
		}
	}
	h.activeMu.Unlock()
	for _, destination := range destinations {
		select {
		case destination.responses <- outboundResponse{message: wireMessage}:
		default:
			// Reliable events must not accumulate without bound behind a stalled
			// connection. The client can reconnect cleanly instead.
			destination.cancel()
		}
	}
}

func (h *Handler) writeMessage(ctx context.Context, connection *websocket.Conn, message protocol.ServerMessage) error {
	encodeStartedAt := time.Now()
	payload, err := json.Marshal(message)
	if h.metrics != nil {
		kind := servermetrics.PayloadOther
		if message.Type == protocol.MessageSnapshot && message.Snapshot != nil {
			kind = servermetrics.PayloadRealtimeSnapshot
			if message.Snapshot.EnvironmentIncluded {
				kind = servermetrics.PayloadEnvironmentSnapshot
			}
			if err == nil {
				h.metrics.RecordSnapshotPayload(len(payload), message.Snapshot.FullReconciliation)
			}
		}
		h.metrics.RecordEncoding(time.Since(encodeStartedAt), len(payload), kind)
	}
	if err != nil {
		return err
	}
	writeCtx, cancel := context.WithTimeout(ctx, writeTimeout)
	defer cancel()
	writeStartedAt := time.Now()
	err = connection.Write(writeCtx, websocket.MessageText, payload)
	if h.metrics != nil {
		h.metrics.RecordWrite(time.Since(writeStartedAt), err)
	}
	return err
}

func sendResponse(ctx context.Context, responses chan<- outboundResponse, message protocol.ServerMessage) {
	select {
	case responses <- outboundResponse{message: message}:
	case <-ctx.Done():
	}
}

func sendFinalResponse(ctx context.Context, responses chan<- outboundResponse, message protocol.ServerMessage) {
	select {
	case responses <- outboundResponse{message: message, closeAfter: true}:
	case <-ctx.Done():
	}
}

func errorMessage(code string, err error) protocol.ServerMessage {
	return protocol.ServerMessage{
		Type: protocol.MessageError,
		Error: &protocol.ErrorMessage{
			Code:    code,
			Message: err.Error(),
		},
	}
}

func snapshotMessage(snapshot simulation.Snapshot, localPlayerID simulation.PlayerID) *protocol.WorldSnapshot {
	var privatePlayer *simulation.PlayerSnapshot
	for index := range snapshot.Players {
		if snapshot.Players[index].ID == localPlayerID {
			privatePlayer = &snapshot.Players[index]
			break
		}
	}
	return snapshotMessageWithPrivate(snapshot, localPlayerID, privatePlayer)
}

func snapshotMessageWithPrivate(
	snapshot simulation.Snapshot,
	localPlayerID simulation.PlayerID,
	privatePlayer *simulation.PlayerSnapshot,
) *protocol.WorldSnapshot {
	return snapshotMessageWithPrivateOptions(snapshot, localPlayerID, privatePlayer, true)
}

func snapshotMessageWithPrivateOptions(
	snapshot simulation.Snapshot,
	localPlayerID simulation.PlayerID,
	privatePlayer *simulation.PlayerSnapshot,
	includeEnvironment bool,
) *protocol.WorldSnapshot {
	return snapshotMessageWithPrivateEnvironmentOptions(
		snapshot, localPlayerID, privatePlayer, includeEnvironment, includeEnvironment,
	)
}

func snapshotMessageWithPrivateEnvironmentOptions(
	snapshot simulation.Snapshot,
	localPlayerID simulation.PlayerID,
	privatePlayer *simulation.PlayerSnapshot,
	includeEnvironment bool,
	includeEnvironmentDefinitions bool,
) *protocol.WorldSnapshot {
	message := &protocol.WorldSnapshot{
		Tick:                           snapshot.Tick,
		ActionPulse:                    snapshot.ActionPulse,
		EnvironmentIncluded:            includeEnvironment,
		EnvironmentDefinitionsIncluded: includeEnvironmentDefinitions,
		Targets:                        make([]protocol.TargetSnapshot, 0, len(snapshot.Targets)),
		CombatEvents:                   make([]protocol.CombatEvent, 0, len(snapshot.CombatEvents)),
		Players:                        make([]protocol.PlayerSnapshot, 0, len(snapshot.Players)),
	}
	if includeEnvironment {
		message.Drops = make([]protocol.DropSnapshot, 0, len(snapshot.Drops))
		message.Fires = make([]protocol.FireSnapshot, 0, len(snapshot.Fires))
		message.GatheringSpotStates = make([]protocol.GatheringSpotStateSnapshot, 0, len(snapshot.GatheringSpots))
		message.MerchantStocks = make([]protocol.MerchantStockStateSnapshot, 0, len(snapshot.Merchants))
	}
	if includeEnvironmentDefinitions {
		message.GatheringSpots = make([]protocol.GatheringSpotSnapshot, 0, len(snapshot.GatheringSpots))
		message.BankChests = make([]protocol.BankChestSnapshot, 0, len(snapshot.BankChests))
		message.Merchants = make([]protocol.MerchantSnapshot, 0, len(snapshot.Merchants))
	}
	for _, target := range snapshot.Targets {
		message.Targets = append(message.Targets, targetSnapshotMessage(target))
	}
	if includeEnvironment {
		for _, drop := range snapshot.Drops {
			message.Drops = append(message.Drops, protocol.DropSnapshot{
				ID:            drop.ID,
				Position:      protocol.Position{X: drop.Position.X, Y: drop.Position.Y, Z: drop.Position.Z},
				ItemID:        drop.ItemID,
				Quantity:      drop.Quantity,
				InstanceID:    drop.InstanceID,
				Reinforcement: drop.Reinforcement,
				Infinite:      drop.Infinite,
			})
		}
		for _, fire := range snapshot.Fires {
			message.Fires = append(message.Fires, protocol.FireSnapshot{
				ID: fire.ID, LogItem: fire.LogItem,
				Position: protocol.Position{X: fire.Position.X, Y: fire.Position.Y, Z: fire.Position.Z},
			})
		}
	}
	for _, event := range snapshot.CombatEvents {
		message.CombatEvents = append(message.CombatEvents, protocol.CombatEvent{
			ID:       event.ID,
			Pulse:    event.Pulse,
			Type:     string(event.Type),
			SourceID: event.SourceID,
			TargetID: event.TargetID,
			Amount:   event.Amount,
			SpellID:  string(event.SpellID),
		})
	}
	if includeEnvironmentDefinitions {
		for _, spot := range snapshot.GatheringSpots {
			message.GatheringSpots = append(message.GatheringSpots, protocol.GatheringSpotSnapshot{
				ID: spot.ID, Name: spot.Name, Skill: string(spot.Skill),
				Position: protocol.Position{X: spot.Position.X, Y: spot.Position.Y, Z: spot.Position.Z},
				Range:    spot.Range, RequiredLevel: spot.RequiredLevel,
				CurrentAmount: spot.CurrentAmount, MaximumAmount: spot.MaximumAmount,
				Station: string(spot.Station), RecipeID: spot.RecipeID,
			})
		}
		for _, chest := range snapshot.BankChests {
			message.BankChests = append(message.BankChests, protocol.BankChestSnapshot{
				ID: chest.ID, Name: chest.Name,
				Position: protocol.Position{X: chest.Position.X, Y: chest.Position.Y, Z: chest.Position.Z},
				Range:    chest.Range,
			})
		}
		for _, merchant := range snapshot.Merchants {
			message.Merchants = append(message.Merchants, protocol.MerchantSnapshot{
				ID: merchant.ID, Name: merchant.Name,
				Position: protocol.Position{X: merchant.Position.X, Y: merchant.Position.Y, Z: merchant.Position.Z},
				Range:    merchant.Range,
			})
		}
	}
	if includeEnvironment {
		for _, spot := range snapshot.GatheringSpots {
			message.GatheringSpotStates = append(message.GatheringSpotStates, protocol.GatheringSpotStateSnapshot{
				ID: spot.ID, CurrentAmount: spot.CurrentAmount, MaximumAmount: spot.MaximumAmount,
			})
		}
		for _, merchant := range snapshot.Merchants {
			stock := make([]protocol.MerchantStockSnapshot, 0, len(merchant.Stock))
			for _, item := range merchant.Stock {
				stock = append(stock, protocol.MerchantStockSnapshot{
					ItemID: item.ItemID, Quantity: item.Quantity,
					InstanceID: item.InstanceID, Reinforcement: item.Reinforcement,
					BuyPrice: item.BuyPrice,
				})
			}
			message.MerchantStocks = append(message.MerchantStocks, protocol.MerchantStockStateSnapshot{
				ID: merchant.ID, Stock: stock,
			})
		}
	}
	for _, player := range snapshot.Players {
		privateState := player
		if privatePlayer != nil && privatePlayer.ID == player.ID {
			privateState = *privatePlayer
		}
		playerMessage := publicPlayerMessage(player)
		if player.ID == localPlayerID && privatePlayer != nil && privatePlayer.ID == player.ID {
			populateLocalPlayerMessage(&playerMessage, privateState)
			populatePrivatePlayerMessage(&playerMessage, privateState)
			playerMessage.LastDropSequence = privateState.LastDropSequence
			playerMessage.LastInventoryMoveSequence = privateState.LastInventoryMoveSequence
			playerMessage.ProtectedInventorySlots = append([]int(nil), privateState.ProtectedInventorySlots...)
			playerMessage.LastDeathProtectionSequence = privateState.LastDeathProtectionSequence
			playerMessage.LastAlchemySequence = privateState.LastAlchemySequence
			playerMessage.AlchemyRemaining = privateState.AlchemyRemaining
			playerMessage.AlchemyResult = privateState.AlchemyResult
			playerMessage.LastGemCutSequence = privateState.LastGemCutSequence
			playerMessage.LastFireSequence = privateState.LastFireSequence
			playerMessage.LastDebugSkillSequence = privateState.LastDebugSkillSequence
			playerMessage.AmmunitionPouch = &protocol.AmmunitionPouchSnapshot{
				Capacity: privateState.AmmunitionPouch.Capacity, UnlockedSlots: privateState.AmmunitionPouch.UnlockedSlots,
				Items: make([]protocol.InventoryItem, 0, len(privateState.AmmunitionPouch.Items)),
			}
			playerMessage.AmmunitionPouchRevision = privateState.AmmunitionPouchRevision
			playerMessage.LastAmmunitionSequence = privateState.LastAmmunitionSequence
			for _, item := range privateState.AmmunitionPouch.Items {
				playerMessage.AmmunitionPouch.Items = append(playerMessage.AmmunitionPouch.Items, protocol.InventoryItem{
					Slot: item.Slot, ItemID: item.ItemID, Quantity: item.Quantity,
				})
			}
			playerMessage.RingRack = &protocol.RingRackSnapshot{
				Capacity: privateState.RingRack.Capacity,
				Items:    make([]protocol.InventoryItem, 0, len(privateState.RingRack.Items)),
			}
			playerMessage.RingRackRevision = privateState.RingRackRevision
			playerMessage.LastRingSequence = privateState.LastRingSequence
			for _, item := range privateState.RingRack.Items {
				playerMessage.RingRack.Items = append(playerMessage.RingRack.Items, protocol.InventoryItem{
					Slot: item.Slot, ItemID: item.ItemID, Quantity: item.Quantity,
					InstanceID: item.InstanceID, Reinforcement: item.Reinforcement,
				})
			}
			playerMessage.RunePouch = &protocol.RunePouchSnapshot{
				Capacity: privateState.RunePouch.Capacity, UnlockedSlots: privateState.RunePouch.UnlockedSlots,
				Items: make([]protocol.InventoryItem, 0, len(privateState.RunePouch.Items)),
			}
			playerMessage.RunePouchRevision = privateState.RunePouchRevision
			playerMessage.LastRuneSequence = privateState.LastRuneSequence
			for _, item := range privateState.RunePouch.Items {
				playerMessage.RunePouch.Items = append(playerMessage.RunePouch.Items, protocol.InventoryItem{
					Slot: item.Slot, ItemID: item.ItemID, Quantity: item.Quantity,
				})
			}
			playerMessage.Bank = &protocol.InventorySnapshot{
				Capacity: privateState.Bank.Capacity, NextExpansionCost: privateState.Bank.NextExpansionCost,
				Items: make([]protocol.InventoryItem, 0, len(privateState.Bank.Items)),
			}
			playerMessage.BankRevision = privateState.BankRevision
			for _, item := range privateState.Bank.Items {
				playerMessage.Bank.Items = append(playerMessage.Bank.Items, protocol.InventoryItem{
					Slot: item.Slot, ItemID: item.ItemID, Quantity: item.Quantity,
					InstanceID: item.InstanceID, Reinforcement: item.Reinforcement,
				})
			}
		}
		message.Players = append(message.Players, playerMessage)
	}
	return message
}

// publicPlayerMessage contains only state needed to render and interact with a
// visible player. Command acknowledgements, production progress and private
// character state are attached only to the receiving player's entry.
func publicPlayerMessage(player simulation.PlayerSnapshot) protocol.PlayerSnapshot {
	message := protocol.PlayerSnapshot{
		ID: string(player.ID),
		Position: protocol.Position{
			X: player.Position.X,
			Y: player.Position.Y,
			Z: player.Position.Z,
		},
		Speed:            player.Speed,
		CombatTarget:     player.CombatTarget,
		InPvPZone:        player.InPvPZone,
		Health:           player.Health,
		MaximumHealth:    player.MaximumHealth,
		Defeated:         player.Defeated,
		RespawnAtPulse:   player.RespawnAtPulse,
		EquippedWeapon:   string(player.EquippedWeapon),
		EquippedArmour:   make(map[string]string, len(player.EquippedArmour)),
		CombatLevel:      player.CombatLevel,
		ActiveStatuses:   make([]protocol.ActiveStatus, 0, len(player.ActiveStatuses)),
		StatusesRevision: player.StatusesRevision,
	}
	for _, status := range player.ActiveStatuses {
		message.ActiveStatuses = append(message.ActiveStatuses, protocol.ActiveStatus{
			EffectID: string(status.EffectID), SourceID: status.SourceID,
			AppliedAtPulse: status.AppliedAtPulse, ExpiresAtPulse: status.ExpiresAtPulse,
		})
	}
	for slot, itemID := range player.EquippedArmour {
		message.EquippedArmour[string(slot)] = itemID
	}
	return message
}

func populateLocalPlayerMessage(message *protocol.PlayerSnapshot, player simulation.PlayerSnapshot) {
	message.LastCommandSequence = player.LastCommandSequence
	message.LastCommandTick = player.LastCommandTick
	message.NavigationLocation = &protocol.NavigationLocation{
		Kind: string(player.NavigationLocation.Kind), ID: player.NavigationLocation.ID,
	}
	message.LastActionSequence = player.LastActionSequence
	message.LastActionPulse = player.LastActionPulse
	message.LastActionResult = player.LastActionResult
	message.CombatTarget = player.CombatTarget
	message.NextAttackPulse = player.NextAttackPulse
	message.AutoApproaching = player.AutoApproaching
	message.AutoPickingUp = player.AutoPickingUp
	message.Health = player.Health
	message.MaximumHealth = player.MaximumHealth
	message.Prayer = player.Prayer
	message.MaximumPrayer = player.MaximumPrayer
	message.Defeated = player.Defeated
	message.RespawnAtPulse = player.RespawnAtPulse
	message.EquippedWeapon = string(player.EquippedWeapon)
	message.EquippedWeaponInstanceID = player.EquippedWeaponInstanceID
	message.EquippedWeaponReinforcement = player.EquippedWeaponReinforcement
	message.EquippedArmour = make(map[string]string, len(player.EquippedArmour))
	message.EquippedArmourInstances = make(map[string]string, len(player.EquippedArmourInstances))
	message.EquippedArmourReinforcements = make(map[string]int, len(player.EquippedArmourReinforcements))
	for slot, itemID := range player.EquippedArmour {
		message.EquippedArmour[string(slot)] = itemID
	}
	for slot, instanceID := range player.EquippedArmourInstances {
		message.EquippedArmourInstances[string(slot)] = instanceID
	}
	for slot, reinforcement := range player.EquippedArmourReinforcements {
		message.EquippedArmourReinforcements[string(slot)] = reinforcement
	}
	message.EquippedSpellbook = player.EquippedSpellbook
	message.ActiveSpellbook = string(player.ActiveSpellbook)
	message.LastEquipmentSequence = player.LastEquipmentSequence
	message.LastEquipmentPulse = player.LastEquipmentPulse
	message.EquipmentRevision = player.EquipmentRevision
	message.CombatStyle = string(player.CombatStyle)
	message.LastCombatStyleSequence = player.LastCombatStyleSequence
	message.ActivePrayers = make([]string, 0, len(player.ActivePrayers))
	for _, prayerID := range player.ActivePrayers {
		message.ActivePrayers = append(message.ActivePrayers, string(prayerID))
	}
	message.ActivePrayerSet = string(player.ActivePrayerSet)
	message.LastPrayerSequence = player.LastPrayerSequence
	message.SelectedSpell = string(player.SelectedSpell)
	message.LastSpellSequence = player.LastSpellSequence
	message.DodgeRate = player.DodgeRate
	message.CombatLevel = player.CombatLevel
	message.ExperienceLocked = player.ExperienceLocked
	message.LastExperienceLockSequence = player.LastExperienceLockSequence
	message.LastBankSequence = player.LastBankSequence
	message.LastMerchantSequence = player.LastMerchantSequence
	message.LastPickupSequence = player.LastPickupSequence
	message.LastPickupCompletedSequence = player.LastPickupCompletedSequence
	message.AlchemyConversions = player.AlchemyConversions
	message.LastConsumeSequence = player.LastConsumeSequence
	message.NextFoodConsumePulse = player.NextFoodConsumePulse
	message.NextPotionConsumePulse = player.NextPotionConsumePulse
	message.LastBrewSequence = player.LastBrewSequence
	message.BrewRemaining = player.BrewRemaining
	message.NextBrewPulse = player.NextBrewPulse
	message.BrewingResult = player.BrewingResult
	message.BrewingRevision = player.BrewingRevision
	message.LastFletchSequence = player.LastFletchSequence
	message.FletchRemaining = player.FletchRemaining
	message.NextFletchPulse = player.NextFletchPulse
	message.FletchingResult = player.FletchingResult
	message.FletchingRevision = player.FletchingRevision
	message.GatheringSpot = player.GatheringSpot
	message.GatheringResult = player.GatheringResult
	message.NextGatherPulse = player.NextGatherPulse
	message.LastGatherSequence = player.LastGatherSequence
	message.GatheringRevision = player.GatheringRevision
	message.Path = make([]protocol.Position, 0, len(player.Path))
	for _, waypoint := range player.Path {
		message.Path = append(message.Path, protocol.Position{
			X: waypoint.X, Y: waypoint.Y, Z: waypoint.Z,
		})
	}
	if player.Destination != nil {
		message.Destination = &protocol.Position{
			X: player.Destination.X, Y: player.Destination.Y, Z: player.Destination.Z,
		}
	}
}

func populatePrivatePlayerMessage(message *protocol.PlayerSnapshot, player simulation.PlayerSnapshot) {
	message.CombatMatchup = &protocol.CombatMatchupSnapshot{
		TargetID:            player.CombatMatchup.TargetID,
		PlayerHitChance:     player.CombatMatchup.PlayerHitChance,
		PlayerMinimumDamage: player.CombatMatchup.PlayerMinimumDamage,
		PlayerMaximumDamage: player.CombatMatchup.PlayerMaximumDamage,
		PlayerAttackRange:   player.CombatMatchup.PlayerAttackRange,
		TargetHitChance:     player.CombatMatchup.TargetHitChance,
		TargetMinimumDamage: player.CombatMatchup.TargetMinimumDamage,
		TargetMaximumDamage: player.CombatMatchup.TargetMaximumDamage,
		TargetAttackRange:   player.CombatMatchup.TargetAttackRange,
	}
	message.CombatStats = &protocol.CombatStatsSnapshot{
		Weapon:                 string(player.CombatStats.Weapon),
		Style:                  string(player.CombatStats.Style),
		Spell:                  string(player.CombatStats.Spell),
		AccuracySkill:          string(player.CombatStats.AccuracySkill),
		AccuracyLevel:          player.CombatStats.AccuracyLevel,
		WeaponAccuracyBonus:    player.CombatStats.WeaponAccuracyBonus,
		EquipmentAccuracyBonus: player.CombatStats.EquipmentAccuracyBonus,
		EquipmentOffence: protocol.OffenceBonuses{
			MeleeAccuracy: player.CombatStats.EquipmentOffence.MeleeAccuracy, RangedAccuracy: player.CombatStats.EquipmentOffence.RangedAccuracy,
			MagicAccuracy: player.CombatStats.EquipmentOffence.MagicAccuracy, MeleeStrength: player.CombatStats.EquipmentOffence.MeleeStrength,
			RangedStrength: player.CombatStats.EquipmentOffence.RangedStrength, MagicStrength: player.CombatStats.EquipmentOffence.MagicStrength,
		},
		StyleAccuracyBonus:      player.CombatStats.StyleAccuracyBonus,
		SpellAccuracyBonus:      player.CombatStats.SpellAccuracyBonus,
		PrayerHitChanceBonus:    player.CombatStats.PrayerHitChanceBonus,
		TotalAccuracy:           player.CombatStats.TotalAccuracy,
		DamageSkill:             string(player.CombatStats.DamageSkill),
		DamageLevel:             player.CombatStats.DamageLevel,
		StrengthBonus:           player.CombatStats.StrengthBonus,
		EquipmentStrengthBonus:  player.CombatStats.EquipmentStrengthBonus,
		AmmunitionStrengthBonus: player.CombatStats.AmmunitionStrengthBonus,
		SpellPower:              player.CombatStats.SpellPower,
		SkillDamageBonus:        player.CombatStats.SkillDamageBonus,
		PrayerDamageBonus:       player.CombatStats.PrayerDamageBonus,
		PrayerDamageReduction:   player.CombatStats.PrayerDamageReduction,
		BaseAttackInterval:      player.CombatStats.BaseAttackInterval,
		AttackInterval:          player.CombatStats.AttackInterval,
		AttackIntervalModifier:  player.CombatStats.AttackIntervalModifier,
		MinimumDamage:           player.CombatStats.MinimumDamage,
		MaximumDamage:           player.CombatStats.MaximumDamage,
		DefenceLevel:            player.CombatStats.DefenceLevel,
		ArmourDamageReduction:   player.CombatStats.ArmourDamageReduction,
		MaximumHealthBonus:      player.CombatStats.MaximumHealthBonus,
		ElementalResistances:    protocol.ElementalResistances(player.CombatStats.ElementalResistances),
		DefenceBonuses: protocol.DefenceBonuses{
			Stab: player.CombatStats.DefenceBonuses.Stab, Slash: player.CombatStats.DefenceBonuses.Slash,
			Crush: player.CombatStats.DefenceBonuses.Crush, Ranged: player.CombatStats.DefenceBonuses.Ranged,
			Magic: player.CombatStats.DefenceBonuses.Magic,
		},
		AgilityLevel:          player.CombatStats.AgilityLevel,
		EquipmentEvasionBonus: player.CombatStats.EquipmentEvasionBonus,
		TotalEvasion:          player.CombatStats.TotalEvasion,
	}
	message.Inventory = &protocol.InventorySnapshot{
		Capacity: player.Inventory.Capacity,
		Items:    make([]protocol.InventoryItem, 0, len(player.Inventory.Items)),
	}
	message.InventoryRevision = player.InventoryRevision
	message.ProtectedEquipment = append([]string(nil), player.ProtectedEquipment...)
	message.ProtectedInventorySlots = append([]int(nil), player.ProtectedInventorySlots...)
	message.LastDeathProtectionSequence = player.LastDeathProtectionSequence
	for _, item := range player.Inventory.Items {
		message.Inventory.Items = append(message.Inventory.Items, protocol.InventoryItem{
			Slot: item.Slot, ItemID: item.ItemID, Quantity: item.Quantity,
			InstanceID: item.InstanceID, Reinforcement: item.Reinforcement,
			AlchemyCoins: simulation.AlchemyValue(item),
			SellPrice:    simulation.MerchantSellPrice(item),
		})
	}
	combatBoosts := make([]protocol.ActiveCombatBoost, 0, len(player.ActiveCombatBoosts))
	message.CombatBoostsRevision = player.CombatBoostsRevision
	for _, boost := range player.ActiveCombatBoosts {
		combatBoosts = append(combatBoosts, protocol.ActiveCombatBoost{
			PotionID: boost.PotionID, Skill: string(boost.Skill), Levels: boost.Levels, ExpiresAtPulse: boost.ExpiresAtPulse,
		})
	}
	message.ActiveCombatBoosts = &combatBoosts
	message.Skills = make([]protocol.SkillSnapshot, 0, len(player.Skills))
	message.SkillsRevision = player.SkillsRevision
	for _, skill := range player.Skills {
		message.Skills = append(message.Skills, protocol.SkillSnapshot{
			ID:                     string(skill.ID),
			Experience:             skill.Experience,
			Level:                  skill.Level,
			CurrentLevelExperience: skill.CurrentLevelExperience,
			NextLevelExperience:    skill.NextLevelExperience,
		})
	}
}

func targetSnapshotMessage(target simulation.TargetSnapshot) protocol.TargetSnapshot {
	return protocol.TargetSnapshot{
		ID:   target.ID,
		Name: target.Name,
		Kind: target.Kind,
		Position: protocol.Position{
			X: target.Position.X,
			Y: target.Position.Y,
			Z: target.Position.Z,
		},
		Health:          target.Health,
		MaximumHealth:   target.MaximumHealth,
		TargetID:        string(target.TargetID),
		NextAttackPulse: target.NextAttackPulse,
		Defeated:        target.Defeated,
		RespawnAtPulse:  target.RespawnAtPulse,
		DodgeRate:       target.DodgeRate,
		Accuracy:        target.Accuracy,
		Evasion:         target.Evasion,
		AttackType:      string(target.AttackType),
		CombatLevel:     target.CombatLevel,
		TelegraphType:   target.TelegraphType,
		TelegraphPosition: protocol.Position{
			X: target.TelegraphPosition.X, Y: target.TelegraphPosition.Y, Z: target.TelegraphPosition.Z,
		},
		TelegraphRadius:      target.TelegraphRadius,
		TelegraphImpactPulse: target.TelegraphImpactPulse,
		VulnerableUntilPulse: target.VulnerableUntilPulse,
	}
}
