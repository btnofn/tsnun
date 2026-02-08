using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { Meshes }
using { Texturs }

# Manages the lifetime of the Brainrot entity
brainrot_lifetime_component<public> := class<final_super>(component):

    @editable
    LifetimeSeconds : float = 40.0

    # State
    var TimeRemaining : float = 0.0
    var IsPaused : logic = false
    var IsExpired : logic = false

    # Reference to central visual controller
    var InfosComponent : ?brainrot_infos_component = false

    # Reference to Root Logic (Cached to avoid lookup failures at death)
    var RootBrainrotComponent : ?brainrot_component = false

    OnBeginSimulation<override>():void =
        # Print("[LifetimeComponent] OnBeginSimulation started.")
        set TimeRemaining = LifetimeSeconds
        
        # Cache Root Component immediately
        MyEnt := Self.Entity
        if (Comp := MyEnt.GetComponent[brainrot_component]):
            set RootBrainrotComponent = option{Comp}
        else if (ParentEnt := MyEnt.GetParent[], Comp := ParentEnt.GetComponent[brainrot_component]):
            set RootBrainrotComponent = option{Comp}
             
        # Print("[LifetimeComponent] ✅ Initialized with {LifetimeSeconds}s lifetime.")
        spawn { LifetimeLoop() }
        # Print("[LifetimeComponent] Spawned lifetime countdown loop.")

    SetInfosComponent<public>(IC : brainrot_infos_component):void =
        set InfosComponent = option{IC}
        # Sync Initial State
        IC.UpdateTime(TimeRemaining)
        # Print("[LifetimeComponent] Received InfosComponent reference. Synced Time: {TimeRemaining}")

    # Helpers
    (InEntity : entity).FindDescendantWithComponent(CompType : subtype(component)) : ?brainrot_infos_component =
        Descendants := InEntity.FindDescendantEntitiesWithComponent(brainrot_infos_component)
        for (D : Descendants):
            if (C := D.GetComponent[brainrot_infos_component]):
                return option{C}
        return false

    SetPaused<public>(Paused : logic):void =
        set IsPaused = Paused
        if (Paused?):
            # Print("BrainrotLifetimeComponent: Paused.")
        else:
            # Print("BrainrotLifetimeComponent: Resumed.")

    ResetCountdown<public>():void =
        set TimeRemaining = LifetimeSeconds
        set IsExpired = false
        set IsPaused = false
        # Restart loop if it was broken
        spawn { LifetimeLoop() }
        # Print("[LifetimeComponent] Countdown Reset & Loop Restarted.")

    LifetimeLoop()<suspends>:void =
        # Print("[LifetimeComponent] Loop Cycle Started.")
        loop:
            if (IsExpired? or IsPaused?):
                break
                
            Sleep(1.0)
            
            if (not IsPaused?):
                set TimeRemaining -= 1.0
                
                # Check for Expiry
                if (TimeRemaining <= 0.0):
                    Expire()
                    break

                # ... Visual Update ...
                if (Infos := InfosComponent?):
                    Infos.UpdateTime(TimeRemaining)
            else:
                if (TimeRemaining <= 0.0):
                    Expire()
                    break
                # User Request: Stop completely if captured.
                # If we are paused (placed/carried), we don't need this loop anymore.
                # Breaking saves resources and prevents "Expires" bugs.
                # Print("[LifetimeComponent] Paused (Captured). Breaking Loop.")
                break

    Expire():void =
        set IsExpired = true
        # Print("[LifetimeComponent] ⏰ EXPIRED! Time reached 0.")
        
        if (Comp := RootBrainrotComponent?):
            # Print("[LifetimeComponent] Calling RemoveBrainrot on Cached Root Component...")
            Comp.RemoveBrainrot()
        else:
            # Print("[LifetimeComponent] ❌ ERROR: Could not find brainrot_component (Cached)! Removing Self as fallback.")
            Self.Entity.RemoveFromParent()
