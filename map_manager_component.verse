using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }

# Root Manager attached to PF_GameManager

map_manager_component<public> := class<final_super>(component):

    # State
    # Key: BaseIndex -> Base Manager
    var PlayerBases : [int]player_base_manager_component = map{}
    # Registry of active controllers for Global Access (Avoids entity scan failures)
    # Registry of active controllers for Global Access (Avoids entity scan failures)
    var ActiveControllers : [player]player_controller_component = map{}
    var ActivePersistence : [player]persistence_component = map{}
    
    # Global Paint Manager
    BasePaintManager<public> : base_paint_manager_component = base_paint_manager_component{}

    OnBeginSimulation<override>():void =
        # Print("DEBUG [MapManager]: OnBeginSimulation Triggered.")
        # Register to Global
        if (set GlobalMapManagerWeak[GetSession()] = Self) {}
        # Print("DEBUG [MapManager]: Registered to Global WeakMap successfully.")
        
        # Discovery MOVED to Initialize() for delayed startup safety
        # FindBases()

    OnSimulate<override>()<suspends>:void =
        if (set GlobalMapManagerWeak[GetSession()] = Self) {}

    OnEndSimulation<override>():void =
        # No explicit unregister needed for weak_map usually, but good practice if session persists?
        # weak_map cleans up when key (session) dies.
        Print("DEBUG [MapManager]: EndSimulation.")

    Initialize()<suspends>:void =
        # Safety Delay handled by Game Manager, but we can double check or just run discovery
        FindBases()

    UnassignPlayer<public>(Player : player):void =
        # Print("DEBUG [MapManager]: Cleanup requested for player.")
        
        # 1. Free Base
        for (Idx -> Base : PlayerBases):
            MaybeOwner := Base.GetOwner()
            if (Owner := MaybeOwner?, Owner = Player):
                Base.Unassign()
                # Print("DEBUG [MapManager]: Unassigned Base {Idx} for player.")
        
        # 2. Cleanup Controller Ref
        var NewMap : [player]player_controller_component = map{}
        for (P -> C : ActiveControllers, P <> Player):
            if (set NewMap[P] = C) {}
        set ActiveControllers = NewMap
        
        var NewPersist : [player]persistence_component = map{}
        for (P -> C : ActivePersistence, P <> Player):
            if (set NewPersist[P] = C) {}
        set ActivePersistence = NewPersist

    FindBases():void =
        # Print("DEBUG [MapManager]: Starting FindBases discovery...")
        FoundBases := Entity.FindDescendantComponents(player_base_manager_component)
        var NewMap : [int]player_base_manager_component = map{}
        
        for (B : FoundBases):
            if (NewMap[B.BaseIndex]):
                # Print("CRITICAL ERROR: DUPLICATE BaseIndex {B.BaseIndex} DETECTED! Bases must have unique indexes.")
            else:
                if (set NewMap[B.BaseIndex] = B) {}
                # Print("DEBUG [MapManager]: Registered Base {B.BaseIndex}")
            
        set PlayerBases = NewMap
        # Print("DEBUG [MapManager]: Configured {PlayerBases.Length} Player Bases.")

    GetPersistence<public>(Player : player)<transacts>:?persistence_component =
         if (PC := ActivePersistence[Player]):
             return option{PC}
         return false

    TryAssignFreeBase<public>(Player : player):?player_base_manager_component =
        # Print("DEBUG [MapManager]: TryAssignFreeBase for player.")
        # 1. Check if already owns a base
        var ExistingBase : ?player_base_manager_component = false
        for (Idx -> Base : PlayerBases):
            BGO := Base.GetOwner()
            # FIX: Properly check option value
            if (O := BGO?, O = Player):
                set ExistingBase = option{Base}
                # Print("DEBUG [MapManager]: Player already owns Base {Idx}.")
        
        if (Found := ExistingBase?):
            # Re-assign to ensure state is active (idempotent call now)
            # Print("DEBUG [MapManager]: Re-assigning existing base {Found.BaseIndex} to player.")
            Res := Found.AssignToPlayer(Player)
            return option{Found}

        # Print("DEBUG [MapManager]: No existing base found. Searching for free base...")
        # Sorted Search (0 -> 1 -> 2 -> ...)
        var MaxIndex : int = -1
        for (Idx -> Base : PlayerBases):
            if (Idx > MaxIndex):
                set MaxIndex = Idx
        
        # Iterate strictly from 0 to Max
        if (MaxIndex >= 0):
            for (I := 0..MaxIndex):
                if (Base := PlayerBases[I]):
                     MaybeOwner := Base.IsOwned()
                     if (MaybeOwner = false):
                        # Print("DEBUG [MapManager]: Found free base {I}. Attempting assignment...")
                        # Attempt Assign
                        BATP := Base.AssignToPlayer(Player)
                        if (BATP = true):
                            # Print("DEBUG [MapManager]: Successfully assigned base {I} to player.")
                            return option{Base}
                        else:
                            # Print("DEBUG [MapManager]: FAILED to assign base {I} to player.")
        
        # Print("DEBUG [MapManager]: NO FREE BASES AVAILABLE!")
        return false
