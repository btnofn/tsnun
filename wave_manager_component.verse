using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }
using { /Verse.org/SpatialMath }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Lava Rising System - Inspired by "Escape Lava" on Roblox
# Each zone has ONE lava prop that rises to a random height then descends.
lava_manager_component<public> := class<final_super>(component):

    # --- Configuration ---

    @editable
    LavaProp : creative_prop = creative_prop{}

    # Minimum height the lava can reach (Unreal Units above rest position)
    @editable
    MinHeight : float = 500.0

    # Maximum height the lava can reach (Unreal Units above rest position)
    @editable
    MaxHeight : float = 2000.0

    # Time for the lava to rise (seconds)
    @editable
    RiseTime : float = 1.0

    # Time the lava stays at the top (seconds)
    @editable
    HoldTime : float = 10.0

    # Time for the lava to descend (seconds)
    @editable
    DescendTime : float = 1.0

    # Cooldown between lava cycles (seconds)
    @editable
    CooldownTime : float = 15.0

    # --- State ---
    var RestPositionUE : (/UnrealEngine.com/Temporary/SpatialMath:)vector3 = (/UnrealEngine.com/Temporary/SpatialMath:)vector3{X:=0.0, Y:=0.0, Z:=0.0}
    var RestRotationUE : (/UnrealEngine.com/Temporary/SpatialMath:)rotation = (/UnrealEngine.com/Temporary/SpatialMath:)rotation{}
    var IsInitialized : logic = false

    OnBeginSimulation<override>():void =
        # Store the lava prop's initial position as the rest position
        InitialTransform := LavaProp.GetTransform()
        set RestPositionUE = InitialTransform.Translation
        set RestRotationUE = InitialTransform.Rotation
        set IsInitialized = true
        spawn{ LavaLoop() }

    LavaLoop()<suspends>:void =
        loop:
            if (not IsInitialized?):
                Sleep(1.0)
                continue

            # 1. Cooldown - safe period with no lava
            Sleep(CooldownTime)

            # 2. Calculate random target height between Min and Max
            TargetHeight := GetRandomFloat(MinHeight, MaxHeight)

            # 3. Rise to target height (1s)
            RisePos := (/UnrealEngine.com/Temporary/SpatialMath:)vector3{X:=RestPositionUE.X, Y:=RestPositionUE.Y, Z:=RestPositionUE.Z + TargetHeight}
            RiseTransform := (/UnrealEngine.com/Temporary/SpatialMath:)transform{Translation:=RisePos, Rotation:=RestRotationUE}
            LavaProp.MoveTo(RiseTransform, RiseTime)

            # 4. Hold at the top (10s)
            Sleep(HoldTime)

            # 5. Descend back to rest position (1s)
            RestTransform := (/UnrealEngine.com/Temporary/SpatialMath:)transform{Translation:=RestPositionUE, Rotation:=RestRotationUE}
            LavaProp.MoveTo(RestTransform, DescendTime)
