using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }
using { /Verse.org/SpatialMath }
using { /Fortnite.com/Devices }
using { /Verse.org/Colors }
using { /Fortnite.com/Characters }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Wrapper for Runtime State
wave_runtime_wrapper := class:
    Prop : creative_prop
    var IsBusy : logic = false

# Manager to spawn waves via Object Pooling (Classic MoveTo)
wave_manager_component<public> := class<final_super>(component):

    # Configuration
    @editable
    WavesList : []wave_definition = array{
        wave_definition{Name:="Very Slow", SpeedKMH:=10.0},
        wave_definition{Name:="Slow", SpeedKMH:=20.0},
        wave_definition{Name:="Fast", SpeedKMH:=40.0},
        wave_definition{Name:="Very Fast", SpeedKMH:=60.0},
        wave_definition{Name:="Diabolical", SpeedKMH:=100.0}
    }
    
    @editable
    SpawnInterval : float = 5.0
    
    # State
    var StartTransform : ?(/Verse.org/SpatialMath:)transform = false
    var EndPoint : ?(/Verse.org/SpatialMath:)vector3 = false
    
    # Runtime Pools (Key = Wave Name, Value = Array of Wrappers)
    var RuntimePools : [string][]wave_runtime_wrapper = map{}
    
    # Constants
    IdlePosition : (/UnrealEngine.com/Temporary/SpatialMath:)vector3 = (/UnrealEngine.com/Temporary/SpatialMath:)vector3{X:=75000.0, Y:= 0.0, Z:=-2000.0} 
    SinkOffset : (/UnrealEngine.com/Temporary/SpatialMath:)vector3 = (/UnrealEngine.com/Temporary/SpatialMath:)vector3{X:=0.0, Y:=0.0, Z:=-2000.0}

    OnBeginSimulation<override>():void =
        # Print("WaveManager: Component Started (Pooling Mode).", ?Duration:=5.0, ?Color:=NamedColors.Cyan)
        # 1. Find Start and End Points (Scene Graph Markers)
        FindPoints()
        
        # 2. Init Pool (Teleport all to Idle & Build Runtime Wrappers)
        InitializePools()
        
        # 3. Start Loop
        if (StartTransform? and EndPoint?):
            # Print("WaveManager: Points found. Starting Loop.", ?Duration:=5.0, ?Color:=NamedColors.Green)
            spawn{ SpawningLoop() }
        else:
            # Print("ERROR: Wave Manager missing Start/End markers!", ?Duration:=10.0, ?Color:=NamedColors.Red)
        
    FindPoints():void =
        Starts := Entity.FindDescendantEntitiesWithComponent(wave_start_component)
        Ends := Entity.FindDescendantEntitiesWithComponent(wave_end_component)
        
        for (S_Entity : Starts):
            T := S_Entity.GetGlobalTransform()
            set StartTransform = option{T}
            # Print("WaveManager: Found Start at {T.Translation}")
                
        for (E_Entity : Ends):
            T := E_Entity.GetGlobalTransform()
            set EndPoint = option{T.Translation}
            # Print("WaveManager: Found End at {T.Translation}")

    InitializePools():void =
        for (WaveDef : WavesList):
            var Wrappers : []wave_runtime_wrapper = array{}
            for (Prop : WaveDef.PropsPool):
                if (Prop.TeleportTo[IdlePosition, (/UnrealEngine.com/Temporary/SpatialMath:)rotation{}]) {}
                NewWrapper := wave_runtime_wrapper{Prop := Prop}
                set Wrappers += array{NewWrapper}
                
            if (set RuntimePools[WaveDef.Name] = Wrappers) {}
            # Print("WaveManager: Initialized Pool for {WaveDef.Name} with {Wrappers.Length} props.")

    SpawningLoop()<suspends>:void =
        loop:
            # Safety Clamp
            ActualSleep := if (SpawnInterval < 0.1) then 0.1 else SpawnInterval
            Sleep(ActualSleep)
            SpawnRandomWave()
            
    SpawnRandomWave():void =
        if (WavesList.Length > 0):
            Index := GetRandomInt(0, WavesList.Length - 1)
            
            if (Def := WavesList[Index]):
                
                # Retrieve Runtime Pool
                if (Pool := RuntimePools[Def.Name]):
                    # Find Free Wrapper
                    var FoundWrapper : ?wave_runtime_wrapper = false
                    
                    for (Wrapper : Pool):
                        if (Wrapper.IsBusy?):
                             # Skip
                        else:
                            set FoundWrapper = option{Wrapper}
                            # Break not supported, take first found
                    
                    if (FreeWrapper := FoundWrapper?):
                       spawn{ RunWaveSequence(FreeWrapper, Def) }
                    else:
                       # Print("WaveManager: No free props for {Def.Name}!", ?Duration:=2.0, ?Color:=NamedColors.Orange)
                else:
                    # Print("WaveManager: No Runtime Pool found for {Def.Name}", ?Duration:=2.0, ?Color:=NamedColors.Red)

    RunWaveSequence(Wrapper : wave_runtime_wrapper, Def : wave_definition)<suspends>:void =
        # Mark Busy
        set Wrapper.IsBusy = true
        Prop := Wrapper.Prop
        
        if (StartTM := StartTransform?, EndP := EndPoint?):
            # Convert Verse Types to UE Types
            StartPosUE := FromVector3(StartTM.Translation)
            EndPosUE := FromVector3(EndP)
            StartRotUE := (StartTM.Rotation)
            
            # 1. MoveTo Start (0.5s)
            Prop.MoveTo((/UnrealEngine.com/Temporary/SpatialMath:)transform{Translation := StartPosUE}, 0.1)
            
            # 2. Calculate Duration
            CollisionDist := Distance(StartTM.Translation, EndP) # Use Verse Math for calc
            SpeedMS := (Def.SpeedKMH * 1000.0) / 3600.0
            SpeedUS := SpeedMS * 128.0 
            
            Duration := if (SpeedUS > 0.0) { CollisionDist / SpeedUS } else { 10.0 }
            
            # Print("Spawn {Def.Name}: Dist={CollisionDist}, Dur={Duration}", ?Duration:=2.0, ?Color:=NamedColors.Green)
            
            # 3. MoveTo End (Main Movement)
            Prop.MoveTo((/UnrealEngine.com/Temporary/SpatialMath:)transform{Translation := EndPosUE}, Duration)

            # 4. Sink (End + Offset)
            SinkPos := EndPosUE + SinkOffset
            Prop.MoveTo((/UnrealEngine.com/Temporary/SpatialMath:)transform{Translation := SinkPos}, 0.1)
            
            # 5. Reset to Idle
            Prop.MoveTo((/UnrealEngine.com/Temporary/SpatialMath:)transform{Translation := IdlePosition}, 0.1)
        # Free
        set Wrapper.IsBusy = false

