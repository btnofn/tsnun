using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Fortnite.com/Devices }

# ==============================================================================
# PINPAD CODE SYSTEM - TYPES
# ==============================================================================

# 1. Event Types
# Defines what happens when a code is validated.
pinpad_event_type<public> := enum:
    SpawnBrainrot       # Spawns a Brainrot Entity
    TeleportPlayer      # Teleports player to a specific device
    TriggerGlobalEvent  # Starts a server-wide event (via Global Event Manager or Custom)
    GrantResources      # Gives instant Gold/Diamonds
    UnlockZone          # Unlocks a door/barrier (Boolean Flag or Device)

# 2. Main Configuration Struct (Editable in Editor)
# This allows you to create infinite codes without touching Verse.
pinpad_code_definition<public> := struct<concrete>:
    
    @editable
    CodeString : string = "1234" # The secret code
    
    @editable
    EventType : pinpad_event_type = pinpad_event_type.SpawnBrainrot

    # --- Persistence Rules ---
    @editable
    IsReusable : logic = false          # If false, can work once PER PLAYER
    
    @editable
    ReuseCooldownSeconds : float = 3600.0 # Time before reusable (def: 1 hour)
    
    # --- Event Specifics ---
    
    # For 'SpawnBrainrot': The ID string (e.g., "lucky_67")
    # For 'TriggerGlobalEvent': The Event Name/ID
    @editable
    TargetID : string = "" 

    # For 'SpawnBrainrot': The mutation to apply (e.g., Gold)
    @editable
    TargetMutation : brainrot_mutation = brainrot_mutation.None

    # For 'TeleportPlayer': The target teleporter
    @editable
    Teleporter : ?teleporter_device = false

    # For 'GrantResources': Amount of Gold/Diamonds to give
    @editable
    ResourceAmount : int = 0
