using { /Verse.org/Simulation }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Verse.org/SceneGraph }
using { /Verse.org/Assets }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary/SpatialMath }
# Refactored Game Manager as a Scene Graph Component
# Allows synchronous initialization with MapManager on the same Entity/Prefab.

zone_barrier_entry<public> := struct<concrete>:
    @editable ZoneID : string = "ZONE_01"
    @editable Barrier : barrier_device = barrier_device{}

game_manager_component<public> := class<final_super>(component):
    
    # Paint Catalog (Indexed by base_paint_enum)
    @editable
    PaintCatalog : []material = array{}

    @editable
    MoneyClaimSound : audio_player_device = audio_player_device{}

    @editable
    UpgradeSound : audio_player_device = audio_player_device{}

    @editable
    KillZones : []volume_device = array{}

    @editable
    VIPVFXDevice : visual_effect_powerup_device = visual_effect_powerup_device{}
    
    @editable
    VIPClassSelector : class_and_team_selector_device = class_and_team_selector_device{}

    @editable
    RespawnPads : []player_spawner_device = array{}

    # Material Manager
    MaterialManager : material_manager = material_manager{}
    
    # HUD Manager (Class, not Device)
    var HUDManager : hud_manager = hud_manager{}

    # --- Mutation Prefab Spawning ---
    # Uses assets from MutationEntities module (Placeholder or Real)
    SpawnMutationPrefab<public>(Mutation : brainrot_mutation, Target : entity):void =
        
        # 1. Get New Entity Instance
        SpawnedEnt := GetMutationPrefab(Mutation)
            
        # 2. Parent to Target
        Target.AddEntities(array{SpawnedEnt})
        
        # 3. Reset Transform
        SpawnedEnt.SetLocalTransform((/Verse.org/SpatialMath:)transform{})
        # # Print("DEBUG [GameManager]: Spawned Visual Prefab from Enum.")

    # Global Management UI State (Transient)
    var ActiveManagementSessions : weak_map(player, management_session) = map{}
    var KnownPlayers : [player]logic = map{} # Local non-weak map for tracking leaves manually
    
    # --- GLOBAL EVENT SYSTEM ---
    TriggerNamedEvent<public>(EventName : string):void =
        # Print("GLOBAL EVENT TRIGGERED: {EventName}")
        
        # Check if it matches an Event ID in EventManager
        if (EM := GlobalEventManager[GetSession()]):
            EM.ForceStartEvent(EventName)
            
        # Fallback / Custom logic
        if (EventName = "UnlockZone2"):
            # Print("Zone 2 Unlocked! (Logic to be implemented)")
            # Example: Find specific barrier and disable it

    PlayMoneySound<public>(Agent : agent):void =
        MoneyClaimSound.Play(Agent)

    ApplyVIPStatus<public>(Player : player):void =
        # Print("DEBUG [GameManager]: ApplyVIPStatus Trace - P:{if (A := agent[Player]) then "Valid" else "Invalid"}")
        
        # 1. Trigger Visual Effect Pickup
        # Even if already applied, re-calling Pickup ensures it's active on the current character
        VIPVFXDevice.Pickup(Player)
        
        # 2. Update HUD
        HUDManager.UpdateVIP(Player, true)
        # Print("DEBUG [GameManager]: HUDManager.UpdateVIP(true) called.")

        # 3. Assign VIP Class (Required for barriers)
        VIPClassSelector.ChangeClass(Player)
        
        # Print("DEBUG [GameManager]: VIP Status Applied Successfully.")

    PlayUpgradeSound<public>(Agent : agent):void =
        UpgradeSound.Play(Agent)

    AssignPlayerToTeam<public>(Player : player, TeamIndex : int):void =
        # 0-based TeamIndex (0 = Team 1, 1 = Team 2...)
        # Retrieve Playspace via SceneGraph
        if (Playspace := Entity.GetPlayspaceForEntity[]):
            TeamCollection := Playspace.GetTeamCollection()
            AllTeams := TeamCollection.GetTeams()
            if (TargetTeam := AllTeams[TeamIndex]): # Index matches directly if using standard order
                if (A := agent[Player]):
                    if (TeamCollection.AddToTeam[A, TargetTeam]):
                        # Print("GameManager: Team Changed for Player to Team {TeamIndex + 1}.")
                    else:
                        # Print("GameManager: Failed to Assign Team.")
            else:
                # Print("GameManager: Error - Team Index {TeamIndex} not found.")

    OnBeginSimulation<override>():void =
        # Print("Escape The Thing - Game Manager Component Started")
        if (set GlobalGameManager[GetSession()] = Self) {}
        # Print("DEBUG: Registered Global Game Manager Component.")
        
        spawn { Initialize() }

    OnSimulate<override>()<suspends>:void =
        if (set GlobalGameManager[GetSession()] = Self) {}
        spawn { Initialize() }

    @editable
    VIPVolumes : []volume_device = array{}

    @editable
    AutoCollectVolumes : []volume_device = array{}

    @editable
    MultiplierX2Volumes : []volume_device = array{}

    @editable
    RebirthVolumes : []volume_device = array{}

    # Zone Barriers (Pinpad Unlockable)
    @editable
    ZoneBarriers : []zone_barrier_entry = array{}

    Initialize()<suspends>:void =
        Sleep(1.0) # Wait for components
        
        # 0. Initialize Map Manager (Base Discovery)
        if (MM := GetMapManager()?):
            MM.Initialize()
            Print("DEBUG [GameManager]: MapManager Initialized.")
        else:
            Print("CRITICAL ERROR [GameManager]: MapManager NOT FOUND during Init!")
        
        # Subscribe to Kill Zones
        for (Volume : KillZones):
            Volume.AgentEntersEvent.Subscribe(OnEnterKillZone)

        # 1. VIP Volumes
        for (Volume : VIPVolumes):
            Volume.AgentEntersEvent.Subscribe(OnEnterVIPVolume)

        # 2. AutoCollect Volumes
        for (Volume : AutoCollectVolumes):
            Volume.AgentEntersEvent.Subscribe(OnEnterAutoCollectVolume)

        # 3. MultiplierX2 Volumes
        for (Volume : MultiplierX2Volumes):
            Volume.AgentEntersEvent.Subscribe(OnEnterX2Volume)

        # 4. Rebirth Volumes
        for (Volume : RebirthVolumes):
            Volume.AgentEntersEvent.Subscribe(OnEnterRebirthVolume)
            
        MonitorPlayers()

    # --- OFFER HANDLERS ---
    OnEnterVIPVolume(Agent : agent):void =
        if (P := player[Agent], CM := GlobalCommerceManager[GetSession()]):
            CM.ShowVIP(P)

    OnEnterAutoCollectVolume(Agent : agent):void =
        if (P := player[Agent], CM := GlobalCommerceManager[GetSession()]):
            # Pre-check ownership for cleaner UX (Optional, CM handles it too but async)
            CM.ShowAutoCollect(P)

    OnEnterX2Volume(Agent : agent):void =
        if (P := player[Agent], CM := GlobalCommerceManager[GetSession()]):
            CM.ShowMultiplierX2(P)

    OnEnterRebirthVolume(Agent : agent):void =
        if (P := player[Agent], CM := GlobalCommerceManager[GetSession()]):
            # Strict check: only show if not owned? Rebirth is consumable.
            CM.ShowRebirthToken(P)

    MonitorPlayers()<suspends>:void =
        # Retrieve Playspace via SceneGraph Entity API (Brainrot Pattern)
        if (Playspace := Entity.GetPlayspaceForEntity[]):
            AllPlayers := Playspace.GetPlayers()
            # Print("DEBUG [GameManager]: MonitorPlayers started. Initial players count: {AllPlayers.Length}")
            for (P : AllPlayers):
                spawn { HandlePlayerJoin(P) }
            
            # Subscribe to Events
            Playspace.PlayerAddedEvent().Subscribe(OnPlayerAdded)
            Playspace.PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
            # Print("DEBUG [GameManager]: MonitorPlayers Subscribed to Join/Leave events.")
        else:
             # Print("ERROR [GameManager]: Could not retrieve Playspace for Entity!")

    OnPlayerAdded(Player : player):void =
        # Print("DEBUG [GameManager]: OnPlayerAdded Event Fired.")
        spawn { HandlePlayerJoin(Player) }

    OnPlayerRemoved(Player : player):void =
        # Print("DEBUG [GameManager]: OnPlayerRemoved Event Fired.")
        spawn { HandlePlayerLeave(Player) }

    HandlePlayerJoin(Player : player)<suspends>:void =
        Sleep(1.0)
        # Print("DEBUG [GameManager]: HandlePlayerJoin sequence started for a player.")
        if (KnownPlayers[Player]):
            # Print("DEBUG [GameManager]: Player already processed in KnownPlayers. Skipping join logic.")
            return
            
        if (set KnownPlayers[Player] = true) {} 
        # Print("DEBUG [GameManager]: Player registered in KnownPlayers.")

        # PHASE 0: MUSIC AUTO-START
        if (MusicMgr := GlobalMusicManager[GetSession()]):
            MusicMgr.StartPlayerMusic(Player)

        # PHASE 1: TEAM/BASE ASSIGNMENT (Unstable)
        # This might trigger a character respawn due to team change
        if (MapMgr := GetMapManager()?):
            # Print("DEBUG [GameManager]: Phase 1 - Assigning Base/Team.")
            MapMgr.TryAssignFreeBase(Player)
        
        # Print("DEBUG [GameManager]: Phase 1 Complete. Starting stable AwaitRequirements...")
        AwaitRequirements(Player)

    HandlePlayerLeave(Player : player)<suspends>:void =
        # Print("DEBUG [GameManager]: HandlePlayerLeave sequence started for a player.")
        # Delegate to existing logic (Synchronous wrapper around synchronous logic)
        OnPlayerLeft(Player)

    OnPlayerLeft(Player : player):void =
        # Print("DEBUG [GameManager]: OnPlayerLeft (Cleanup) triggered.")
        # Call Map Manager directly (Local or Global)
        MaybeMM := GetMapManager()
        if (MM := MaybeMM?):
            # Print("DEBUG [GameManager]: Calling MapManager.UnassignPlayer.")
            MM.UnassignPlayer(Player)
        else:
            # Print("ERROR [GameManager]: MapManager NOT FOUND during cleanup!")

        # Stop Music Task
        if (MusicMgr := GlobalMusicManager[GetSession()]):
            MusicMgr.StopPlayerMusic(Player)
            
        var NewKnown : [player]logic = map{}
        for (K -> V : KnownPlayers, K <> Player):
            if (set NewKnown[K] = V) {}
        set KnownPlayers = NewKnown
        # Print("DEBUG [GameManager]: Player removed from KnownPlayers.")
            
    # Helper to find Map Manager (Sibling or Global)
    GetMapManager()<transacts>:?map_manager_component =
        # Fast Path: Check SELF
        if (MM := Entity.GetComponent[map_manager_component]):
            return option{MM}
        # Slow Path: Global Lookup
        return GetGlobalMapManager()

    AwaitRequirements(Player : player)<suspends>:void =
        # Print("DEBUG [GameManager]: AwaitRequirements loop entered.")
        # Init HUD (Persistent class instance, handles its own state)
        HUDManager.Init(Player)
        
        loop:
            # 1. Wait for valid Character & Entity
            var FoundEnt : ?entity = false
            # Print("DEBUG [GameManager]: Waiting for STABLE Character & Entity...")
            loop:
                if (FC := Player.GetFortCharacter[], PlayerEnt := FC.GetEntity[]):
                    # Check if team is matching the assigned base before proceeding
                    # This prevents initializing on a character that's about to be destroyed by TeamChange
                    var TeamStable : logic = true
                    if (MapMgr := GetMapManager()?):
                        MaybeBase := MapMgr.TryAssignFreeBase(Player) # Idempotent lookup
                        if (Base := MaybeBase?):
                            # Target Team Index is BaseIndex
                            # Retrieve Current Team via Agent
                            if (Playspace := Entity.GetPlayspaceForEntity[]):
                                TeamCollection := Playspace.GetTeamCollection()
                                if (CurrentTeam := TeamCollection.GetTeam[Player]):
                                    AllTeams := TeamCollection.GetTeams()
                                    if (TargetTeam := AllTeams[Base.BaseIndex]):
                                        if (CurrentTeam <> TargetTeam):
                                            # Print("DEBUG [GameManager]: Character found but Team Mismatch ({Base.BaseIndex}). Waiting for Respawn...")
                                            set TeamStable = false
                    
                    if (TeamStable?):
                        set FoundEnt = option{PlayerEnt}
                        # Print("DEBUG [GameManager]: Found STABLE valid FortCharacter and Entity.")
                        break
                    else:
                        Sleep(0.5)
                else:
                    Sleep(0.5)
            
            # 2. Initialize Logic (Inject Components)
            if (CharacterEnt := FoundEnt?, ValidMM := GetMapManager()?):
                # Print("DEBUG [GameManager]: Requirements met. Calling InitializePlayerLogic.")
                InitializePlayerLogic(Player, CharacterEnt, ValidMM)
                # Print("DEBUG [GameManager]: InitializePlayerLogic completed.")
            else:
                # Print("ERROR [GameManager]: Character found but MapManager is MISSING!")
            
            # 3. Wait for Character to be destroyed (Death)
            # Print("DEBUG [GameManager]: Monitoring character life state...")
            loop:
                if (not Player.GetFortCharacter[]):
                    # Print("DEBUG [GameManager]: Character lost (Death or Despawn). Waiting for respawn loop...")
                    break
                Sleep(1.0)

    OnCharacterEliminated(Result : elimination_result):void =
        # Print("DEBUG [GameManager]: OnCharacterEliminated Event Fired.")
        if (Agent := Result.EliminatedCharacter.GetAgent[], P := player[Agent]):
            # Print("DEBUG [GameManager]: Player identified in elimination.")

    OnEnterKillZone(Agent : agent):void =
        # Print("DEBUG [GameManager]: OnEnterKillZone Triggered.")
        if (P := player[Agent]):
            # 1. Drop Items
            if (MM := GetMapManager()?, Ctrl := MM.ActiveControllers[P]):
                # Print("DEBUG [GameManager]: KillZone - Dropping items via controller.")
                Ctrl.DropAllItems()
            
            # 2. Teleport to Random Respawn Pad
            if (RespawnPads.Length > 0):
                # Pick Random Index? Or just 0.
                if (Pad := RespawnPads[0]):
                    # Teleport
                    if (FC := P.GetFortCharacter[]):
                        TR := Pad.GetTransform()
                        # Manually construct UE Vector from Verse Vector components
                        SafePos := (/UnrealEngine.com/Temporary/SpatialMath:)vector3{X:=TR.Translation.X, Y:=TR.Translation.Y, Z:=TR.Translation.Z + 75.0}
                        
                        if (FC.TeleportTo[SafePos, TR.Rotation]):
                            # Print("DEBUG [GameManager]: Player Teleported by KillZone.")
            else:
                # Print("ERROR [GameManager]: No RespawnPads assigned!")

    InitializePlayerLogic(Player : player, PlayerEntity : entity, MapMgr : map_manager_component):void =
        # Print("DEBUG [GameManager]: InitializePlayerLogic started.")
        
        # Monitor Death
        if (FC := Player.GetFortCharacter[]):
            FC.EliminatedEvent().Subscribe(OnCharacterEliminated)
            # Print("DEBUG [GameManager]: Subscribed to character elimination event.")
        
        # Setup Components on Player
        # Print("DEBUG [GameManager]: Adding Persistence and Controller components to player entity.")
        PersistComp := persistence_component{Entity := PlayerEntity}
        ControllerComp := player_controller_component{Entity := PlayerEntity}
        PlayerEntity.AddComponents(array{PersistComp, ControllerComp})
        
        PersistComp.Init(Player)
        PersistComp.SetHUDManager(HUDManager)

        # 0. Restore Unlocked Zones (Global/Session State)
        # Note: If player has it unlocked, we unlock it for the session (Co-op style)
        # Or if we want strict per-player, barriers need to be Class-Based.
        # For now: Disable Barrier if Unlocked.
        SavedZones := PersistComp.GetData().UnlockedZones
        for (ZoneID -> Val : SavedZones):
            UnlockWorldZone(ZoneID)

        var SM : ?speed_manager_component = false
        if (S := GlobalSpeedManager[GetSession()]):
            set SM = option{S}
            
        var CM : ?carry_manager_component = false
        if (C := GlobalCarryManager[GetSession()]):
            set CM = option{C}
            
        var RM : ?rebirth_manager_component = false
        if (R := GlobalRebirthManager[GetSession()]):
            set RM = option{R}
        
        # Print("DEBUG [GameManager]: Calling ControllerComp.InitPlayer.")
        ControllerComp.InitPlayer(Player, PlayerEntity, MapMgr, SM, CM, RM, HUDManager)
        
        # SYNC TYCOON STATE (Safe because team is already stable)
        # Print("DEBUG [GameManager]: Syncing Base state.")
        MaybeAssignedBase := MapMgr.TryAssignFreeBase(Player)
        if (AssignedBase := MaybeAssignedBase?):
            # Refresh Base (Visuals, Team double-check)
            AssignedBase.AssignToPlayer(Player)
            
            # Print("DEBUG [GameManager]: Restoring Tycoon State from persistence.")
            ControllerComp.RestoreTycoonState(AssignedBase)
            # Print("DEBUG [GameManager]: RestoreTycoonState call finished.")
            
        else:
            # Print("WARNING [GameManager]: No Base Assigned found during final logic Init!")

        # Start Purchase Monitoring (VBucks)
        if (GlobalCM := GlobalCarryManager[GetSession()]):
            GlobalCM.StartMonitoring(Player)
        if (GlobalSM := GlobalSpeedManager[GetSession()]):
            GlobalSM.StartMonitoring(Player)
        if (GlobalRM := GlobalRebirthManager[GetSession()]):
            GlobalRM.StartMonitoring(Player)
        
        # PERMANENT ENTITLEMENT SYNC (VIP, X2, AutoCollect)
        if (GlobalComm := GlobalCommerceManager[GetSession()]):
            spawn { GlobalComm.StartMonitoring(Player) }
            # Print("DEBUG [GameManager]: Started Commerce Monitoring for Player.")

    AssignBaseRetry(Player : player)<suspends>:void =
        # Print("DEBUG [GameManager]: AssignBaseRetry started.")
        loop:
            Sleep(1.0)
            if (MapMgr := GetMapManager()?):
                # Print("DEBUG [GameManager]: Retry - Checking for free base...")
                MaybeAssignedBase := MapMgr.TryAssignFreeBase(Player)
                if (AssignedBase := MaybeAssignedBase?):
                    # Print("DEBUG [GameManager]: SUCCESS - Assigned Base {AssignedBase.BaseIndex} to Player (Delayed).")
                    
                    if (Controller := MapMgr.ActiveControllers[Player]):
                        # Print("DEBUG [GameManager]: Restoring Tycoon State (Delayed) for Base {AssignedBase.BaseIndex}")
                        Controller.RestoreTycoonState(AssignedBase)
                    
                    break
                else:
                    if (MapMgr.PlayerBases.Length > 0):
                        # Print("DEBUG [GameManager]: Retry - All bases occupied. Retrying...")
                    else:
                        # Print("ERROR [GameManager]: Retry - No bases found in MapMgr!")
                        break

    # --- Zone Management ---
    UnlockWorldZone<public>(ZoneID : string):void =
        # Find Barrier
        for (Entry : ZoneBarriers):
            if (Entry.ZoneID = ZoneID):
                Entry.Barrier.Disable()
                # Print("GameManager: Unlocked Zone '{ZoneID}' (Disabling Barrier).")
                return
        # Print("GameManager: Warning - No Barrier found for ZoneID '{ZoneID}'")
