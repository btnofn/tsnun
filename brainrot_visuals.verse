using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Assets }

# Manages the visual appearance of a Brainrot Prop (Material Swapping)
brainrot_visual_state<public> := class:

    # Configuration (Injected from Device)
    MaterialIndex_Money<public> : int = 4
    MaterialIndex_Level<public> : int = 5
    MaterialIndex_Time<public> : int = 6
    
    # References to Material Arrays (Injected from Device)
    # The user should populate this with materials representing "0", "1", ... "40"
    # Or at least "0".."9" if we implement digit logic later (but for now assumes 1 plane = 1 texture)
    TimeMaterials<public> : []material = array{}
    
    # State Tracking (to avoid redundant calls)
    var LastTime : int = -1
    var LastLevel : int = -1
    
    # Primary Update Function
    UpdateVisuals<public>(Prop : creative_prop, TimeRemaining : int, Level : int):void =
        
        # 1. Update Time Material
        # We only update if the second has changed
        if (TimeRemaining <> LastTime):
            # Bounds check the array
            if (Mat := TimeMaterials[TimeRemaining]):
                Prop.SetMaterial(Mat, ?Index := MaterialIndex_Time)
                set LastTime = TimeRemaining
            else if (DefaultMat := TimeMaterials[0]):
                # Fallback to 0 if out of range (e.g. > 40 provided)
                Prop.SetMaterial(DefaultMat, ?Index := MaterialIndex_Time)
                
        # 2. Update Level Material (Placeholder for future logic)
        if (Level <> LastLevel):
            # Logic for Level materials would go here
            set LastLevel = Level
