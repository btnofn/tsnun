using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }

# Global Weak Map for Persistence (Scoped to this file/module)
var PersistentAgentMap: weak_map(player, player_save_data) = map{}

persistence_component<public> := class<final_super>(component):

    var PlayerData<private> : player_save_data = player_save_data{}
    var MaybePlayer<private> : ?player = false
    var HUDMgr : ?hud_manager = false

    OnBeginSimulation<override>():void =
        Print("Persistence Component Started")

    # Initialize with a Player (Called by Game Manager or auto-detected)
    Init<public>(Player : player):void =
        set MaybePlayer = option{Player}
        if (ExistingData := PersistentAgentMap[Player]):
            set PlayerData = ExistingData
        else:
            NewData := player_save_data{}
            set PlayerData = NewData
            if (set PersistentAgentMap[Player] = NewData) {}

    SetHUDManager<public>(HM : hud_manager):void =
        set HUDMgr = option{HM}
        # Print("DEBUG [PERSISTENCE]: HUD Manager Injected. Syncing State...")
        if (P := MaybePlayer?):
            # Sync all stats to be safe
            HM.UpdateGold(P, PlayerData.Gold)
            HM.UpdateSpeed(P, PlayerData.SpeedLevel)
            HM.UpdateRebirths(P, PlayerData.Rebirths)
            HM.UpdateCarry(P, PlayerData.CarryCapacityLevel)
            HM.UpdateVIP(P, PlayerData.IsVIP)

    # Get Data (ReadOnly)
    GetData<public>()<transacts>:player_save_data =
        return PlayerData

    # Save Data (Replace)
    SaveData<public>(NewData : player_save_data):void =
        set PlayerData = NewData
        if (P := MaybePlayer?):
            if (set PersistentAgentMap[P] = NewData, A := agent(P)):
                # ANAME := StringToMessage("{A}")
                # Print("Data Saved For Player")

    # --- Brainrot Persistence Helpers ---

    # Unlocks a Brainrot (and specific mutation)
    UnlockBrainrot<public>(BrainrotID : string, MutationIndex : int):void =
        # 1. Check if ID exists
        var UpdatedCollection : [string]brainrot_save_entry = PlayerData.UnlockedCollection
        var NewEntry : brainrot_save_entry = brainrot_save_entry{}
        
        if (ExistingEntry := UpdatedCollection[BrainrotID]):
            # Check if this mutation is already unlocked
            var HasMutation : logic = false
            for (M : ExistingEntry.UnlockedMutations):
                if (M = MutationIndex):
                    set HasMutation = true
            
            if (HasMutation?):
                # Already unlocked, do nothing
                return
            else:
                # Add new mutation
                NewMutations := ExistingEntry.UnlockedMutations + array{MutationIndex}
                set NewEntry = brainrot_save_entry{UnlockedMutations := NewMutations}
        else:
            # New Brainrot entirely
            set NewEntry = brainrot_save_entry{UnlockedMutations := array{MutationIndex}}
        
        # 2. Update Map
        if (set UpdatedCollection[BrainrotID] = NewEntry) {}

        # 3. Save
        NewSD := MakePlayerSaveData(PlayerData, ?UnlockedCollection := UpdatedCollection)
        SaveData(NewSD)
        # Print("Persistence: Unlocked Brainrot '{BrainrotID}' (Mutation: {MutationIndex})")

    # Checks if a Brainrot is unlocked at all
    IsBrainrotUnlocked<public>(BrainrotID : string) : logic =
        if (Entry := PlayerData.UnlockedCollection[BrainrotID]):
            return true
        return false

    # Checks if a specific mutation is unlocked
    IsBrainrotMutationUnlocked<public>(BrainrotID : string, MutationIndex : int) : logic =
        if (Entry := PlayerData.UnlockedCollection[BrainrotID]):
            for (M : Entry.UnlockedMutations):
                if (M = MutationIndex):
                    return true
        return false

    # --- VIP Access Helpers ---
    
    SetVIP<public>(Status : logic):void =
        # Print("DEBUG [DATA]: SetVIP Status={if (Status?) then "TRUE" else "FALSE"}")
        NewSD := MakePlayerSaveData(PlayerData, ?IsVIP := Status)
        SaveData(NewSD)
        if (HM := HUDMgr?, P := MaybePlayer?):
            HM.UpdateVIP(P, Status)

    IsVIP<public>()<transacts> : logic =
        return PlayerData.IsVIP

    # --- Auto-Collect Helpers ---
    SetAutoCollect<public>(Status : logic):void =
        # Print("DEBUG [DATA]: SetAutoCollect Status={if (Status?) then "TRUE" else "FALSE"}")
        NewSD := MakePlayerSaveData(PlayerData, ?HasAutoCollect := Status)
        SaveData(NewSD)

    IsAutoCollect<public>()<transacts> : logic =
        return PlayerData.HasAutoCollect

    # --- X2 Multiplier Helpers ---
    SetMultiplierX2<public>(Status : logic):void =
        # Print("DEBUG [DATA]: SetMultiplierX2 Status={if (Status?) then "TRUE" else "FALSE"}")
        NewSD := MakePlayerSaveData(PlayerData, ?HasX2Multiplier := Status)
        SaveData(NewSD)

    HasMultiplierX2<public>()<transacts> : logic =
        return PlayerData.HasX2Multiplier

    # --- Gold Management (Direct) ---
    GetGold<public>() : int = PlayerData.Gold

    AddGold<public>(Amount : int):void =
        var FinalAmount : int = Amount
        if (PlayerData.HasX2Multiplier = true):
            if (Doubled := Floor[Amount * 2.0]):
                set FinalAmount = Doubled
        
        NewGold := PlayerData.Gold + FinalAmount
        # Print("DEBUG [DATA]: AddGold +{Amount} (Multiplier={if (PlayerData.HasX2Multiplier?) then "x2" else "x1"}) -> Final +{FinalAmount} (Total: {NewGold})")
        
        NewSD := MakePlayerSaveData(PlayerData, ?Gold := NewGold)
        SaveData(NewSD)
        
        if (HM := HUDMgr?, P := MaybePlayer?):
            HM.UpdateGold(P, NewGold)

    RemoveGold<public>(Amount : int) : logic =
        if (PlayerData.Gold >= Amount):
            NewGold := PlayerData.Gold - Amount
            # Print("DEBUG [DATA]: RemoveGold -{Amount} (Remaining: {NewGold}) [SUCCESS]")
            NewSD := MakePlayerSaveData(PlayerData, ?Gold := NewGold)
            SaveData(NewSD)
            if (HM := HUDMgr?, P := MaybePlayer?):
                HM.UpdateGold(P, NewGold)
            return true
        
        # Print("DEBUG [DATA]: RemoveGold -{Amount} [FAILED: Insufficient Gold {PlayerData.Gold}]")
        return false

    # --- Speed Management ---
    GetSpeedLevel<public>() : int = PlayerData.SpeedLevel

    SetSpeedLevel<public>(LevelIdx : int):void =
        NewSD := MakePlayerSaveData(PlayerData, ?SpeedLevel := LevelIdx)
        SaveData(NewSD)
        if (HM := HUDMgr?, P := MaybePlayer?):
            HM.UpdateSpeed(P, LevelIdx)

    # --- Rebirth ---
    GetRebirths<public>() : int = PlayerData.Rebirths

    PerformRebirth<public>():void =
        OldRebirths := PlayerData.Rebirths
        NewRebirths := OldRebirths + 1
        
        # Print("DEBUG [PERSISTENCE]: PerformRebirth Called. {OldRebirths} -> {NewRebirths}")
        
        NewSD := MakePlayerSaveData(PlayerData, ?Rebirths := NewRebirths, ?SpeedLevel := 0)
        SaveData(NewSD)
        if (HM := HUDMgr?, P := MaybePlayer?):
            HM.UpdateRebirths(P, NewRebirths)
            HM.UpdateSpeed(P, 0)
            # Print("DEBUG [PERSISTENCE]: HUD Notified of Rebirth Update.")

    # --- Capacity ---
    GetCarryCapacityLevel<public>() : int = PlayerData.CarryCapacityLevel

    SetCarryCapacityLevel<public>(Level : int):void =
        NewSD := MakePlayerSaveData(PlayerData, ?CarryCapacityLevel := Level)
        SaveData(NewSD)
        if (HM := HUDMgr?, P := MaybePlayer?):
            HM.UpdateCarry(P, Level)

    # --- Tycoon ---
    GetBaseLevel<public>() : int = PlayerData.BaseLevel

    SetBaseLevel<public>(Nb : int):void =
        NewSD := MakePlayerSaveData(PlayerData, ?BaseLevel := Nb)
        SaveData(NewSD)

    GetPlacedBrainrots<public>() : [int]placed_brainrot_info = PlayerData.PlacedBrainrots

    UpdatePlacedBrainrot<public>(SlotIdx : int, FloorIdx : int, Info : placed_brainrot_info):void =
        key := (FloorIdx * 100) + SlotIdx
        var NewMap : [int]placed_brainrot_info = PlayerData.PlacedBrainrots
        if (set NewMap[key] = Info) {}
        NewSD := MakePlayerSaveData(PlayerData, ?PlacedBrainrots := NewMap)
        SaveData(NewSD)

    RemovePlacedBrainrot<public>(SlotIdx : int, FloorIdx : int):void =
        key := (FloorIdx * 100) + SlotIdx
        var NewMap : [int]placed_brainrot_info = map{}
        for (K -> V : PlayerData.PlacedBrainrots, K <> key):
            if (set NewMap[K] = V) {}
        NewSD := MakePlayerSaveData(PlayerData, ?PlacedBrainrots := NewMap)
        SaveData(NewSD)

    # --- Pinpad Persistence ---
    
    # Returns 0.0 if ready, or >0.0 (Remaining Time) if waiting for cooldown.
    # Returns -1.0 if One-Time Use and already used.
    CheckPinpadStatus<public>(Code : string, IsReusable : logic, Cooldown : float) : float =
        if (LastUseTime := PlayerData.UsedPinpadCodes[Code]):
            if (IsReusable = false):
                return -1.0 # Permanently Used
            
            CurrentTime := GetSimulationElapsedTime()
            # Convert stored int timestamp to float for comparison
            # Verse doesn't do implicit int->float. We multiply by 1.0? 
            # Or define 0.0 + LastUseTime? 
            # Best way: Use Floor on CurrentTime for integer math if Cooldown was int? 
            # But Cooldown is float.
            # Let's try: TimeDiff := CurrentTime - (LastUseTime * 1.0)
            LastUseTimeFloat := LastUseTime * 1.0 
            TimeDiff := CurrentTime - LastUseTimeFloat
            
            if (TimeDiff < Cooldown):
                return Cooldown - TimeDiff # Remaining Time
            else:
                return 0.0 # Ready again
        else:
            return 0.0 # Never used

    MarkPinpadUsed<public>(Code : string):void =
        if (CurrentTime := Floor[GetSimulationElapsedTime()]):
            var NewMap : [string]int = PlayerData.UsedPinpadCodes
            if (set NewMap[Code] = CurrentTime) {}
            
            NewSD := MakePlayerSaveData(PlayerData, ?UsedPinpadCodes := NewMap)
            SaveData(NewSD)

    # --- Zone Persistence ---
    UnlockZone<public>(ZoneID : string):void =
        if (PlayerData.UnlockedZones[ZoneID]):
            return # Already unlocked
            
        var NewMap : [string]int = PlayerData.UnlockedZones
        if (set NewMap[ZoneID] = 1) {}
        
        NewSD := MakePlayerSaveData(PlayerData, ?UnlockedZones := NewMap)
        SaveData(NewSD)
        # Print("Persistence: Zone '{ZoneID}' Unlocked.")

    IsZoneUnlocked<public>(ZoneID : string) : logic =
        if (Val := PlayerData.UnlockedZones[ZoneID]):
            return true
        return false
