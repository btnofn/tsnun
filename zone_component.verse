
using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/SpatialMath }

# Manages Spawning of Brainrots in a Volume
zone_component<public> := class<final_super>(component):
    
    @editable
    AllowedBrainrotIDs : []string = array{
        "lucky_67",        # Common
        "lucky_sm",        # Common
        "lucky_taco",      # Rare
        "lucky_los_tres",  # Rare
        "lucky_og",        # Epic
        "lucky_legendary", # Legendary
        "lucky_royal",     # Mythic
        "lucky_black"      # God / Event
    }

    @editable
    SpawnInterval : float = 5.0

    @editable
    MaxCount : int = 6

    # Volume Definitions (Child Entities with Transforms)
    @editable
    MinCornerEntity : entity = entity{}
    
    @editable
    MaxCornerEntity : entity = entity{}

    # State
    var CurrentCount : int = 0
    var SpawnLoopActive : logic = false

    OnBeginSimulation<override>():void =
        # Print("[ZoneComponent] OnBeginSimulation started.")
        # Print("[ZoneComponent] ✅ Zone is ACTIVE. Starting spawn loop...")
        spawn { SpawnLoop() }

    SpawnLoop()<suspends>:void =
        # Print("[ZoneComponent] SpawnLoop started.")
        set SpawnLoopActive = true
        loop:
            if (not SpawnLoopActive?):
                # Print("[ZoneComponent] SpawnLoop stopped.")
                break
                
            # Safety Clamp
            ActualSleep := if (SpawnInterval < 0.1) then 0.1 else SpawnInterval
            Sleep(ActualSleep)
            
            if (CurrentCount < MaxCount):
                SpawnBrainrot()

    SpawnBrainrot():void =
        # Print("[ZoneComponent] === SpawnBrainrot triggered ===")
        
        # 1. Select Type from Catalog
        var MaybeType : ?brainrot_type = false
        # Print("[ZoneComponent] Accessing Catalog entity...")
        
        var CachedCatalog : ?brainrot_catalog_component = false
        
        # Try 1: Editable Reference
        if (CatalogComponent := Entity.GetComponent[brainrot_catalog_component]):
            set CachedCatalog = option{CatalogComponent}
        
        # Try 2: Global Manager
        else if (GM := GlobalGameManager[GetSession()], GMEnt := GM.Entity, CatalogComp := GMEnt.GetComponent[brainrot_catalog_component]):
            set CachedCatalog = option{CatalogComp}
             
        # Try 3: Scene Search (Slow Fallback)
        else :
            FoundComps := Entity.FindAncestorComponents(brainrot_catalog_component)
            for (C : FoundComps):
                set CachedCatalog = option{C}
                return
                 
        if (CatalogComponent := CachedCatalog?):
            set MaybeType = CatalogComponent.GetRandomBrainrotFromFilter(AllowedBrainrotIDs)
        else:
            # Print("[ZoneComponent] ❌ CRITICAL ERROR: Could NOT find 'brainrot_catalog_component' anywhere!")
            return
             
        if (Type := MaybeType?):
            # 2. Calculate Position
            SpawnPos := GetRandomGlobalPosition()
            
            # 2.1 Calculate Mutation EARLY (Required for Visuals)
            var SpawnMutation : brainrot_mutation = brainrot_mutation.None
            if (EM := GlobalEventManager[GetSession()]):
                set SpawnMutation = EM.GetActiveMutation()

            # 3. Acquire Entity from Pool (or Instantiate new if pool empty)
            var MaybeNewEnt : ?entity = false
            if (PM := GlobalPoolManager[GetSession()]):
                # Pass Mutation to Pool Manager
                set MaybeNewEnt = PM.Acquire(Type.ID, ?Mutation := SpawnMutation)
            else:
                set MaybeNewEnt = BrainrotToEntity(Type.ID, ?Mutation := SpawnMutation)

            if (NewEnt := MaybeNewEnt?):

                # 4. Initialize Components (already exist in prefab)
                if (Comp := NewEnt.GetComponent[brainrot_component]):
                    
                    # New: Get Name Index from Catalog (Using Cached Reference)
                    if (Catalog := CachedCatalog?):
                        NameIndex := Catalog.GetAlphabeticalIndex(Type.ID)
                        Comp.SetDefinition(Type, NameIndex)
                    else:
                        Comp.SetDefinition(Type, 0)
                    
                    # Mutation already passed to Spawner, but ensure Component State is synced
                    Comp.SetMutation(SpawnMutation)

                    
                    # 4b. Dependency Injection: Tell brainrot who its Zone is
                    Comp.Init(Self)
                    
                    # 4c. Set Interaction Duration (2.0s)
                    if (InteractComp := NewEnt.GetComponent[interactable_message_component]):
                        # Check if config object exists (Must be enabled in Editor!)
                        if (DurationSettings := InteractComp.InteractableDuration?):
                            set DurationSettings.InteractDuration = 2.0
                            # Print("[ZoneComponent] Set Interaction Duration to 2.0s.")
                        else:
                            # Print("[ZoneComponent] Warning: 'Interactable Duration' NOT enabled in Prefab!")

                    # Print("[ZoneComponent] ✅ SetDefinition completed.")
                else:
                    # Print("[ZoneComponent] ❌ ERROR: Entity Prefab missing brainrot_component!")
            
                # 5. Parent to Zone
                MyEnt := Self.Entity
                MyEnt.AddEntities(array{NewEnt})
                
                # 6. Position Logic Fix
                ZoneGlobal := MyEnt.GetGlobalTransform().Translation
                LocalPos := SpawnPos - ZoneGlobal
                
                T := (/Verse.org/SpatialMath:)transform{Translation:=LocalPos, Rotation:=MakeRotationDegrees((/Verse.org/SpatialMath:)axis:=(/Verse.org/SpatialMath:)vector3{Up:=1.0}, AngleDegrees:=0.0), Scale:=(/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}}
                NewEnt.SetLocalTransform(T)
                
                set CurrentCount += 1
            else:
                # Print("[ZoneComponent] ❌ ERROR: Failed to spawn Entity Prefab for ID '{Type.ID}'!")
        else:
            # Print("[ZoneComponent] ⚠️ WARNING: No Brainrot Type available from Catalog.")

    OnBrainrotRemoved<public>() : void =
        if (CurrentCount > 0):
            set CurrentCount -= 1
        else:
            # Print("[ZoneComponent] Count is 0, cannot decrement.")

    GetRandomGlobalPosition() : (/Verse.org/SpatialMath:)vector3 =
        # Global transforms from Props
        MinT := MinCornerEntity.GetGlobalTransform().Translation
        MaxT := MaxCornerEntity.GetGlobalTransform().Translation
        
        MinX := if (MinT.Forward < MaxT.Forward) then MinT.Forward else MaxT.Forward
        MaxX := if (MinT.Forward < MaxT.Forward) then MaxT.Forward else MinT.Forward
        
        MinY := if (MinT.Left < MaxT.Left) then MinT.Left else MaxT.Left
        MaxY := if (MinT.Left < MaxT.Left) then MaxT.Left else MinT.Left
        
        RandX := GetRandomFloat(MinX, MaxX)
        RandY := GetRandomFloat(MinY, MaxY)
            
        return (/Verse.org/SpatialMath:)vector3{Forward:=RandX, Left:=RandY, Up:=0.0}
