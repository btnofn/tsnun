using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/Assets }
using { /Verse.org/SpatialMath }

# Manages the Brainrot Entity Logic
brainrot_component<public> := class<final_super>(component):

    # Configuration
    @editable
    VisualRoot : entity = entity{} 
    
    # State
    var InteractableMessage : ?interactable_message_component = false
    var LifetimeComponent : ?brainrot_lifetime_component = false
    var CurrentDefinition : ?brainrot_type = false
    var CurrentNameIndex : int = 0 # New: Store Index
    var CurrentLevel : int = 0 # New: Store Level for persistence/visuals
    var IsCarried : logic = false
    var OwnerAgent : ?agent = false
    var CurrentMutation : brainrot_mutation = brainrot_mutation.None
    var CurrentMutationEntity : ?entity = false # Track FX entity for cleanup
    var CurrentIsWild : logic = true # New: Persist Wild State
    var IsExpired : logic = false # New: Track expiry

    # Dependency Injection (Simple Callback)
    var Zone : ?zone_component = false
    var SpawnPointIndex : int = -1  # Index of the spawn point in the zone (-1 = unknown/legacy)
    
    # Visual Controller
    var InfosComponent : ?brainrot_infos_component = false

    # Called by Zone after Spawn
    Init<public>(TheZone : zone_component, ?PointIndex : int = -1):void =
        set Zone = option{TheZone}
        set SpawnPointIndex = PointIndex

    OnBeginSimulation<override>():void =
        MyEnt := Self.Entity
        # Print("[BrainrotComponent] OnBeginSimulation started.")
        
        # Init Components
        if (IM := MyEnt.GetComponent[interactable_message_component]):
            set InteractableMessage = option{IM}
            IM.SucceededEvent.Subscribe(OnInteracted)
            # Print("[BrainrotComponent] ✅ Found interactable_message on ROOT.")
        else:
            # Search descendants
            # Print("[BrainrotComponent] Searching descendants for interactable...")
            for (Child : MyEnt.FindDescendantEntitiesWithComponent(interactable_message_component)):
                if (IM := Child.GetComponent[interactable_message_component]):
                    if (not InteractableMessage?):
                        set InteractableMessage = option{IM}
                        IM.SucceededEvent.Subscribe(OnInteracted)
                        # Print("[BrainrotComponent] ✅ Found interactable_message on CHILD.")
                        # Loop continues but we only set first one
        
        if (LC := MyEnt.GetComponent[brainrot_lifetime_component]):
            set LifetimeComponent = option{LC}
            # Print("[BrainrotComponent] ✅ Found brainrot_lifetime_component on ROOT.")
        else:
            for (Child : MyEnt.FindDescendantEntitiesWithComponent(brainrot_lifetime_component)):
                if (LC := Child.GetComponent[brainrot_lifetime_component]):
                    if (not LifetimeComponent?):
                        set LifetimeComponent = option{LC}
                        # Print("[BrainrotComponent] ✅ Found brainrot_lifetime_component on CHILD.")
                    # Loop continues
                     
                    # Loop continues
                     
        # Auto-Inject Interactable if missing
        if (not InteractableMessage?):
            # Print("[BrainrotComponent] ⚠️ No interactable_message_component found. Injecting default...")
            NewIM := interactable_message_component{Entity := MyEnt}
            # AddComponents is dynamic, check if it succeeds or just call it (void?)
            # SceneGraph API: entity.AddComponents(Components:[]component) : void
            MyEnt.AddComponents(array{NewIM})

            set InteractableMessage = option{NewIM}
            NewIM.SucceededEvent.Subscribe(OnInteracted)
            NewIM.SetInteractMessage("Pick Up")
            # Print("[BrainrotComponent] ✅ Default Interactable Injected.")

        # Spawn Visuals Prefab
        spawn { SpawnVisualsWrapper() }
        
        # Print("[BrainrotComponent] Initialization checking done.")
        
    SpawnVisualsWrapper()<suspends>:void =
        # Wait a frame to ensure transform is stable? Not strictly necessary but safer for parenting.
        Sleep(0.0)
        MyEnt := Self.Entity
        
        # Check if Visuals ALREADY EXIST (Prevent Duplication)
        ExistingInfos := MyEnt.FindDescendantEntitiesWithComponent(brainrot_infos_component)
        var TargetInfosEnt : ?entity = false
        
        # Generator to Array/First logic
        for (Existing : ExistingInfos):
            if (not TargetInfosEnt?):
                set TargetInfosEnt = option{Existing}
                # Break not needed if we check 'not TargetInfosEnt?' but loop continues
        
        if (Existing := TargetInfosEnt?):
            # Print("[BrainrotComponent] ⚠️ Visuals already detected! linking to existing...")
        else:
            # Instantiate New Prefab
            # Use module-level alias defined in BrainrotEntities.verse: PF_InfosEntity
            InfosEnt := PF_InfosEntity{}
            
            # Parent to Self using SceneGraph API
            MyEnt.AddEntities(array{InfosEnt})
             
            # Set Transform relative to parent
            InfosEnt.SetLocalTransform(transform{})
            set TargetInfosEnt = option{InfosEnt}
            # Print("[BrainrotComponent] ✅ PF_InfosEntity attached (New).")

        # Get Component
        if (RealEnt := TargetInfosEnt?, IC := RealEnt.GetComponent[brainrot_infos_component]):
            set InfosComponent = option{IC}
            
            # Link Lifetime Component so it knows about the Visuals
            if (LC := LifetimeComponent?):
                LC.SetInfosComponent(IC)
                # Print("[BrainrotComponent] ✅ Linked InfosComponent to LifetimeComponent.")

            # If we already have a definition set (race condition?), Apply it
            if (Def := CurrentDefinition?):
                # Default Wild State (Level 1)
                # Print("[BrainrotComponent] Late Init: Applying Definition '{Def.Name}' to new Prefab")
                # Removed hardcoded Mutation Index (Pass dynamically if possible, or use struct)
                IC.Init(Def, CurrentNameIndex, CurrentLevel, CurrentIsWild, GetMutationIndex(CurrentMutation))
        else:
            # Print("[BrainrotComponent] ❌ Error: brainrot_infos_component missing on prefab.")

    SetMutation<public>(Mutation : brainrot_mutation):void =
        set CurrentMutation = Mutation
        # Print("[BrainrotComponent] SetMutation: {GetMutationIndex(Mutation)}")
        
        # Update Infos (Billboard)
        if (IC := InfosComponent?):
            IC.UpdateMutation(GetMutationIndex(Mutation))

        ApplyMutationVisuals(Mutation)

    ApplyMutationVisuals(Mutation : brainrot_mutation):void =
        MyEnt := Self.Entity
        
        # 1. Body Material Update
        if (GM := GlobalGameManager[GetSession()]):
            GMI := GetMutationIndex(Mutation)
            MaybeMat := GM.MaterialManager.GetMaterial_Body_Mutation(GMI)
            if (Mat := MaybeMat?):
                # OMITTED: Inconsistent mesh slot names between models
                # We would need a per-entity mapping for material slots.
                # For now, we rely on VFX and Billboard.

        # 2. FX Entity Update (Spawning Prefab)
        # Cleanup old FX
        if (OldFX := CurrentMutationEntity?):
            OldFX.RemoveFromParent()
            set CurrentMutationEntity = false

        # Spawn new FX if not None
        if (Mutation <> brainrot_mutation.None):
            if (GM := GlobalGameManager[GetSession()]):
                # Create instance
                SpawnedFX := GetMutationPrefab(Mutation)
                MyEnt.AddEntities(array{SpawnedFX})
                SpawnedFX.SetLocalTransform(transform{})
                set CurrentMutationEntity = option{SpawnedFX}
                # # Print("[BrainrotComponent] Spawned FX Prefab for Mutation {GetMutationIndex(Mutation)}")

    GetMutation<public>() : brainrot_mutation = CurrentMutation

    GetMutationMultiplier<public>(Mutation : brainrot_mutation) : float =
        case(Mutation):
            brainrot_mutation.Gold    => 1.25
            brainrot_mutation.Diamond => 1.5
            brainrot_mutation.Toxic   => 2.0  # Bloodrot
            brainrot_mutation.Lava    => 6.0
            brainrot_mutation.Galaxy => 7.0  # Galaxy
            brainrot_mutation.Rainbow => 10.0
            _ => 1.0

    SetLevel<public>(Level : int, BaseIncome : float):void =
        set CurrentLevel = Level
        # Print("[BrainrotComponent] SetLevel called: New Level = {Level}")
        if (IC := InfosComponent?):
            IC.UpdateLevel(Level)
            # Calculate Money with Multiplier
            Multiplier := GetMutationMultiplier(CurrentMutation)
            Money := BaseIncome * (Level * 1.0) * Multiplier
            IC.UpdateMoney(Money)
            # Print("[BrainrotComponent] Income updated: Base={BaseIncome} * Lvl={Level} * Mult={Multiplier} = {Money}")
    
    GetLevel<public>() : int = 
        # Print("[BrainrotComponent] GetLevel called: Returning {CurrentLevel}")
        CurrentLevel

    SetDefinition<public>(Def : brainrot_type, NameIndex : int, ?IsWild : logic = true):void =
        # Print("[BrainrotComponent] SetDefinition: {Def.Name} (ID: {Def.ID}, Index: {NameIndex})")
        set CurrentDefinition = option{Def}
        set CurrentNameIndex = NameIndex
        set CurrentIsWild = IsWild

        # Update Visuals/Text
        if (IM := InteractableMessage?):
            if (IsWild?):
                IM.Enable()
                IM.SetInteractMessage("Save {Def.Name}")
            else:
                IM.Disable()
            
        if (IC := InfosComponent?):
            # When spawned wild, Level is 1, and IsWild is true
            # Print("[BrainrotComponent] Calling InfosComponent.Init (Fresh Spawn)")
            IC.Init(Def, NameIndex, CurrentLevel, IsWild, GetMutationIndex(CurrentMutation))
            
        # Ensure Visuals applied to body/FX
        ApplyMutationVisuals(CurrentMutation)
        
    SetOwner<public>(A : agent):void =
        set OwnerAgent = option{A}

    OnInteracted(Agent : agent):void =
        # Print("[BrainrotComponent] OnInteracted triggered.")
        if (not IsCarried?, Defi := CurrentDefinition?, P := player[Agent]):
            # Standard Pickup Logic
            if (MM := GetGlobalMapManager()?, Ctrl := MM.ActiveControllers[P]):
                if (Ctrl.CanCarryMore()?):
                    Ctrl.AddBrainrotToStack(Defi, Self.Entity, ?OriginalOwner := OwnerAgent)
                    set IsCarried = true
                    if (IM := InteractableMessage?):
                        IM.Disable()
                    if (LC := LifetimeComponent?):
                        LC.SetPaused(true)
                    
                    # Disable Lifetime Visuals on Pickup
                    if (IC := InfosComponent?):
                        IC.HideLifetime()
                    
                    NotifyPickedUp() # Notify Zone directly
                else:
                    # Print("Inventory Full")

    RemoveBrainrot<public>():void =
        # 1. Notify Zone (pass spawn point index so it can free the slot)
        if (TheZone := Zone?):
            TheZone.OnBrainrotRemoved(?SpawnPointIndex := SpawnPointIndex)
            
        # 2. Return to Pool
        if (Def := CurrentDefinition?, PM := GlobalPoolManager[GetSession()]):
            PM.Release(Def.ID, Self.Entity)
            # Print("[BrainrotComponent] Entity '{Def.ID}' returned to Pool.")
        else:
            # Fallback for entities not draw from pool/catalog
            Self.Entity.RemoveFromParent()
        
        # Mark as expired to stop local loops (lifetime)
        set IsExpired = true
        # Print("[BrainrotComponent] RemoveBrainrot completed.")

    ResetState<public>():void =
        # Reset internal logical state for reuse
        set IsCarried = false
        set OwnerAgent = false
        set IsExpired = false
        set CurrentMutation = brainrot_mutation.None
        set CurrentLevel = 0
        set SpawnPointIndex = -1
        
        # Reset Components
        if (LC := LifetimeComponent?):
            LC.ResetCountdown()
            
        if (IM := InteractableMessage?):
            IM.Enable()
            if (Def := CurrentDefinition?):
                 IM.SetInteractMessage("Save {Def.Name}")
        
        # Print("[BrainrotComponent] State Reset for Recycling.")
        
    NotifyPickedUp<public>():void =
        if (TheZone := Zone?):
            TheZone.OnBrainrotRemoved(?SpawnPointIndex := SpawnPointIndex)

    EnsureVisualsValid<public>():void =
        # Print("[BrainrotComponent] Ensuring Visuals Valid...")
        # 1. Check if InfosComponent is linked
        if (not InfosComponent?):
            # Print("[BrainrotComponent] ⚠️ InfosComponent Missing. Triggering SpawnVisualsWrapper...")
            spawn{ SpawnVisualsWrapper() }
             
        # 2. Call Validation on InfosComponent (if ready)
        if (IC := InfosComponent?, Def := CurrentDefinition?):
            # Force Validate using current state
            # Print("[BrainrotComponent] Triggering IC.ValidateVisuals...")
            IC.ValidateVisuals(Def, CurrentNameIndex, CurrentLevel, CurrentIsWild, GetMutationIndex(CurrentMutation))
        else:
            # Print("[BrainrotComponent] ⚠️ Waiting for Init/InfosComponent to settle.")
