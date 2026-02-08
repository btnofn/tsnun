using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Verse.org/Random }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary/SpatialMath }

# ==============================================================================
# SECRET ZONE COMPONENT
# ==============================================================================

brainrot_secret_zone_component<public> := class<final_super>(component):

    @editable
    SpawnInterval : float = 360.0 # 6 Minutes
    
    # Volume Definitions (Child Entities with Transforms)
    @editable
    MinCornerEntity : entity = entity{}
    
    @editable
    MaxCornerEntity : entity = entity{}

    @editable
    MinSpawns : int = 1

    @editable
    MaxSpawns : int = 3
    
    @editable
    CountdownBillboard : billboard_device = billboard_device{}
    
    @editable
    SecretSpawnSound : audio_player_device = audio_player_device{}

    @editable
    SecretHUD : hud_message_device = hud_message_device{}

    # State
    var SecondsUntilSpawn : float = 600.0
    var LastBillboardText : string = ""

    OnBeginSimulation<override>():void =
        set SecondsUntilSpawn = SpawnInterval
        spawn { SecretCycle() }

    SecretCycle()<suspends>:void =
        loop:
            Sleep(1.0)
            CurrentEpoch := GetSecondsSinceEpoch()
            
            # 1. Update Countdown (Synchronized to UTC)
            # Time until next interval = SpawnInterval - (Epoch % SpawnInterval)
            TimeInCycle := Modulo(CurrentEpoch, SpawnInterval)
            set SecondsUntilSpawn = SpawnInterval - TimeInCycle
            UpdateBillboard()
            
            # 2. Trigger Spawn exactly when crossing start of cycle
            # (We use a 1s threshold to avoid double-triggers in high-load)
            if (TimeInCycle < 1.0):
                SpawnSecretLuckyBlocks()
                Sleep(2.0) # Prevent multiple spawns in same second

    UpdateBillboard():void =
        if (EM := GlobalEventManager[GetSession()]):
            Formatted := EM.FormatTime(SecondsUntilSpawn)
            NewText := "SECRET SPAWN in {Formatted}"
            if (NewText <> LastBillboardText):
                set LastBillboardText = NewText
                CountdownBillboard.SetText(StringToMessage(NewText))

    SpawnSecretLuckyBlocks():void =
        # Print("SecretZone: 📢 TRIGGERING SECRET SPAWN!")
        SecretSpawnSound.Play()
        
        # Trigger Global HUD Alert
        NotifyAllPlayersOfSecret()

        # Determine Rarity/Mutation from Event Manager
        var CurrentMutation : brainrot_mutation = brainrot_mutation.None
        if (EM := GlobalEventManager[GetSession()]):
            set CurrentMutation = EM.GetActiveMutation()

        # Determine how many to spawn
        NumToSpawn := GetRandomInt(MinSpawns, MaxSpawns)

        # Spawn at positions
        for (I := 1..NumToSpawn):
            # 1. Calculate Position
            SpawnPos := GetRandomGlobalPosition()
            
            # 2. Acquire Entity from Pool
            var LuckyEnt : ?entity = false
            if (PM := GlobalPoolManager[GetSession()]):
                set LuckyEnt = PM.Acquire("lucky_black")
            else:
                set LuckyEnt = BrainrotToEntity("lucky_black")
            
            if (LuckyEntVal := LuckyEnt?):
                # 3. Parent to Zone
                MyEnt := Self.Entity
                MyEnt.AddEntities(array{LuckyEntVal})
                
                # 4. Position Logic (Global -> Local)
                ZoneGlobal := MyEnt.GetGlobalTransform().Translation
                LocalPos := SpawnPos - ZoneGlobal
                
                T := (/Verse.org/SpatialMath:)transform{Translation:=LocalPos, Rotation:=MakeRotationDegrees((/Verse.org/SpatialMath:)axis:=(/Verse.org/SpatialMath:)vector3{Up:=1.0}, AngleDegrees:=0.0), Scale:=(/Verse.org/SpatialMath:)vector3{Forward:=1.0, Left:=1.0, Up:=1.0}}
                LuckyEntVal.SetLocalTransform(T)
                
                # 5. Apply Configuration
                if (Comp := LuckyEntVal.GetComponent[brainrot_component]):
                    Comp.SetMutation(CurrentMutation)
                    # Print("SecretZone: Spawned Secret Lucky Block with {MutationToString(CurrentMutation)} mutation at {LocalPos}.")

    GetRandomGlobalPosition() : (/Verse.org/SpatialMath:)vector3 =
        # Global transforms from Corner Props
        MinT := MinCornerEntity.GetGlobalTransform().Translation
        MaxT := MaxCornerEntity.GetGlobalTransform().Translation
        
        MinX := if (MinT.Forward < MaxT.Forward) then MinT.Forward else MaxT.Forward
        MaxX := if (MinT.Forward < MaxT.Forward) then MaxT.Forward else MinT.Forward

        MinY := if (MinT.Left < MaxT.Left) then MinT.Left else MaxT.Left
        MaxY := if (MinT.Left < MaxT.Left) then MaxT.Left else MinT.Left

        RandX := GetRandomFloat(MinX, MaxX)
        RandY := GetRandomFloat(MinY, MaxY)

        return (/Verse.org/SpatialMath:)vector3{Forward:=RandX, Left:=RandY, Up:=0.0}

    MutationToString(Mutation : brainrot_mutation) : string =
        case(Mutation):
            brainrot_mutation.Gold => "Gold"
            brainrot_mutation.Diamond => "Diamond"
            brainrot_mutation.Rainbow => "Rainbow"
            brainrot_mutation.Galaxy => "Galaxy"
            brainrot_mutation.Toxic => "Toxic"
            brainrot_mutation.Lava => "Lava"
            _ => "None"

    # Placeholder for Global HUD Notifications
    NotifyAllPlayersOfSecret():void =
        Print("HUD ALERT: ⚡ SECRET LUCKY BLOCK HAS SPAWNED! ⚡")
        SecretHUD.Show()

    # Modulo Helper for floats  
    Modulo(A:float, B:float):float =
        if (Div := Floor[A / B]):
            return A - (Div * 1.0 * B)
        return A

