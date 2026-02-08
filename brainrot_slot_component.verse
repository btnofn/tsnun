using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/SpatialMath }
using { /Verse.org/Random }
using { Texturs }
using { Meshes }

brainrot_slot_component<public> := class<final_super>(component):

        # Visual Configuration
        @editable
        FloorIndex<public> : int = 0
        @editable
        SlotIndex<public> : int = 0
        
        # Volume for Money Collection
        @editable
        CollectionVolume : volume_device = volume_device{}
        
        # State
        var IsSlotVisible : logic = true
        
        FlagPlaceholder : int = 0

        ShowSlot<public>():void =
            if (not IsSlotVisible?):
                set IsSlotVisible = true
                
                # Retrieve Current Transform (Preserve Editor Rotation/XY)
                CurrentT := Entity.GetLocalTransform()
                CurrentPos := CurrentT.Translation
                
                # Only modify Z (Up) -> 0.0 (Visible)
                NewPos :=(/Verse.org/SpatialMath:)vector3{Forward := CurrentPos.Forward, Left := CurrentPos.Left, Up := 0.0}
                
                NewT := (/Verse.org/SpatialMath:)transform{
                    Translation:=NewPos, 
                    Rotation:=CurrentT.Rotation, 
                    Scale:=CurrentT.Scale
                }
                
                Entity.SetLocalTransform(NewT)
                # # Print("DEBUG [Slot {FloorIndex}-{SlotIndex}]: Shown (Z Reset).")

        HideSlot<public>():void =
            if (IsSlotVisible? or FloorIndex > 0):
                set IsSlotVisible = false
                
                # Retrieve Current Transform
                CurrentT := Entity.GetLocalTransform()
                CurrentPos := CurrentT.Translation
                
                # Local Z -> -3500.0 (Hidden)
                # Ensure we don't drift XY
                NewPos :=(/Verse.org/SpatialMath:)vector3{Forward := CurrentPos.Forward, Left := CurrentPos.Left, Up := -3500.0}

                NewT := (/Verse.org/SpatialMath:)transform{
                    Translation:=NewPos, 
                    Rotation:=CurrentT.Rotation, 
                    Scale:=CurrentT.Scale
                }

                Entity.SetLocalTransform(NewT)
                # # # Print("DEBUG [Slot {FloorIndex}-{SlotIndex}]: Hidden.")
        
        # State
        var CurrentBrainrot : ?brainrot_type = false
        var IsOccupied : logic = false
        var AccumulatedGold : float = 0.0
        var MoneyVisualEntity : ?entity = false
        # State
        var IncomeLoopActive : logic = false
        var IsOpening : logic = false # Lock during LB opening
        
        # Force Asset Refresh (Transient)
        var StaleDataCleaner : int = 0
        
        # State
        var BrainrotLevel : int = 0
        var OwnerPlayer : ?player = false
        var CurrentEntity : ?entity = false
        
        # Visuals
        var MoneyMaterial : ?Texturs.MI_MoneyDynamic = false
        
        # Texts
        Str_Place : string = "Place"
        Str_Manage : string = "Manage"
        Str_Open : string = "OPEN!"

        SetupInteractables():void =
            # # Print("DEBUG [Slot {SlotIndex}]: SetupInteractables Started... Searching children.")
            
            # 1. Money Zone Discovery
            MoneyZoneEntities := for(E : Entity.FindDescendantEntitiesWithComponent(money_zone_component)) do E
            # # # Print("DEBUG [Slot {SlotIndex}]: Found {MoneyZoneEntities.Length} Money Zones.")
            
            for (MoneyEnt : MoneyZoneEntities):
                # Fetch Interactable Message Component (Custom)
                if (Interactable := MoneyEnt.GetComponent[interactable_message_component]):
                    Interactable.SucceededEvent.Subscribe(OnCollectMoney)
                    # # # Print("DEBUG [Slot {SlotIndex}]: Connected Money Zone (Custom Interactable).")
                    
                    # Find Visual Mesh in Descendants
                    MeshEntities := for(E : MoneyEnt.FindDescendantEntitiesWithComponent(mesh_component)) do E
                    for (MeshEnt : MeshEntities):
                        # SPECIFIC MESH CHECK (Visual Upgrade)
                        if (MeshComp := MeshEnt.GetComponent[Meshes.SM_FloorPlane]):
                            set MoneyVisualEntity = option{MeshEnt}
                            # Assign Dynamic Material (Lazy Init)
                            NewMat := Texturs.MI_MoneyDynamic{}
                            set MoneyMaterial = option{NewMat}
                            set MeshComp.Material_0 = NewMat
                            # # Print("DEBUG [Slot {SlotIndex}]: Found FloorPlane and assigned New Material.")
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: ERROR - Money Zone Entity missing interactable_message_component!")

            # 2. Placement Zone Discovery
            # Store in Class Member
            set PlaceZoneEntities = for(E : Entity.FindDescendantEntitiesWithComponent(placement_zone_component)) do E
            # # Print("DEBUG [Slot {SlotIndex}]: Found {PlaceZoneEntities.Length} Placement Zones.")
            
            for (PlaceEnt : PlaceZoneEntities):
                # Fetch Interactable Message Component (Custom)
                if (Interactable := PlaceEnt.GetComponent[interactable_message_component]):
                    Interactable.SucceededEvent.Subscribe(OnPlacementInteracted)
                    # # Print("DEBUG [Slot {SlotIndex}]: Connected Placement Zone (Custom Interactable).")
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: ERROR - Placement Zone Entity missing interactable_message_component!")
        
        OnPlacementInteracted(Agent : agent):void =
            if (P := player[Agent]):
                # 1. Ownership Check
                # Find Base Manager up the hierarchy
                BaseMgrs := for(C : Entity.FindAncestorComponents(player_base_manager_component)) do C
                if (BaseMgr := BaseMgrs[0]):
                    MaybeOwner := BaseMgr.GetOwner()
                    if (Owner := MaybeOwner?, Owner = P):
                        # Authorized
                        NoOp := 0 
                    else:
                        # # Print("ACCESS DENIED: You do not own this Base.")
                        return
                else:
                    # # Print("ERROR: Slot is not part of a valid Base hierarchy!")
                    return
                     
            # Proceed
            if (IsOccupied?):
                if (IsOpening?):
                    # # Print("DEBUG [Slot {SlotIndex}]: Opening in progress. Ignored.")
                    return

                # Lucky Block Check
                var IsLucky : logic = false
                MaybeLBM := FindLuckyBlockManager()
                
                if (Item := CurrentBrainrot?, LBM := MaybeLBM?):
                    LMBILB := LBM.IsLuckyBlock(Item.ID)
                    if (LMBILB?):
                        set IsLucky = true

                if (IsLucky?):
                    # # Print("DEBUG [Slot {SlotIndex}]: Lucky Block Interacted! Opening...")
                    spawn { OpenLuckyBlock(Agent) }
                else: 
                    # # Print("DEBUG [Slot {SlotIndex}]: Manage Mode Interacted.")
                    if (P := player[Agent]):
                        # Open UI
                        ShowBrainrotManagementUI(P, Self)
                    
            else:
                # # Print("DEBUG [Slot {SlotIndex}]: Place Mode Interacted.")
                AttemptPlacement(Agent)

        AttemptPlacement(Agent : agent):void =
            if (P := player[Agent]):
                # Set Owner for Income Logic
                set OwnerPlayer = option{P}
                
                # Global Lookup
                # Global Lookup with Diagnostics
                var FoundController : ?player_controller_component = false
                if (MM := GetGlobalMapManager()?):
                    if (MP := MM.ActiveControllers[P]):
                        set FoundController = option{MP}
                    else:
                        # # Print("DEBUG [Slot {SlotIndex}]: FAILURE - MapManager found, but Player NOT in ActiveControllers.")
                        # # # Print("DEBUG: Active Keys Check: {MM.ActiveControllers.Length} controllers registered.")
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: FAILURE - GlobalMapManager NOT found in Session.")
                
                if (Controller := FoundController?):
                    MaybeItem  := Controller.PopTopItem()
                    if (Carried := MaybeItem?):
                        # # Print("DEBUG [InteractionEvent]: Slot {SlotIndex} Floor {FloorIndex} - Placing Item: {Carried.Definition.Name}")
                        PlaceBrainrot(Carried, Agent)
                    else:
                        # # Print("DEBUG [InteractionEvent]: Slot {SlotIndex} Floor {FloorIndex} - Failed: Player Empty Handed.")
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: CRITICAL - Player Controller NOT FOUND.")

        RetrieveBrainrot(Controller : player_controller_component):void =
            if (Item := CurrentBrainrot?, Ent := CurrentEntity?):
                # Try to give back to player
                if (Controller.CanCarryMore()?):
                    # 1. Force Collect Money if any
                    if (AccumulatedGold > 0.0):
                        # # Print("DEBUG: Auto-collecting {AccumulatedGold} Gold before retrieval...")
                        if (AccInt := Round[AccumulatedGold]):
                            Controller.AddGold(AccInt)
                        set AccumulatedGold = 0.0
                        if (Mat := MoneyMaterial?):
                            set Mat.Value = 0.0
                        
                    # 2. Give Item Back
                    # Detach from Slot/Zone
                    Ent.RemoveFromParent()
                    Controller.AddBrainrotToStack(Item, Ent)
                    # # Print("DEBUG [Slot {SlotIndex}]: Returned {Item.Name} to player.")
                    
                    # 3. Persistence Update (Remove)
                    Controller.RemovePlacedBrainrot(SlotIndex, FloorIndex)
                    
                    # Reset State Only on Success
                    SetPlacementText(Str_Place)
                    set IsOccupied = false
                    set CurrentBrainrot = false
                    set BrainrotLevel = 0
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: FAILED - Inventory Full (Capacity Reached).")
                    # Do NOT reset state, player couldn't take it.
            
            else:
                # Fallback if prop lost??
                # # Print("DEBUG [Slot {SlotIndex}]: ERROR - Missing Item or Entity during Retrieve.")
                
            set CurrentEntity = false
            set IncomeLoopActive = false 
            # # Print("DEBUG [Slot {SlotIndex}]: Slot Cleared.")

        PlaceBrainrot(Carried : carried_item, Agent : agent):void =
            Item := Carried.Definition
            Ent := Carried.Entity
            
            # # Print("DEBUG [Slot {SlotIndex}]: Placing {Item.Name}...")

            # SYNCHRONIZATION FIX: Restore Level from Entity if applied
            var Level : int = 0
            var Mutation : brainrot_mutation = brainrot_mutation.None
            
            if (Comp := Ent.GetComponent[brainrot_component]):
                ExistingLevel := Comp.GetLevel()
                set Mutation = Comp.GetMutation() # Capture Mutation from Entity
                if (ExistingLevel > 0):
                    set Level = ExistingLevel
                    # Print("DEBUG [Slot {SlotIndex}]: Restored Level {Level} from Entity State.")
                else: 
                     # Print("DEBUG [Slot {SlotIndex}]: Entity reported Level 0 (Default).")

            # Call Unified Helper
            if (P := player[Agent]):
                FinalizePlacement(Ent, Item, Level, Mutation, P, false)
                
            # Check Ownership / Theft
            if (OriginalOwner := Carried.OriginalOwner?):
                if (OriginalOwner <> Agent):
                    # Print("DEBUG: STEALING Brainrot from another player/source!")
            else:
                # Print("DEBUG: Claiming Wild Brainrot.")

            # Persistence Hook
            if (Owner := OwnerPlayer?, MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Owner]):
                # Fetch Extended Data - Use captured Mutation or from Entity (should be same)
                var MutIndex : int = GetMutationIndex(Mutation)

                # Use Actual ID
                Info := placed_brainrot_info{ 
                    BrainrotID := Item.ID, 
                    Level := Level, 
                    FloorIndex := FloorIndex, 
                    SlotIndex := SlotIndex,
                    MutationIndex := MutIndex,
                    Rarity := GetRarityIndex(Item.Rarity)
                }
                Controller.UpdatePlacedBrainrot(SlotIndex, FloorIndex, Info)

                # UNLOCK INDEX ENTRY
                if (PC := Controller.Entity.GetComponent[persistence_component]):
                    PC.UnlockBrainrot(Item.ID, MutIndex)

        IncomeLoop()<suspends>:void =
            # Print("DEBUG [Slot {SlotIndex}]: Income Loop Started.")
            loop:
                if (not IncomeLoopActive?):
                    break

                Sleep(1.0)
                
                if (Brainrot := CurrentBrainrot?):
                    # Dynamic Income
                    Income := CalculateCurrentIncome()
                    set AccumulatedGold += Income
                    # Visual Update
                    if (Mat := MoneyMaterial?):
                        set Mat.Value = AccumulatedGold
                    # # # Print("DEBUG [Slot {SlotIndex}]: +{Income} Gold.")

        OnCollectMoney(Agent : agent, ?PlaySound : logic = true):void =
            if (AccumulatedGold > 0.0):
                # # Print("DEBUG [Slot {SlotIndex}]: Collecting {AccumulatedGold} Gold...")
                if (P := player[Agent]):
                    # Global Lookup for Money
                    if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[P]):
                        if (AccInt := Round[AccumulatedGold]):
                            Controller.AddGold(AccInt)
                            if (PlaySound?, GM := GlobalGameManager[GetSession()]):
                                GM.PlayMoneySound(Agent)
                            # # Print("DEBUG [Slot {SlotIndex}]: Gold Transferred to Player.")
                    else:
                        # # Print("DEBUG [Slot {SlotIndex}]: Could not find Controller for Money Transfer.")
 
                set AccumulatedGold = 0.0
                if (Mat := MoneyMaterial?):
                    set Mat.Value = 0.0
            else:
                # # Print("DEBUG [Slot {SlotIndex}]: Collection Failed - No Gold.")


        OnVolumeEnter(Agent : agent):void =
            if (P := player[Agent]):

                var IsAuthorized : logic = false
                
                if (StoredOwner := OwnerPlayer?, StoredOwner = P):
                     set IsAuthorized = true
                else:
                    # Dynamic Fallback: Check Base Hierarchy
                    BaseMgrs := for(C : Entity.FindAncestorComponents(player_base_manager_component)) do C
                    if (BaseMgr := BaseMgrs[0]):
                        MaybeRealOwner := BaseMgr.GetOwner()
                        if (RealOwner := MaybeRealOwner?, RealOwner = P):
                            set IsAuthorized = true
                            set OwnerPlayer = option{P} # Cache it
                            
                if (IsAuthorized?):
                    OnCollectMoney(Agent)
                # else:
                #    # # Print("DEBUG: Player entered volume but is not owner.")

        # ... Utils ...

        UpgradeBrainrot<public>(Controller : player_controller_component):void =
            # SAFEGUARD: Prevent Upgrading Lucky Blocks
            MaybeLBM := FindLuckyBlockManager()
            if (Item := CurrentBrainrot?, LBM := MaybeLBM?):
                LBMILB := LBM.IsLuckyBlock(Item.ID)
                if (LBMILB?):
                    # # Print("DEBUG [Slot {SlotIndex}]: Cannot upgrade Lucky Block! (Item ID: {Item.ID})")
                    return
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: Item {Item.ID} is NOT a Lucky Block. Proceeding.")

            if (Brainrot := CurrentBrainrot?):
                Cost := GetUpgradeCost()
                if (CostInt := Round[Cost]):
                    # FIX: Verify funds before removing
                    CGG := Controller.GetGold()
                    if (CGG >= CostInt):
                        Controller.RemoveGold(CostInt)
                        set BrainrotLevel += 1
                        # # Print("DEBUG [Slot {SlotIndex}]: Upgraded to Level {BrainrotLevel} for {CostInt} Gold.")
                        
                        # Visual Update (Infos Component)
                        if (Ent := CurrentEntity?, BrComp := Ent.GetComponent[brainrot_component]):
                            BrComp.SetLevel(BrainrotLevel, Brainrot.BaseIncomePerSecond * 1.0)
                            # Print("[Slot {SlotIndex}] UPGRADE SUCCESS: Synced Entity Level to {BrainrotLevel}")
                            
                            if (GM := GlobalGameManager[GetSession()], P := Controller.MyPlayer?, A := agent[P]):
                                GM.PlayUpgradeSound(A)
                                
                            # # Print("DEBUG [Slot {SlotIndex}]: Visual Update Triggered via BrainrotComponent for Level Up.")
                        else:
                            # Print("[Slot {SlotIndex}] CRITICAL ERROR: Could not access BrainrotComponent during Upgrade! Entity Level DESYNCED.")
                    else:
                        if (GGM := GlobalGameManager[GetSession()], P := Controller.MyPlayer?):
                            GGM.HUDManager.ShowError(P, "NOT ENOUGH GOLD")

                        # Persistence Hook (Update Level)
                        # Use existing ID from CurrentBrainrot
                        var CurrentID : string = "default_id"
                        var CurrentMut : int = 0
                        
                        if (CB := CurrentBrainrot?):
                            set CurrentID = CB.ID
                            if (EntVal := CurrentEntity?, Comp := EntVal.GetComponent[brainrot_component]):
                                set CurrentMut = GetMutationIndex(Comp.GetMutation())

                        Info := placed_brainrot_info{ 
                            BrainrotID := CurrentID, 
                            Level := BrainrotLevel, 
                            FloorIndex := FloorIndex, 
                            SlotIndex := SlotIndex,
                            MutationIndex := CurrentMut,
                            # Persist Rarity from Definition
                            Rarity := if (Def := CurrentBrainrot?) then GetRarityIndex(Def.Rarity) else 0
                        }
                        Controller.UpdatePlacedBrainrot(SlotIndex, FloorIndex, Info)
                        # Saved automatically via Updates
                else:
                    # # Print("DEBUG [Slot {SlotIndex}]: Not enough Gold for Upgrade).")

        GetUpgradeCost<public>() : float =
            # Formula: BaseIncome * (1.5 ^ (Level-1))
            # Note: Verse Power function 'Pow' is in /Verse.org/Simulation/Math or similar? 
            # Actually standard Power is 'Pow(Base, Exp)'.
            if (Brainrot := CurrentBrainrot?):
                # Iterative calc since Pow might be tricky with imports
                var Multiplier : float = 1.0
                for (I := 1..BrainrotLevel):
                    set Multiplier *= 1.5
                    
                return Brainrot.BaseIncomePerSecond * Multiplier
            return 0.0

        # [SCENE GRAPH PURITY] - Autonomous Income Logic
        # No external manager drives this. The component is self-sufficient.
        
        IsActiveSlot<public>():logic =
            return IsOccupied

        # Refactored Income Logic
        # Removed 'transacts' to allow Session-based global lookups safely during gameplay.
        GetIncomeRate<public>() : float =
            if (Brainrot := CurrentBrainrot?):
                # 1. Level Multiplier (1.25^Level)
                # Optimization: Pre-calculate exponents or use recursive? Loop is fine for small levels.
                var LevelMultiplier : float = 1.0
                for (I := 1..BrainrotLevel):
                    set LevelMultiplier *= 1.25
                
                # 2. Rebirth Multiplier (Global)
                var Multiplier : float = 1.0
                # STRICT LOOKUP: Need Controller/Owner context for Rebirths?
                # The prompt implies strict hierarchy. 
                # Ideally we get this from the OWNER'S PlayerControllerComponent.
                # But 'GetIncomeRate' is public/visual.
                
                # We attempt to find our owner.
                if (Owner := OwnerPlayer?, MM := GetGlobalMapManager()?, PCC := MM.ActiveControllers[Owner]):
                     if (PC := PCC.Entity.GetComponent[persistence_component]):
                         # Rebirth multiplier logic usually resides in RebirthComponent or Controller?
                         # Fallback to Global Manager if necessary, but strictly typed.
                         if (RM := GlobalRebirthManager[GetSession()]):
                             set Multiplier = RM.GetIncomeMultiplier(Owner)

                # 3. Mutation Multiplier
                var MutMultiplier : float = 1.0
                if (Ent := CurrentEntity?, BrComp := Ent.GetComponent[brainrot_component]):
                    set MutMultiplier = BrComp.GetMutationMultiplier(BrComp.GetMutation())

                return Brainrot.BaseIncomePerSecond * LevelMultiplier * Multiplier * MutMultiplier
            return 0.0

        GetSellPrice<public>() : int =
            Income := GetIncomeRate()
            # Sell for 30 seconds of income
            if (Price := Floor[Income * 30.0]):
                return Price
            return 0

        SellBrainrot<public>(Controller : player_controller_component):void =
            if (IsOccupied?, Item := CurrentBrainrot?):
                Price := GetSellPrice()
                Controller.AddGold(Price)
                
                # Persistence cleanup
                Controller.RemovePlacedBrainrot(SlotIndex, FloorIndex)
                
                # Physical cleanup (returns to pool)
                ClearSlot()
                
                # Feedback
                if (GM := GlobalGameManager[GetSession()], P := Controller.MyPlayer?, A := agent[P]):
                    GM.PlayMoneySound(A)
                    # Print("[Slot {SlotIndex}] SOLD {Item.Name} for {Price} Gold.")

        # Dedicated Runtime Loop
        CalculateCurrentIncome():float =
            return GetIncomeRate()

        # Cache Entities for Text Updates
        var PlaceZoneEntities : []entity = array{}

        SetPlacementText(Txt : string):void =
            for (Ent : PlaceZoneEntities):
                if (Comp := Ent.GetComponent[interactable_message_component]):
                    Comp.SetInteractMessage(Txt)

        OnBeginSimulation<override>():void =
            SetupInteractables()
            
            # Subscribe to Volume
            CollectionVolume.AgentEntersEvent.Subscribe(OnVolumeEnter)
            
            SetPlacementText(Str_Place) # Default State
            
            # Default to Hidden if not F0
            if (FloorIndex = 0):
                ShowSlot()
            else:
                HideSlot()

        ForcePlace<public>(Info : placed_brainrot_info, Owner : player):void =
            # # Print("DEBUG [Slot {SlotIndex}]: RESTORING Brainrot {Info.BrainrotID} (Lvl {Info.Level})...")
            
            # 1. Fetch Definition from Global Catalog
            var MaybeItem : ?brainrot_type = false
            
            # Use SceneGraph Component via Map Manager
            if (MM := GetGlobalMapManager()?, CatalogComp := MM.Entity.GetComponent[brainrot_catalog_component]):
                set MaybeItem = CatalogComp.GetBrainrotByID(Info.BrainrotID)
            else:
                # # Print("CRITICAL: brainrot_catalog_component NOT FOUND via Global Map Manager!")
                
            if (Item := MaybeItem?):
                # Restore Mutation Logic
                MutationEnum := GetMutationFromIndex(Info.MutationIndex)
                
                # 2. Visual Restoration
                # Instantiate Scene Graph Entity from Base Logic
                # Use BrainrotToEntity instead of placeholder
                Print("DEBUG [Slot {SlotIndex}]: ForcePlace Requesting Entity: {Info.BrainrotID}")
                MaybeNewEnt := BrainrotToEntity(Info.BrainrotID, ?Mutation := MutationEnum)
                
                if (NewEnt := MaybeNewEnt?):
                    Print("DEBUG [Slot {SlotIndex}]: ForcePlace SUCCESS. Entity Spawned.")
                    # Apply Configuration
                    if (BrainComp := NewEnt.GetComponent[brainrot_component]):
                        # Need NameIndex for consistency
                        var NameIndex : int = 0
                        # Try finding Catalog via MapManager (Shared Entity assumption)
                        if (MM := GetGlobalMapManager()?, Catalog := MM.Entity.GetComponent[brainrot_catalog_component]):
                            set NameIndex = Catalog.GetAlphabeticalIndex(Item.ID)
                        else:
                            # # Print("[Slot] Warning: Could not find brainrot_catalog_component via MapManager.")
                            
                        BrainComp.SetLevel(Info.Level, Item.BaseIncomePerSecond)
                        # Restore Mutation BEFORE Init to ensure visuals
                        BrainComp.SetMutation(MutationEnum)
                        # Set Def and Wild=False
                        BrainComp.SetDefinition(Item, NameIndex, ?IsWild := false)
                            
                    # Unified Finalize (IsRestoration = true)
                    FinalizePlacement(NewEnt, Item, Info.Level, MutationEnum, Owner, true)
                    
                    # # Print("DEBUG [Slot {SlotIndex}]: Restoration Complete.")
                else:
                    # # Print("CRITICAL: Failed to spawn Entity for restoration.")
            
            else:
                # # Print("ERROR: Could not find BrainrotDefinition for ID {Info.BrainrotID}")

        FinalizePlacement(Ent : entity, Item : brainrot_type, Level : int, Mutation : brainrot_mutation, Owner : player, IsRestoration : logic):void =
            # 1. Update Internal State
            set IsOccupied = true
            set CurrentBrainrot = option{Item}
            set CurrentEntity = option{Ent}
            set BrainrotLevel = Level
            if (not IsRestoration?):
                set OwnerPlayer = option{Owner}

            # 2. Determine Text (Lucky Block vs Manage)
            MaybeLBM := FindLuckyBlockManager()
            IsLucky := if (LBM := MaybeLBM?) then LBM.IsLuckyBlock(Item.ID) else false
             
            if (IsLucky?):
                SetPlacementText(Str_Open)
            else:
                SetPlacementText(Str_Manage)

            # 3. Parenting logic
            if (not IsRestoration?):
                # Detach from Player/Source
                Ent.RemoveFromParent()

            # Find Zone
            ZoneEntities := Entity.FindDescendantEntitiesWithComponent(placement_zone_component)
            for (PlaceEnt : ZoneEntities):
                # Parent to Zone
                PlaceEnt.AddEntities(array{Ent})
                
                # Reset Transform (-90 deg)
                T := (/Verse.org/SpatialMath:)transform{
                    Translation:=(/Verse.org/SpatialMath:)vector3{}, 
                    Rotation:=MakeRotationDegrees((/Verse.org/SpatialMath:)vector3{Up:=1.0}, -90.0), 
                    Scale:=(/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}
                }
                Ent.SetLocalTransform(T)
                # Break after first? Yes, usually one zone.
                 
            # 4. Component Setup
            if (Comp := Ent.GetComponent[brainrot_component]):
                # Ensure Visuals Valid (New Check)
                Comp.EnsureVisualsValid()
             
            # Disable Interaction
            if (IM := Ent.GetComponent[interactable_message_component]):
                IM.Disable()
                
            # Pause Timer
            if (LC := Ent.GetComponent[brainrot_lifetime_component]):
                LC.SetPaused(true)
        
            if (IsRestoration?):
                # Additional cleanup for restoration
                if (BrComp := Ent.GetComponent[brainrot_component], IC := BrComp.InfosComponent?):
                    IC.HideLifetime()

            # 5. Start Income
            set IncomeLoopActive = true
            spawn{ IncomeLoop() }
             
             Print("DEBUG [Slot {SlotIndex}]: FinalizePlacement Complete. (Restoration: {if (IsRestoration?) then "True" else "False"})")
             if (Ent.GetComponent[brainrot_component]):
                 Print("DEBUG [Slot {SlotIndex}]: Verified Component: brainrot_component [OK]")
             else:
                 Print("DEBUG [Slot {SlotIndex}]: Verified Component: brainrot_component [MISSING]!")
             
             if (Ent.GetComponent[interactable_message_component]):
                 Print("DEBUG [Slot {SlotIndex}]: Verified Component: interactable_message_component [OK]")
             else:
                 Print("DEBUG [Slot {SlotIndex}]: Verified Component: interactable_message_component [MISSING]!")

        OpenLuckyBlock(Agent : agent)<suspends>:void =
            if (IsOpening?):
                return
            set IsOpening = true # Lock

            # 1. Validation
            if (LuckyItem := CurrentBrainrot?, Ent := CurrentEntity?):
                if (LBM := GlobalLuckyBlockManager[GetSession()]):
                
                    # Debounce/Lock - Disable interaction to prevent spam while rolling
                    if (IM := Ent.GetComponent[interactable_message_component]):
                        IM.Disable()

                    # 1.5 Get Mutation from Entity (New Requirement)
                    var CurrentMutation : brainrot_mutation = brainrot_mutation.None
                    if (BrComp := Ent.GetComponent[brainrot_component]):
                        set CurrentMutation = BrComp.GetMutation()
                        # # Print("DEBUG [Slot]: Opening Lucky Block with Mutation Index: {GetMutationIndex(CurrentMutation)}")

                    # 2. Roll Loot
                    MaybeLootID := LBM.RollLoot(LuckyItem.ID, CurrentMutation)
                    
                    if (FinalLootID := MaybeLootID?):
                        # 3. VERIFY DEFINITION EXISTS (Safety Check)
                        S := GetSession()
                        var TargetDef : ?brainrot_type = false
                        var NameIndex : int = 0
                        
                        if (Catalog := GlobalBrainrotCatalog[S]):
                            # Ensure we unwrap the option correctly without assuming failure context
                            MaybeDef := Catalog.GetBrainrotByID(FinalLootID)
                            if (FoundDef := MaybeDef?):
                                set TargetDef = option{FoundDef}
                                # Calculate Index for Visuals
                                set NameIndex = Catalog.GetAlphabeticalIndex(FinalLootID)
                            else:
                                # # Print("CRITICAL: Definition missing for rolled loot '{FinalLootID}'. Aborting Open.")
                        else:
                            # # Print("CRITICAL: Catalog system missing. Aborting.")

                        # PROCEED ONLY IF VALID
                        if (Def := TargetDef?):
                             
                            # 4. Mutation
                            Mutation := CurrentMutation # Use the mutation of the block we just opened
                            # # Print("DEBUG [Slot {SlotIndex}]: Rolled Loot: {FinalLootID}. Mutation: {GetMutationIndex(Mutation)}")

                            # 5. IMMEDIATE SAVE
                            if (Owner := OwnerPlayer?, MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Owner]):
                                    Info := placed_brainrot_info{ 
                                    BrainrotID := FinalLootID, 
                                    Level := 0, 
                                    FloorIndex := FloorIndex, 
                                    SlotIndex := SlotIndex 
                                }
                                Controller.UpdatePlacedBrainrot(SlotIndex, FloorIndex, Info)
                                # Saved automatically via Updates
                                
                                # UNLOCK INDEX ENTRY (Lucky Block Reveal)
                                if (PC := Controller.Entity.GetComponent[persistence_component]):
                                    # Lucky Blocks give Brainrots at mutation 0 usually, or specific?
                                    # LBM.GetActiveEventMutation() returns the mutation index actually!
                                    PC.UnlockBrainrot(FinalLootID, GetMutationIndex(Mutation))
                                    # # Print("DEBUG [Slot {SlotIndex}]: Lucky Block Reveal Unlocked: {FinalLootID}")

                                # # Print("DEBUG [Slot {SlotIndex}]: OPEN SAVE SECURED.")

                            # 6. Heartbeat Animation
                            Durations : []float = array{0.5, 0.4, 0.3, 0.2, 0.1}
                            for (Duration : Durations):
                                AnimateTransform(Ent, (/Verse.org/SpatialMath:)vector3{Forward:=0.7, Left:=0.7, Up:=1.5}, Duration / 2.0)
                                AnimateTransform(Ent, (/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}, Duration / 2.0)
                             
                            # 7. Swap Entities
                            Ent.RemoveFromParent() # Destroy Lucky Block
                            Print("DEBUG [Slot {SlotIndex}]: OpenLuckyBlock Requesting Entity: {FinalLootID}")
                            
                            MaybeNewEnt := BrainrotToEntity(FinalLootID, ?Mutation := Mutation)
                            if (NewEnt := MaybeNewEnt?):
                                Print("DEBUG [Slot {SlotIndex}]: OpenLuckyBlock SUCCESS. Entity Spawned.")
                                # Parent to Slot Zone
                                ZoneEntities := Entity.FindDescendantEntitiesWithComponent(placement_zone_component)
                                ZoneArray := for(Z : ZoneEntities) do Z
                                
                                if (TargetZone := ZoneArray[0]):
                                    TargetZone.AddEntities(array{NewEnt})
                                    
                                    # Reset Transform (-90 deg)
                                    T := (/Verse.org/SpatialMath:)transform{
                                        Translation:=(/Verse.org/SpatialMath:)vector3{}, 
                                        Rotation:=MakeRotationDegrees((/Verse.org/SpatialMath:)vector3{Up:=1.0}, -90.0), 
                                        Scale:=(/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}
                                    }
                                    NewEnt.SetLocalTransform(T)
                                    Print("DEBUG [Slot {SlotIndex}]: Entity Transform Applied (Scale 1.0, Rot -90). Parented to Zone.")
                                        
                                    # Apply Config
                                    if (Comp := NewEnt.GetComponent[brainrot_component]):
                                        Comp.SetDefinition(Def, NameIndex, ?IsWild := false)
                                        
                                        # Update State
                                        set CurrentBrainrot = option{Def}
                                        set CurrentEntity = option{NewEnt}
                                        
                                        Comp.SetMutation(Mutation)

                                        # Disable Interaction (Managed by Slot)
                                        if (NewIM := NewEnt.GetComponent[interactable_message_component]):
                                            NewIM.Disable()
                                        if (NewLC := NewEnt.GetComponent[brainrot_lifetime_component]):
                                            NewLC.SetPaused(true)

                                        # Update Text
                                        SetPlacementText(Str_Manage)
                                        
                                        # Reset Level
                                        set BrainrotLevel = 0
                                        
                                        # Start Income
                                        if (not IncomeLoopActive?):
                                            set IncomeLoopActive = true
                                            spawn{ IncomeLoop() }
                                            
                                        # # Print("DEBUG [Slot {SlotIndex}]: LUCKY BLOCK OPENED! Swapped to {FinalLootID}.")
                                        
                                        # FIX: Ensure Initialization is Player-Specific
                                        MaybeLBMRef := FindLuckyBlockManager()
                                        if (LBMRef := MaybeLBMRef?):
                                            LBMRef.InitializeBrainRotForPlayer(Comp, Agent)
                                    else:
                                        Print("CRITICAL: Failed to access Component on new entity {FinalLootID}")
                            else:
                                Print("CRITICAL: Failed to spawn entity prefab for {FinalLootID}! (BrainrotToEntity returned false)")
                                
                        else:
                            # Abort Cleanup
                            # # Print("Transaction Aborted due to missing definition.")
                            if (IM := Ent.GetComponent[interactable_message_component]):
                                IM.Enable() 
                                
                    else:
                        # # Print("CRITICAL: RollLoot returned fail (empty).")
                        if (IM := Ent.GetComponent[interactable_message_component]):
                            IM.Enable()
                else:
                    # # Print("CRITICAL: LuckyBlockManager not found!")
            
            set IsOpening = false # Unlock
 
        FindLuckyBlockManager():?lucky_block_manager_component =
            if (LBM := GlobalLuckyBlockManager[GetSession()]):
                return option{LBM}
            # # # Print("CRITICAL: Lucky Block Manager not found in Global Map!")
            return false

        
        AnimateTransform(Ent : entity, TargetScale : (/Verse.org/SpatialMath:)vector3, Duration : float)<suspends>:void =
            # Simple linear interpolation or just Set?
            # SceneGraph doesn't have 'MoveTo' on entity directly without Keyframed component usually?
            # If we don't have KeyframedComponent, we manually tick.
            # User mentioned "prefab lucky block qui auront dcoup le keyframed component".
            # If it has KeyframedComponent, we should use it?
            # But we don't have the API for KeyframedComponent in Verse yet standardly exposed as `PlayKeyframe`?
            # We will use manual Transform tick for maximum compatibility unless Keyframes are set up in Editor.
            # Manual Tick:
            StartTrans := Ent.GetLocalTransform()
            StartScale := StartTrans.Scale
            
            Steps := 10 # Resolution
            StepTime := Duration / (Steps * 1.0)
            
            for (I := 1..Steps):
                Alpha := (I * 1.0) / (Steps * 1.0)
                NewScale := Lerp(StartScale, TargetScale, Alpha)
                
                NewTrans := (/Verse.org/SpatialMath:)transform{
                    Translation:=StartTrans.Translation,
                    Rotation:=StartTrans.Rotation,
                    Scale:=NewScale
                }
                Ent.SetLocalTransform(NewTrans)
                Sleep(StepTime)
    # Reset Slot to Empty State (For Base Unassign)
    ClearSlot<public>():void =
        if (Ent := CurrentEntity?):
            Ent.RemoveFromParent()
        
        set CurrentEntity = false
        set CurrentBrainrot = false
        set IsOccupied = false
        set BrainrotLevel = 1
        set AccumulatedGold = 0.0
        set IncomeLoopActive = false
        
        # Reset Visuals
        if (Mat := MoneyMaterial?):
            set Mat.Value = 0.0
            
        SetPlacementText(Str_Place)
        # # Print("DEBUG [Slot {SlotIndex}]: Cleared & Reset.")
