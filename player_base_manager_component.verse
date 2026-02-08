using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Verse.org/Assets }

# Manages the 3-Floor hierarchy of the Player Base
player_base_manager_component<public> := class<final_super>(component):

    # Configuration
    @editable
    BaseIndex : int = 0
    
    # New Hardware Hooks for Assignment Visuals/Logic
    # @editable VFXSpawner : vfx_spawner_device = vfx_spawner_device{} # [DEPRECATED]
    @editable HomeVFXName : string = "NS_WhiteBaseIndicatorVFX" # Name or partial path to find
    
    @editable
    PlayerReference : player_reference_device = player_reference_device{}
    
    @editable
    SelectorDevice : class_and_team_selector_device = class_and_team_selector_device{}
    
    # State
    var UnlockedFloors : int = 0
    var FloorComponents : []player_base_floor_component = array{}
    var Owner : ?player = false
    var AutoCollectActive : logic = false
    
    # Entity VFX State
    var ClaimedVFXEntity : ?entity = false
    
    IsOwned<public>():logic =
        if (O := Owner?):
            return true
        false
        
    GetOwner<public>() : ?player = Owner
        
    AssignToPlayer<public>(P : player) : logic =
        # Print("DEBUG [Base {BaseIndex}]: AssignToPlayer requested.")
        if (Current := Owner?):
            if (Current = P):
                # Print("DEBUG [Base {BaseIndex}]: Player already owner. Refreshing state.")
                # Already owner, refresh state
                # VFXSpawner.Enable() 
                if (VFXEnt := ClaimedVFXEntity?, FXComp := VFXEnt.GetComponent[particle_system_component]):
                    FXComp.Enable()
                    VFXEnt.SetPresentableToPlayers(option{array{P}})

                if (A := agent[P]):
                    PlayerReference.Enable()
                    PlayerReference.Register(A)
                
                ChangeTeamOwner()
                return true
            else:
                # Print("WARNING [Base {BaseIndex}]: Attempted to assign owned base! Already owned by another player.")
                return false
  
        set Owner = option{P}
        Print("DEBUG [Base {BaseIndex}]: Assigned to NEW Player. Triggering delayed setup flow...")
        
        spawn{ DelayedAssignment(P) }
        return true

    DelayedAssignment(P : player)<suspends> : void =
        Sleep(2.0)
        # Verify ownership is still valid after delay
        if (Current := Owner?, Current = P):
            # 1. Activate Visuals
            # Search for Entity Child
            MaybeFoundVFX := FindVFXEntity(Entity)
            if (FoundVFX := MaybeFoundVFX?):
                Print("DEBUG [Base {BaseIndex}]: Found Home VFX Entity. Setting Visibility to Owner.")
                
                # Enable Component AND Filter Visibility
                if (FXComp := FoundVFX.GetComponent[particle_system_component]):
                    FXComp.Enable()
                
                FoundVFX.SetPresentableToPlayers(option{array{P}})
                set ClaimedVFXEntity = option{FoundVFX}
            else:
                Print("WARNING [Base {BaseIndex}]: Could NOT find Home VFX Entity with component.")
                
            if (A := agent[P]):
                PlayerReference.Enable()
                PlayerReference.Register(A)
                Print("DEBUG [Base {BaseIndex}]: Player Reference Registered & Shown.")
            
            # 2. Assign Team/Class (Refactored to match Brainrot)
            ChangeTeamOwner()
        
    ChangeTeamOwner() : void =
        if (Player := Owner?):
            # Print("DEBUG [Base {BaseIndex}]: ChangeTeamOwner for player.")
            # Hardware Assignment (Robust)
            SelectorDevice.ChangeTeam(Player)
            
            # 3. Load State
            if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player]):
                SavedLevel := Controller.GetBaseLevel()
                # Print("DEBUG [Base {BaseIndex}]: Found controller. Loading Saved Level {SavedLevel}.")
                UpdateBaseState(SavedLevel)
                # Print("DEBUG [Base {BaseIndex}]: Base updated to level {SavedLevel}.")
            else:
                # Print("DEBUG [Base {BaseIndex}]: Controller NOT FOUND yet. Defaulting state to 0.")
                UpdateBaseState(0) # Default

    Unassign<public>():void =
        # Print("DEBUG [Base {BaseIndex}]: Unassigning Base...")
        set Owner = false

        # 1. Disable Visuals
        # VFXSpawner.disable()
        if (VFXEnt := ClaimedVFXEntity?):
            # Hide from everyone: Deactivate Component
            if (FXComp := VFXEnt.GetComponent[particle_system_component]):
                FXComp.Disable()
            
            # Reset visibility just in case
            VFXEnt.SetPresentableToPlayers(option{array{}}) # Default everyone? or false? Doesn't matter if disabled.
            set ClaimedVFXEntity = false

        PlayerReference.Clear()
        # PlayerReference.Disable()
        
        # 2. Reset Logic (Lock Floors, Destroy Items)
        ResetToEmpty()

    ResetToEmpty():void =
        # Print("DEBUG [Base {BaseIndex}]: ResetToEmpty Triggered.")
        # 1. Lock Floors
        set UnlockedFloors = 0
        UpdateBaseState(0)
        
        # 2. Destroy All Placed Brainrots
        # Find all slot components and empty them
        AllSlots := Entity.FindDescendantComponents(brainrot_slot_component)
        for (Slot : AllSlots):
            SIAS := Slot.IsActiveSlot()
            if (SIAS = true):
                Slot.ClearSlot()
                 
        # Print("DEBUG [Base {BaseIndex}]: RESET to empty state finished.")

    OnBeginSimulation<override>():void =
        # 1. Discover Floors
        FindFloors()
        # 2. Setup Interaction
        SetupUpgradeInteraction()
        # 3. Ensure VFX OFF at start
        MaybeVFXEnt := FindVFXEntity(Entity)
        if (VFXEnt := MaybeVFXEnt?):
            if (FXComp := VFXEnt.GetComponent[particle_system_component]):
                FXComp.Disable()
            VFXEnt.SetPresentableToPlayers(option{array{}})

    FindFloors():void =
        FoundFloors := Entity.FindDescendantComponents(player_base_floor_component)
        var NewArray : []player_base_floor_component = array{}
        for (F : FoundFloors):
            set NewArray += array{F}
        set FloorComponents = NewArray
        # # Print("PlayerBaseManager: Found {FloorComponents.Length} Floors.")

    # --- Base Upgrade System ---
    
    # Interaction
    var UpgradeInteractable : ?interactable_message_component = false
    
    SetupUpgradeInteraction():void =
        # Look for a CHILD entity with interactable message component
        # We assume there is ONE main interaction point for the base upgrade.
        # Check Self
        if (Interact := Entity.GetComponent[interactable_message_component]):
            set UpgradeInteractable = option{Interact}
            Interact.SucceededEvent.Subscribe(OnUpgradeInteracted)
            # # Print("Base Upgrade Interaction Bound (Self).")
        else:
            # Check Descendants for Upgrade Console
            # We filter for entities that have interactable but are NOT slots or money zones
            InteractParams := Entity.FindDescendantEntitiesWithComponent(interactable_message_component)
            
            for (ChildEnt : InteractParams):
                if (Interact := ChildEnt.GetComponent[interactable_message_component]):
                    # Filter out slots (Money/Placement zones)
                    if (not ChildEnt.GetComponent[placement_zone_component] and not ChildEnt.GetComponent[money_zone_component]):
                        set UpgradeInteractable = option{Interact}
                        Interact.SucceededEvent.Subscribe(OnUpgradeInteracted)
                        # # Print("Base Upgrade Interaction Bound (Child).")
                        return

    OnUpgradeInteracted(Agent : agent):void =
        # Print("DEBUG [Base {BaseIndex}]: Upgrade Interaction Triggered.")
        if (P := player[Agent]):
            # Verify Owner
            if (O := Owner?, O = P):
                # Print("DEBUG [Base {BaseIndex}]: Owner Verified. Attempting Upgrade...")
                UpgradeBase(P)
            else:
                # Print("DEBUG [Base {BaseIndex}]: ACCESS DENIED - Not the Base Owner.")
                if (GM := GetGlobalGameManager()?):
                    GM.HUDManager.ShowError(P, "NOT YOUR BASE")
        else:
            # Print("DEBUG [Base {BaseIndex}]: Agent is not a player!")

    UpgradeBase(P : player):void =
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[P]):
            CurrentLevel := Controller.GetBaseLevel()
            NextLevel := CurrentLevel + 1
            Cost := GetUpgradeCost(NextLevel)
            
            # Print("DEBUG [Base {BaseIndex}]: Attempting Upgrade. Current: {CurrentLevel}, Target: {NextLevel}, Cost: {Cost}")
            
            if (NextLevel > 16):
                # Print("DEBUG [Base {BaseIndex}]: Max Level Reached. Aborting.")
                return
            CGG := Controller.GetGold()
            if (CGG >= Cost):
                # Print("DEBUG [Base {BaseIndex}]: Sufficient Gold. Upgrading...")
                Controller.RemoveGold(Cost)
                Controller.SetBaseLevel(NextLevel) # Updates Save Data
                UpdateBaseState(NextLevel)
                UpdateUpgradeText(NextLevel + 1)
                
                if (GM := GetGlobalMapManager()?, RealGM := GlobalGameManager[GetSession()], A := agent[P]):
                    RealGM.PlayUpgradeSound(A)

                # Print("DEBUG [Base {BaseIndex}]: Upgrade SUCCESSFUL. New Level: {NextLevel}.")
            else:
                # Print("DEBUG [Base {BaseIndex}]: FAILED - Not enough Gold! Have: {CGG}, Need: {Cost}.")
                if (GM := GetGlobalGameManager()?):
                    GM.HUDManager.ShowError(P, "NOT ENOUGH GOLD")
                
    GetUpgradeCost(Level : int) : int =
        if (Level = 1):
            return 1000000
        if (Level = 2):
            return 5000000
        if (Level = 3):
            return 25000000
        if (Level = 4):
            return 75000000
        if (Level = 5):
            return 150000000
        if (Level = 6):
            return 500000000
        if (Level = 7):
            return 1000000000
        if (Level = 8):
            return 2500000000
        if (Level = 9):
            return 10000000000
        if (Level = 10):
            return 25000000000
        if (Level = 11):
            return 50000000000
        if (Level = 12):
            return 100000000000
        if (Level = 13):
            return 250000000000
        if (Level = 14):
            return 500000000000
        if (Level = 15):
            return 1000000000000
        if (Level = 16):
            return 5000000000000
        return 1000000

    UpdateUpgradeText(NextLevel : int):void =
        if (UI := UpgradeInteractable?):
            Cost := GetUpgradeCost(NextLevel)
            msg := "Upgrade Base\nLvl {NextLevel}\nCost: {Cost}"
            UI.SetInteractMessage(msg)

    UpdateBaseState<public>(Level : int):void =
        # Print("DEBUG [Base {BaseIndex}]: Updating Base State to Level {Level}")
        UpdateUpgradeText(Level + 1)

        # 1. Update Floors
        # Floor 1 opens at Level 1+
        if (Level >= 1):
            MaybeF1 := GetFloor(1)
            if (F1 := MaybeF1?):
                F1.ShowFloor()
        else:
            MaybeF1 := GetFloor(1)
            if (F1 := MaybeF1?):
                F1.HideFloor()
             
        # Floor 2 opens at Level 9+
        if (Level >= 9):
            MaybeF2 := GetFloor(2)
            if (F2 := MaybeF2?):
                F2.ShowFloor()
        else:
            MaybeF2 := GetFloor(2)
            if (F2 := MaybeF2?):
                F2.HideFloor()

        # 2. Update Slots
        AllSlots := Entity.FindDescendantComponents(brainrot_slot_component)
        
        for (SlotComp : AllSlots):
            ShouldShow := CheckSlotUnlock(SlotComp.FloorIndex, SlotComp.SlotIndex, Level)
            if (ShouldShow?):
                SlotComp.ShowSlot()
            else:
                SlotComp.HideSlot()
                    
    CheckSlotUnlock(FloorIdx : int, SlotIdx : int, Level : int) : logic =
        # Floor 0: Always Open
        if (FloorIdx = 0):
            return true
            
        # Floor 1 (Level 1..8)
        if (FloorIdx = 1):
            # Level 1 -> Slot 0
            RequiredLevel := 1 + SlotIdx
            if (Level >= RequiredLevel):
                return true
                
        # Floor 2 (Level 9..16)
        if (FloorIdx = 2):
            # Level 9 -> Slot 0
            RequiredLevel := 9 + SlotIdx
            if (Level >= RequiredLevel):
                return true
        false

    GetFloor(Idx : int) : ?player_base_floor_component =
        for (F : FloorComponents):
            if (F.FloorIndex = Idx):
                return option{F}
        false


    GetSlotComponent<public>(FloorIdx : int, SlotIdx : int):?brainrot_slot_component =
        # Find all slots in this base
        AllSlots := Entity.FindDescendantComponents(brainrot_slot_component)
        for (Slot : AllSlots):
            if (Slot.FloorIndex = FloorIdx and Slot.SlotIndex = SlotIdx):
                return option{Slot}
        return false

    ApplyPaintToFloor<public>(FloorIdx : int, OverrideMat : ?material):void =
        # # Print("BaseManager: Applying Paint (Overridden? {if (OverrideMat?) then "Yes" else "No"}) to Floor {FloorIdx}")
        # Find Floor Component
        var TargetFloor : ?player_base_floor_component = false
        
        for (FloorComp : FloorComponents):
            if (FloorComp.FloorIndex = FloorIdx):
                set TargetFloor = option{FloorComp}
        
        if (FoundFloor := TargetFloor?):
            # Delegate to Global Paint Manager
            if (MM := GetGlobalMapManager()?):
                MM.BasePaintManager.ApplyPaintToFloor(FoundFloor, OverrideMat)
            else:
                # # Print("ERROR: MapManager not found for Paint Application.")

        false

    StartAutoCollect<public>(Player : player)<suspends>:void =
        if (AutoCollectActive = true):
            return
        set AutoCollectActive = true
        
        # Print("DEBUG [BaseManager]: Starting Auto-Collect Loop for Base {BaseIndex}. (Idempotent)")
        loop:
            # Check if still owner
            if (O := Owner?, O = Player):
                Sleep(5.0) # Check every 5 seconds
                # Collect from all active slots
                AllSlots := Entity.FindDescendantComponents(brainrot_slot_component)
                for (Slot : AllSlots):
                    SISA := Slot.IsActiveSlot()
                    if (SISA?):
                        if (A := agent[Player]):
                            spawn{ CollectWrapper(Slot, A) }
            else:
                set AutoCollectActive = false
                break

    CollectWrapper(Slot : brainrot_slot_component, Agent : agent)<suspends>:void =
        Slot.OnCollectMoney(Agent, ?PlaySound := false)

    # Recursive Search for the Niagara Entity
    FindVFXEntity(Root : entity)<transacts> : ?entity =
        # Check Descendants for component
        AllDescendants := Root.FindDescendantEntitiesWithComponent(particle_system_component)
        
        # Filter (Take the first one or check name if API supported, user logic is implicit "find THE vfx")
        for (Child : AllDescendants):
             return option{Child}
        
        false
