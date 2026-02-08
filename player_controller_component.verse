using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/SpatialMath }
using { /Fortnite.com/Game }

player_controller_component<public> := class<final_super>(component):
    
    # State
    var CarriedItems : []carried_item = array{}
    
    # Player Reference (Required for Character lookup)
    var MyPlayer : ?player = false

    # Data Storage via Component
    var PersistenceComponent<private> : ?persistence_component = false

    # Manager References (Injected)
    var SpeedMgr : ?speed_manager_component = false
    var CarryMgr : ?carry_manager_component = false
    var RebirthMgr : ?rebirth_manager_component = false
    var HUDMgr : ?hud_manager = false
    
    # Visual Config
    HorizontalSpacing : float = 60.0 
    VerticalOffset : float = 130.0

    OnBeginSimulation<override>():void =
        Print("PlayerController: OnBeginSimulation")

    # Helper to clean up visuals on death
    OnCharacterEliminated(Result : elimination_result):void =
        DropAllItems() # Legacy fallback if they die outside KillZone
    
    DropAllItems<public>():void =
        # Print("DEBUG [PlayerController:DropItems]: Dropping Inventory to World...")
        MaybeMM := GetGlobalMapManager()

        for (Item : CarriedItems):
            Item.Entity.RemoveFromParent()
            
            if (MM := MaybeMM?):
                MM.Entity.AddEntities(array{Item.Entity})

            if (BrComp := Item.Entity.GetComponent[brainrot_component]):
                set BrComp.IsCarried = false
                set BrComp.OwnerAgent = false

                if (IM := BrComp.InteractableMessage?):
                    IM.Enable()

                if (LC := BrComp.LifetimeComponent?):
                    LC.SetPaused(false)
        
        # Print("DEBUG [PlayerController:DropItems]: Dropped {CarriedItems.Length} Items to World.")

        set CarriedItems = array{}
        # Print("DEBUG [PlayerController:DropItems]: Inventory cleared.")

    InitPlayer(P : player, EntityWithPersistence:entity, MapMgr : map_manager_component, SM : ?speed_manager_component, CM : ?carry_manager_component, RM : ?rebirth_manager_component, HM : hud_manager):void =
        # Print("DEBUG [PlayerController]: InitPlayer called. Starting Visual Loop...")
        set MyPlayer = option{P}

        set SpeedMgr = SM
        set CarryMgr = CM
        set RebirthMgr = RM
        set HUDMgr = option{HM}
        
        if (FC := P.GetFortCharacter[]):
            FC.EliminatedEvent().Subscribe(OnCharacterEliminated)

        if (set MapMgr.ActiveControllers[P] = Self) {}
        # Print("DEBUG [PlayerController]: Registered to MapManager (Direct).")

        if (PC := EntityWithPersistence.GetComponent[persistence_component]):
            set PersistenceComponent = option{PC}

            if (set MapMgr.ActivePersistence[P] = PC) {}
            # Print("DEBUG [PlayerController]: Registered Persistence to MapManager.")
            
            PC.Init(P)
            
            Data := PC.GetData()
            # Print("DEBUG [PlayerController:Init]: Loaded Data - Gold:{Data.Gold} Speed:{Data.SpeedLevel} Carry:{Data.CarryCapacityLevel}")
            
            # set SpeedLevel = Data.SpeedLevel
            # set BaseLevel = Data.BaseLevel
            # set Gold = Data.Gold
            # set Rebirths = Data.Rebirths
            # Recalculate MaxCapacity - No local update needed, calculated on fly

            HM.UpdateGold(P, Data.Gold)
            HM.UpdateSpeed(P, Data.SpeedLevel)
            HM.UpdateRebirths(P, Data.Rebirths)
            HM.UpdateCarry(P, Data.CarryCapacityLevel)
            HM.UpdateVIP(P, Data.IsVIP)
            # Print("DEBUG [PlayerController:Init]: UI Synced.")

            if (SpeedMgrRef := SpeedMgr?):
                SpeedMgrRef.ApplySpeed(P, Data.SpeedLevel)
            else:
                # Print("Warning: SpeedManager not injected.")

    RestoreState(Data : player_save_data):void =

        if (HM := HUDMgr?, P := MyPlayer?):
            HM.UpdateGold(P, Data.Gold)
            HM.UpdateRebirths(P, Data.Rebirths)
            HM.UpdateSpeed(P, Data.SpeedLevel)
            HM.UpdateCarry(P, Data.CarryCapacityLevel)
            HM.UpdateVIP(P, Data.IsVIP)

        if (SM := SpeedMgr?, P := MyPlayer?):
            SM.ApplySpeed(P, Data.SpeedLevel)
        else:
            # Print("Warning: SpeedManager not injected.")

    WaitAndRegister(P : player)<suspends>:void =
        loop:
            Sleep(1.0)
            if (MM := GetGlobalMapManager()?):
                if (set MM.ActiveControllers[P] = Self) {}
                # # Print("DEBUG [PlayerController]: Registered to MapManager (Delayed).")
                break

    OnRespawn<public>():void =
        # # Print("DEBUG [PlayerController]: OnRespawn Triggered. Re-applying state.")
        
        # 1. Re-apply Speed (Applies to new Character)
        if (SM := SpeedMgr?, P := MyPlayer?):
            SM.ApplySpeed(P, GetSpeedLevel())
        
        # 2. Re-apply Max Capacity (Internal logic)
        # UpdateMaxCapacity() - Not needed, calculated dynamically
        
        # 3. HUD Sync (Just in case)
        if (HM := HUDMgr?, P := MyPlayer?):
            HM.UpdateGold(P, GetGold())
            HM.UpdateSpeed(P, GetSpeedLevel())
            HM.UpdateRebirths(P, GetRebirths())
            HM.UpdateCarry(P, GetCarryCapacityLevel())
            HM.UpdateVIP(P, IsVIP()) # Using helper if exists or just check persistence
            
        # # Print("DEBUG [PlayerController]: State Re-applied.")

    # Gold    # Getters (Pure Persistence)
    GetSpeedLevel<public>() : int = 
        if (P := PersistenceComponent?):
            return P.GetData().SpeedLevel
        0

    GetRebirths<public>() : int = 
        if (P := PersistenceComponent?):
            return P.GetData().Rebirths
        0

    GetBaseLevel<public>() : int = 
        if (P := PersistenceComponent?):
            return P.GetData().BaseLevel
        0
        
    GetGold<public>() : int =
        if (P := PersistenceComponent?):
            return P.GetData().Gold
        0
    
    IsVIP<public>() : logic =
        if (P := PersistenceComponent?):
            return P.GetData().IsVIP
        false
    
    SetBaseLevel<public>(Nb : int):void =
        if (PC := PersistenceComponent?):
            CurrentData := PC.GetData()
            NewData := MakePlayerSaveData(CurrentData, ?BaseLevel := Nb)
            PC.SaveData(NewData)
            # # Print("Saved Data via Component.")
        else:
            # # Print("ERROR: No PersistenceComponent found on entity!")

    AddGold<public>(Amount : int):logic =
        if (PC := PersistenceComponent?):
            var FinalAmount : int = Amount
            
            # CHECK PERSISTENCE (Source of Truth)
            if (PC.HasMultiplierX2() = true):
                if (Doubled := Floor[Amount * 2.0]):
                    set FinalAmount = Doubled
            
            CurrentGold := PC.GetData().Gold
            NewGold := CurrentGold + FinalAmount
            
            ND := MakePlayerSaveData(PC.GetData(), ?Gold := NewGold)
            PC.SaveData(ND)
            
            if (HM := HUDMgr?, P := MyPlayer?):
                HM.UpdateGold(P, NewGold)
            return true
        return false

    RemoveGold<public>(Amount : int): logic =
        if (PC := PersistenceComponent?):
            CurrentGold := PC.GetData().Gold
            if (CurrentGold >= Amount):
                NewGold := CurrentGold - Amount
                
                ND := MakePlayerSaveData(PC.GetData(), ?Gold := NewGold)
                PC.SaveData(ND)
                
                if (HM := HUDMgr?, P := MyPlayer?):
                    HM.UpdateGold(P, NewGold)
                return true
        return false

    # Updated Speed Management
    SetSpeedLevel<public>(LevelIdx : int):void =
        if (PC := PersistenceComponent?):
            NewData := MakePlayerSaveData(PC.GetData(), ?SpeedLevel := LevelIdx)
            PC.SaveData(NewData)

            if (HM := HUDMgr?, P := MyPlayer?):
                HM.UpdateSpeed(P, LevelIdx)

    # Deprecated but kept for compatibility if needed (can remove later)
    AddSpeed<public>(Amount : int):void =
        SetSpeedLevel(GetSpeedLevel() + Amount)

    # --- Pinpad / Event Spawning Helper ---
    GrantBrainrotToPlayer<public>(P : player, BrainrotID : string, Mutation : brainrot_mutation):void=
        # 1. Resolve Entity
        MaybeEnt := BrainrotToEntity(BrainrotID, ?Mutation := Mutation)
        
        if (NewEnt := MaybeEnt?):
            # 2. Add to Scene
            if (MM := GetGlobalMapManager()?):
                MM.Entity.AddEntities(array{NewEnt})
                # Print("GrantBrainrot: Spawned Entity '{BrainrotID}'. Adding to Inventory...")
                
                # 3. Add to Inventory (Carried)
                if (BComp := NewEnt.GetComponent[brainrot_component]):
                    # Set Ownership
                    BComp.SetOwner(P)
                    
                    # Add to tracking
                    
                    if (Catalog := MM.Entity.GetComponent[brainrot_catalog_component]):
                        MaybeDef := Catalog.GetBrainrotByID(BrainrotID)
                        if (Def := MaybeDef?):
                            NewCarried := carried_item{ Definition := Def, Entity := NewEnt, OriginalOwner := option{agent(P)} }
                            set CarriedItems += array{NewCarried}
                            
                            # Arrange Visuals
                            UpdateStackPositions()
                        else:
                            # Print("GrantBrainrot ERROR: Could not find Definition in Catalog.")
                            NewEnt.RemoveFromParent()
                    else:
                        # Print("GrantBrainrot ERROR: Could not find Catalog.")
                        NewEnt.RemoveFromParent()
        else:
            # Print("GrantBrainrot ERROR: Could not Spawn Entity '{BrainrotID}'")

    PerformRebirth<public>():void =
        CurrentRebirths := GetRebirths()
        NewRebirths := CurrentRebirths + 1
        
        # Update persistence: Rebirth resets Gold, Speed, Base, Carry(implied in tycoon usually)
        if (PC := PersistenceComponent?):
            Old := PC.GetData()
            NewData := MakePlayerSaveData(Old, 
                ?Rebirths:= NewRebirths, 
                ?Gold:=0, 
                ?SpeedLevel:=0, 
                ?BaseLevel:=0, 
                ?CarryCapacityLevel:=0
            )
            PC.SaveData(NewData)
             
            # Reset Physics
            if (SM := SpeedMgr?, P := MyPlayer?):
                SM.ResetSpeed(P)

             # Sync UI
            if (HM := HUDMgr?, P := MyPlayer?):
                HM.UpdateRebirths(P, NewRebirths)
                HM.UpdateGold(P, 0)
                HM.UpdateSpeed(P, 0)
                HM.UpdateCarry(P, 0)

    # Capacity Management (Pure Persistence)
    GetCarryCapacityLevel<public>()<transacts> : int = 
        if (P := PersistenceComponent?):
            return P.GetData().CarryCapacityLevel
        0
    
    GetMaxCarryCapacity<public>()<transacts> : int =
        # 1 + Level basically.
        return 1 + GetCarryCapacityLevel()

    UpgradeCapacityLevel<public>() : void =
        if (PC := PersistenceComponent?):
            Cur := PC.GetData().CarryCapacityLevel
            NewLvl := Cur + 1
            NewData := MakePlayerSaveData(PC.GetData(), ?CarryCapacityLevel := NewLvl)
            PC.SaveData(NewData)
            
            if (HM := HUDMgr?, P := MyPlayer?):
                HM.UpdateCarry(P, NewLvl)
    
    # Tycoon Persistence Helpers
    # Tycoon Persistence Helpers
    UpdatePlacedBrainrot<public>(SlotIdx : int, FloorIdx : int, Info : placed_brainrot_info):void =
        if (PC := PersistenceComponent?):
            CurrentMap := PC.GetData().PlacedBrainrots
            key := (FloorIdx * 100) + SlotIdx
            var NewMap : [int]placed_brainrot_info = CurrentMap
            if (set NewMap[key] = Info) {}
            
            NewData := MakePlayerSaveData(PC.GetData(), ?PlacedBrainrots := NewMap)
            PC.SaveData(NewData)
            # # Print("PERSISTENCE: SAVED Brainrot '{Info.BrainrotID}' (Lvl {Info.Level}) at Floor {FloorIdx}/Slot {SlotIdx}")

    RemovePlacedBrainrot<public>(SlotIdx : int, FloorIdx : int):void =
        if (PC := PersistenceComponent?):
            CurrentMap := PC.GetData().PlacedBrainrots
            key := (FloorIdx * 100) + SlotIdx
            var NewMap : [int]placed_brainrot_info = map{}
            
            for (K -> V : CurrentMap, K <> key):
                if (set NewMap[K] = V) {}
            
            NewData := MakePlayerSaveData(PC.GetData(), ?PlacedBrainrots := NewMap)
            PC.SaveData(NewData)
            # # Print("PERSISTENCE: REMOVED Brainrot at Floor {FloorIdx}/Slot {SlotIdx}")

    RestoreTycoonState<public>(BaseManager : player_base_manager_component):void =
        # # Print("---- RESTORE TYCOON STATE START ----")
        if (PC := PersistenceComponent?):
            SavedMap := PC.GetData().PlacedBrainrots
            count := SavedMap.Length
            # Print("DEBUG [PlayerController:Restore]: Found {count} brainrots in persistence to restore.")
            
            for (HashKey -> Info : SavedMap):
                # Print("DEBUG: Restoring Brainrot {Info.BrainrotID} Lvl:{Info.Level} (Floor:{Info.FloorIndex}, Slot:{Info.SlotIndex})...")
                MaybeSlot := BaseManager.GetSlotComponent(Info.FloorIndex, Info.SlotIndex)
                if (Slot := MaybeSlot?, P := MyPlayer?):
                    Slot.ForcePlace(Info, P)
                else:
                    # # Print("PERSISTENCE ERROR: Could not find Slot Component for {Info.BrainrotID} at Floor {Info.FloorIndex} Slot {Info.SlotIndex}")
        
        # # Print("---- RESTORE TYCOON STATE END ----")
    
    CanCarryMore<public>()<transacts> : logic =
        if (CarriedItems.Length < GetMaxCarryCapacity()) then true else false



    AddBrainrotToStack<public>(ItemDef : brainrot_type, NewEntity : entity, ?OriginalOwner : ?agent = false):void =
        if (CarriedItems.Length < GetMaxCarryCapacity()):
            NewItem := carried_item{
                Definition := ItemDef, 
                Entity := NewEntity,
                OriginalOwner := OriginalOwner
            }
            set CarriedItems += array{NewItem}
            
            # Attach to Player Entity via Scene Graph
            MyEntity := Self.Entity
            NewEntity.RemoveFromParent() # Detach from Zone or previous
            MyEntity.AddEntities(array{NewEntity})
            
            # Spawn separate visual update to allow Scene Graph to settle
            spawn { UpdateVisualsDelayed(NewEntity) }
            
            UpdateStackPositions()

            if (BrComp := NewEntity.GetComponent[brainrot_component]):
                Lvl := BrComp.GetLevel()
                Mut := BrComp.GetMutation() # Assuming ToString or similar, or just # Print Enum index? Verse enums don't # Print nicely directly sometimes.
                # Actually Mutation is enum. We might need to map it or just rely on default ToString if supported.
                # Let's trust standard # Print for now or use GetMutationIndex if needed. 
                # BrComp has GetMutation() returning enum.
                # Using local helper isn't easy. Let's just # Print "Lvl {Lvl}" and Def info.
                # Print("DEBUG [PICKUP]: Added '{ItemDef.Name}' | Level: {Lvl}")
            else:
                # Print("DEBUG [PICKUP]: Added '{ItemDef.Name}' (No Component Data)")
            
            # Print("DEBUG [Player]: Stack Size: {CarriedItems.Length}/{GetMaxCarryCapacity()}")
        else:
            # # Print("DEBUG [Player]: Stack Full! Max Capacity {GetMaxCarryCapacity()}.")
            # Remove entity if we can't carry it (simulating Dispose)
            NewEntity.RemoveFromParent()

    UpdateVisualsDelayed(ItemEnt : entity)<suspends>:void =
        Sleep(0.1) # Wait for reparenting
        if (BrComp := ItemEnt.GetComponent[brainrot_component]):
            if (Def := BrComp.CurrentDefinition?):
                Idx := BrComp.CurrentNameIndex
                BrComp.SetDefinition(Def, Idx, ?IsWild := false)
                # # Print("DEBUG [Player]: Forced Visual Refresh via SetDefinition (Delayed).")
        
        # Re-apply transform in case it was reset
        UpdateStackPositions()

    UpdateStackPositions():void =
        Count := CarriedItems.Length
        if (Count = 0):
            return
            
        TotalWidth := (Count - 1) * 1.0 * HorizontalSpacing
        StartLeft := -(TotalWidth / 2.0)
        
        for (Index -> Item : CarriedItems):
            CurrentLeft := StartLeft + (Index * 1.0 * HorizontalSpacing)
            # Forward 20.0, Up 40.0 fixed per user request
            # Left moves along -Y axis. Positive Left is user's "Left".
            T := (/Verse.org/SpatialMath:)transform{
                Translation := (/Verse.org/SpatialMath:)vector3{Forward:=0.0, Left:=CurrentLeft, Up:=90.0}, 
                Rotation := MakeRotationDegrees((/Verse.org/SpatialMath:)vector3{Up:=1.0}, 90.0), 
                Scale:= (/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}
            }
            Item.Entity.SetLocalTransform(T)

    PopTopItem<public>():?carried_item =
        if (CarriedItems.Length > 0):
            if (LastItem := CarriedItems[CarriedItems.Length - 1]):
                if (CarriedItems.Length > 1):
                    if (NewStack := CarriedItems.Slice[0, CarriedItems.Length - 1]):
                        set CarriedItems = NewStack
                else:
                    set CarriedItems = array{}
                
                UpdateStackPositions()
                return option{LastItem}
        return false

    DropTopItem<public>():void =
        MaybeItem := PopTopItem()
        if (Carried := MaybeItem?):
            # # Print("Dropped {Carried.Definition.Name}")
            # Detach from Player
            Carried.Entity.RemoveFromParent()
            # Logic to place on ground or destroy?
            # For now, just remove from parent (it disappears or stays at 0,0?)
            # Ideally re-parent to World root or Zone logic? 
            # Or just 'Delete' for this game logic if dropping deletes?
            # User said "Dispose no logic". RemoveFromParent is correct.

    # Logic to optimize loop
    # We can use a 'logic' signal or just check less frequently when empty.
    # Ideally: ItemAddedEvent.Await()
    
    # Scene Graph Parenting replaces manual Tick Loop
    # StackVisualLoop Removed

    UpdateVisualStack()<suspends>:void =
        # Deprecated logic replaced by parenting
        return

    # -------------------------------------------------------------------------
    # PAINT LOGIC
    # -------------------------------------------------------------------------

    UnlockPaint<public>(PaintEnum : base_paint_enum, Cost: int):void =
        Idx := GetPaintIndex(PaintEnum)
        # Check Persistent UnlockedPaints
        var IsUnlocked : int = 0
        if (PC := PersistenceComponent?, Val := PC.GetData().UnlockedPaints[Idx]):
            set IsUnlocked = Val

        if (IsUnlocked = 1):
             # # Print("Paint already unlocked.")
             return

        if (PC := PersistenceComponent?):
            PCGD := PC.GetData()
            if (CurrentGold := PCGD.Gold, CurrentGold >= Cost):
                RemoveGold(Cost)
                
                CurrentUnlocked := PCGD.UnlockedPaints
                var NewUnlocked : [int]int = CurrentUnlocked
                if (set NewUnlocked[Idx] = 1) {}
                
                ND := MakePlayerSaveData(PC.GetData(), ?UnlockedPaints := NewUnlocked)
                PC.SaveData(ND)
            else:
                if (GGM := GlobalGameManager[GetSession()], P := MyPlayer?):
                    GGM.HUDManager.ShowError(P, "NOT ENOUGH GOLD")
        else:
            # # Print("Not enough Gold to unlock paint.")
            if (GGM := GlobalGameManager[GetSession()], P := MyPlayer?):
                GGM.HUDManager.ShowError(P, "NOT ENOUGH GOLD")

    EquipPaint<public>(FloorIndex : int, PaintEnum : base_paint_enum):void =
        PaintIdx := GetPaintIndex(PaintEnum)
        
        # Check Persistent UnlockedPaints
        var IsUnlocked : int = 0
        if (PC := PersistenceComponent?, Val := PC.GetData().UnlockedPaints[PaintIdx]):
            set IsUnlocked = Val
        
        # Verify Ownership
        if (IsUnlocked = 1):
             # Apply Logic
             # # Print("EQUIPPED Paint {PaintIdx} to Floor {FloorIndex}.")
             
             ApplyPaintVisuals(FloorIndex, PaintEnum)
              
             if (PC := PersistenceComponent?):
                  CurrentApplied := PC.GetData().AppliedPaints
                  var NewApplied : [int]int = CurrentApplied
                  if (set NewApplied[FloorIndex] = PaintIdx) {}
                  
                  ND := MakePlayerSaveData(PC.GetData(), ?AppliedPaints := NewApplied)
                  PC.SaveData(ND)
        else:
             # # Print("ERROR: Attempted to equip locked paint.")

    ApplyPaintVisuals(FloorIndex : int, PaintEnum : base_paint_enum):void =
        if (MM := GetGlobalMapManager()?, GM := GetGlobalGameManager()?):
             # Fetch Material
             var PaintMat : ?material = false
             # Use generic Default? 
             if (PaintEnum = base_paint_enum.Default):
                 set PaintMat = false # No override
             else:
                 Idx := GetPaintIndex(PaintEnum)
                 if (FoundMat := GM.PaintCatalog[Idx]):
                     set PaintMat = option{FoundMat}
             
             # Apply
             for (Idx -> Base : MM.PlayerBases):
                MaybeOwner := Base.GetOwner()
                if (Owner := MaybeOwner?, Owner = MyPlayer?):
                    Base.ApplyPaintToFloor(FloorIndex, PaintMat)
                    return

    RestorePaints<public>():void =
        # Called on Init/Respawn to restore visuals
        if (PC := PersistenceComponent?):
            SavedApplied := PC.GetData().AppliedPaints
            for (FloorIdx -> PaintIdx : SavedApplied):
                Enum := GetPaintFromIndex(PaintIdx)
                ApplyPaintVisuals(FloorIdx, Enum)
