
using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/SpatialMath }

# Manages spawning of brainrots at fixed spawn points with weighted rarity selection
zone_component<public> := class<final_super>(component):

    # --- Spawn Point Configuration ---
    # Place marker entities in the UEFN editor and drag them here.
    # Each entry is one fixed spawn location. MaxCount is derived from this array's length.
    @editable
    SpawnPoints : []entity = array{}

    @editable
    SpawnInterval : float = 5.0

    # --- Rarity-Weighted Spawn Configuration ---
    # Defines which rarities can spawn in this zone and their relative probabilities.
    # Replace AllowedBrainrotIDs with this weighted rarity system.
    @editable
    RarityWeights : []rarity_weight = array{
        rarity_weight{Rarity := brainrot_rarity.Common, Weight := 70},
        rarity_weight{Rarity := brainrot_rarity.Rare, Weight := 20},
        rarity_weight{Rarity := brainrot_rarity.Epic, Weight := 8},
        rarity_weight{Rarity := brainrot_rarity.Legendary, Weight := 2}
    }

    # --- State ---
    var CurrentCount : int = 0
    var SpawnLoopActive : logic = false
    # Tracks which spawn point indices are occupied (index -> true/false)
    var OccupiedPoints : [int]logic = map{}

    OnBeginSimulation<override>():void =
        spawn { SpawnLoop() }

    SpawnLoop()<suspends>:void =
        set SpawnLoopActive = true
        loop:
            if (not SpawnLoopActive?):
                break

            # Safety Clamp
            ActualSleep := if (SpawnInterval < 0.1) then 0.1 else SpawnInterval
            Sleep(ActualSleep)

            if (CurrentCount < SpawnPoints.Length):
                SpawnBrainrot()

    # Rolls a weighted random rarity from the zone's RarityWeights configuration
    RollWeightedRarity() : ?brainrot_rarity =
        # 1. Calculate total weight
        var TotalWeight : int = 0
        for (Entry : RarityWeights):
            set TotalWeight += Entry.Weight

        if (TotalWeight <= 0):
            return false

        # 2. Roll a random value in [0, TotalWeight - 1]
        Roll := GetRandomInt(0, TotalWeight - 1)

        # 3. Walk through entries accumulating weight to find the winner
        var Accumulated : int = 0
        for (Entry : RarityWeights):
            set Accumulated += Entry.Weight
            if (Roll < Accumulated):
                return option{Entry.Rarity}

        return false

    # Finds the first free spawn point index, returns false if all occupied
    FindFreeSpawnPoint() : ?int =
        for (I := 0..SpawnPoints.Length - 1):
            if (IsOccupied := OccupiedPoints[I]):
                if (not IsOccupied?):
                    return option{I}
            else:
                # Key not in map = free
                return option{I}
        return false

    SpawnBrainrot():void =
        # 1. Find a free spawn point (call outside failable context to avoid no_rollback)
        MaybeFreePoint := FindFreeSpawnPoint()
        var ActualIndex : int = 0
        if (Idx := MaybeFreePoint?):
            set ActualIndex = Idx
        else:
            return

        # 2. Get the spawn point entity's global position
        var SpawnPos : (/Verse.org/SpatialMath:)vector3 = (/Verse.org/SpatialMath:)vector3{}
        if (PointEntity := SpawnPoints[ActualIndex]):
            set SpawnPos = PointEntity.GetGlobalTransform().Translation

        # 3. Roll weighted rarity (call outside failable context to avoid no_rollback)
        MaybeRarity := RollWeightedRarity()
        var ChosenRarity : brainrot_rarity = brainrot_rarity.Common
        if (R := MaybeRarity?):
            set ChosenRarity = R
        else:
            return

        # 4. Find catalog and get a random brainrot of that rarity
        var CachedCatalog : ?brainrot_catalog_component = false

        # Try 1: Same entity
        if (CatalogComponent := Entity.GetComponent[brainrot_catalog_component]):
            set CachedCatalog = option{CatalogComponent}
        # Try 2: Global Manager
        else if (GM := GlobalGameManager[GetSession()], GMEnt := GM.Entity, CatalogComp := GMEnt.GetComponent[brainrot_catalog_component]):
            set CachedCatalog = option{CatalogComp}
        # Try 3: Ancestor search (slow fallback)
        else:
            FoundComps := Entity.FindAncestorComponents(brainrot_catalog_component)
            for (C : FoundComps):
                set CachedCatalog = option{C}
                return

        if (not CachedCatalog?):
            return

        var MaybeType : ?brainrot_type = false
        if (CatalogComponent := CachedCatalog?):
            set MaybeType = CatalogComponent.GetRandomBrainrotFromRarity(ChosenRarity)

        if (Type := MaybeType?):
            # 5. Determine mutation from event manager
            var SpawnMutation : brainrot_mutation = brainrot_mutation.None
            if (EM := GlobalEventManager[GetSession()]):
                set SpawnMutation = EM.GetActiveMutation()

            # 6. Acquire entity from pool or instantiate
            var MaybeNewEnt : ?entity = false
            if (PM := GlobalPoolManager[GetSession()]):
                set MaybeNewEnt = PM.Acquire(Type.ID, ?Mutation := SpawnMutation)
            else:
                set MaybeNewEnt = BrainrotToEntity(Type.ID, ?Mutation := SpawnMutation)

            if (NewEnt := MaybeNewEnt?):

                # 7. Initialize components
                if (Comp := NewEnt.GetComponent[brainrot_component]):
                    if (Catalog := CachedCatalog?):
                        NameIndex := Catalog.GetAlphabeticalIndex(Type.ID)
                        Comp.SetDefinition(Type, NameIndex)
                    else:
                        Comp.SetDefinition(Type, 0)

                    Comp.SetMutation(SpawnMutation)

                    # Dependency injection: tell brainrot its zone and spawn point index
                    Comp.Init(Self, ?PointIndex := ActualIndex)

                    # Set interaction duration
                    if (InteractComp := NewEnt.GetComponent[interactable_message_component]):
                        if (DurationSettings := InteractComp.InteractableDuration?):
                            set DurationSettings.InteractDuration = 2.0

                # 8. Parent to zone and position
                MyEnt := Self.Entity
                MyEnt.AddEntities(array{NewEnt})

                ZoneGlobal := MyEnt.GetGlobalTransform().Translation
                LocalPos := SpawnPos - ZoneGlobal

                T := (/Verse.org/SpatialMath:)transform{Translation:=LocalPos, Rotation:=MakeRotationDegrees((/Verse.org/SpatialMath:)axis:=(/Verse.org/SpatialMath:)vector3{Up:=1.0}, AngleDegrees:=0.0), Scale:=(/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}}
                NewEnt.SetLocalTransform(T)

                # 9. Mark spawn point as occupied and increment count
                if (set OccupiedPoints[ActualIndex] = true) {}
                set CurrentCount += 1

    # Called when a brainrot is picked up or removed from this zone.
    # SpawnPointIndex: the index into SpawnPoints that should be freed (-1 = unknown/legacy)
    OnBrainrotRemoved<public>(?SpawnPointIndex : int = -1) : void =
        if (CurrentCount > 0):
            set CurrentCount -= 1
        # Free the spawn point if a valid index was provided
        if (SpawnPointIndex >= 0):
            if (set OccupiedPoints[SpawnPointIndex] = false) {}
