using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Fortnite.com/Devices }
using { /Verse.org/SceneGraph }

# ==============================================================================
# PINPAD MANAGER COMPONENT
# ==============================================================================
# The "Brain" of the system. Attached to the Global Game Manager entity.
# Validates codes against the Global Registry and executes effects.

pinpad_manager_component<public> := class<final_super>(component):
    
    @editable
    CodesRegistry : []pinpad_code_definition = array{
        
        pinpad_code_definition{ CodeString:="1234",
        EventType:=pinpad_event_type.GrantResources,
        TargetID:="GOLD", ResourceAmount:=2500 },

        pinpad_code_definition{ CodeString:="1111",
        EventType:=pinpad_event_type.GrantResources,
        IsReusable := true,
        ReuseCooldownSeconds := 3600.0,
        TargetID:="GOLD",
        ResourceAmount:=10000 },

        pinpad_code_definition{ CodeString:="2222",
        EventType:=pinpad_event_type.GrantResources,
        TargetID:="SPEED",
        ResourceAmount:=1 }
    }

    OnBeginSimulation<override>():void =
        Print("Pinpad Manager: Started with {CodesRegistry.Length} codes registered.")
        
    # Main Entry Point Validation
    # Returns: (Success, Message, ConfigFound)
    ValidateCode<public>(Player : player, InputCode : string) : tuple(logic, string, ?pinpad_code_definition) =
        
        # 1. Find Code in Registry
        var FoundConfig : ?pinpad_code_definition = false
        for (Config : CodesRegistry):
            if (Config.CodeString = InputCode):
                set FoundConfig = option{Config}
                # Break? Verse for loop break
        
        if (Config := FoundConfig?):
            # 2. Check Persistence (Cooldowns / One-Time)
            if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player], PC := Controller.Entity.GetComponent[persistence_component]):
                
                Status := PC.CheckPinpadStatus(Config.CodeString, Config.IsReusable, Config.ReuseCooldownSeconds)
                
                if (Status = -1.0):
                    return (false, "ALREADY USED!", FoundConfig)
                
                if (Status > 0.0, IT := Int[Status]):
                    return (false, "COOLDOWN: {IT}s", FoundConfig)
                
                # Ready to Go!
                return (true, "SUCCESS", FoundConfig)
            else:
                return (false, "ERROR: SAVE DATA", false)
        else:
            return (false, "INVALID CODE", false)


    # Executes the logic (Assumes Validation Passed)
    ExecuteEvent<public>(Player : player, Config : pinpad_code_definition):void =
        # Print("Pinpad Manager: Executing Event")

        # 1. Mark as Used
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player], PC := Controller.Entity.GetComponent[persistence_component]):
             PC.MarkPinpadUsed(Config.CodeString)

        # 2. Switch on Type
        if (Config.EventType = pinpad_event_type.SpawnBrainrot):
            ExecuteSpawn(Player, Config)
            
        else if (Config.EventType = pinpad_event_type.TeleportPlayer):
            if (Teleporter := Config.Teleporter?):
                if (A := agent[Player]):
                    Teleporter.Teleport(A)
            else:
                # Print("Warning: No Teleporter assigned for Code {Config.CodeString}")

        else if (Config.EventType = pinpad_event_type.GrantResources):
            ExecuteGrant(Player, Config)

        else if (Config.EventType = pinpad_event_type.TriggerGlobalEvent):
            # Print("Calling Global Event Manager...")
            if (GM := GlobalGameManager[GetSession()]):
                GM.TriggerNamedEvent(Config.TargetID) # Use TargetID as Event Name

        else if (Config.EventType = pinpad_event_type.UnlockZone):
            TargetID := Config.TargetID
            # 1. Persist
            if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player], PC := Controller.Entity.GetComponent[persistence_component]):
                PC.UnlockZone(TargetID)
                 
            # 2. Execute (GameManager)
            if (GM := GlobalGameManager[GetSession()]):
                GM.UnlockWorldZone(TargetID)

    # --- Helpers ---

    ExecuteSpawn(Player : player, Config : pinpad_code_definition):void =
        # Logic: Drop at player location or Find free slot?
        # Decision: Try to put in Base Slot first, fallback to Inventory/Drop?
        # Actually, let's use the 'Controller.ForcePlace' or simpler 'Drop' logic.
        
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player]):
             # We create a fake "Item" struct on the fly? No, we need an ID.
             # We can use BrainrotToEntity to get the prefab.
             
             # Use Controller to add to inventory directly?
             # Or spawn in front of them using standard spawning logic.
             # Controller.AddCarriedItemFromID(...) ?
             
             # Using simplified approach: Add to "Carried Items" (Simulated Pickup)
             # This ensures it goes through the user's item holding system.
             Controller.GrantBrainrotToPlayer(Player, Config.TargetID, Config.TargetMutation)

    ExecuteGrant(Player : player, Config : pinpad_code_definition):void =
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player], PC := Controller.Entity.GetComponent[persistence_component]):
            
            # Use TargetID as the Resource Type Identifier
            TypeID := Config.TargetID
            Amount := Config.ResourceAmount
            
            if (TypeID = "GOLD"):
                PC.AddGold(Amount)
                # Print("Pinpad: Granted {Amount} Gold")
            
            else if (TypeID = "SPEED"):
                PC.SetSpeedLevel(Amount)
                # Print("Pinpad: Set Speed Level to {Amount}")
                
            else if (TypeID = "CARRY"):
                PC.SetCarryCapacityLevel(Amount)
                # Print("Pinpad: Set Carry Level to {Amount}")
                
            else if (TypeID = "REBIRTH"):
                # Trigger Rebirth Logic (Resets stats!)
                PC.PerformRebirth()
                # Print("Pinpad: Triggered Rebirth")
                 
            else if (TypeID = "VIP"):
                PC.SetVIP(true)
                # Also trigger visual application via GameManager if available
                if (GM := GlobalGameManager[GetSession()]):
                    GM.ApplyVIPStatus(Player)
                # Print("Pinpad: Granted VIP Status")
                 
            else if (TypeID = "AUTOCOLLECT"):
                PC.SetAutoCollect(true)
                # Print("Pinpad: Granted AutoCollect")
                 
            else if (TypeID = "X2MULTIPLIER"):
                PC.SetMultiplierX2(true)
                # Print("Pinpad: Granted X2 Multiplier")
                 
            else:
                # Print("Pinpad Error: Unknown Resource Type '{TypeID}'")

