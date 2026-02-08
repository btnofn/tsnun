using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Fortnite.com/Devices }
using { /Verse.org/Colors }
using { /Verse.org/SceneGraph }

# Manages Paint Definitions and Material Lookup
# Manages Paint Definitions and Material Lookup
base_paint_manager_component<public> := class<concrete>:

    # --- Configuration ---
    # Exposed as editables for User assignment (Robust against missing asset imports)
    
    # Floor 0
    @editable Mat_F0_S0_Glass : ?material = false
    @editable Mat_F0_S1_MainOut : ?material = false
    @editable Mat_F0_S2_GlassBorder : ?material = false
    @editable Mat_F0_S3_SecOut : ?material = false
    @editable Mat_F0_S4_SecIn : ?material = false
    @editable Mat_F0_S5_MainIn : ?material = false
    
    # Floor 1
    @editable Mat_F1_S0_SecOut : ?material = false
    @editable Mat_F1_S1_MainOut : ?material = false
    @editable Mat_F1_S2_GlassBorder : ?material = false
    @editable Mat_F1_S3_Glass : ?material = false
    
    # Floor 2
    @editable Mat_F2_S0_SecOut : ?material = false
    @editable Mat_F2_S1_MainOut : ?material = false
    @editable Mat_F2_S2_GlassBorder : ?material = false
    @editable Mat_F2_S3_Glass : ?material = false

    # --- Logic ---

    ApplyPaintToFloor<public>(FloorComp : player_base_floor_component, OverrideMat : ?material):void =
        FloorIdx := FloorComp.FloorIndex
        MaxSlots := if (FloorIdx = 0) then 5 else 3
        
        for (SlotIdx := 0..MaxSlots):
            MaybeMat := GetTargetMaterial(FloorIdx, SlotIdx, OverrideMat)
            if (Mat := MaybeMat?):
                FloorComp.SetSlotMaterial(SlotIdx, Mat)
                 
    # --- API ---
    
    GetTargetMaterial<public>(FloorIdx : int, SlotIdx : int, OverrideMat : ?material) : ?material =
        # 1. Determine base Material (Default)
        DefaultMat := GetDefaultMaterial(FloorIdx, SlotIdx)
        
        # 2. Apply Override if slot is paintable
        if (PaintMat := OverrideMat?):
            IsPaintableSlot(FloorIdx, SlotIdx)
            return option{PaintMat}

        if (Ret := DefaultMat?):
            return option{Ret}
            
        false # No Material Update
        
    IsPaintableSlot(FloorIdx : int, SlotIdx : int) : logic =
        # Restrict to MainOut (Slot 1) per user request
        if (SlotIdx = 1):
            return true
            
        return false
        

    GetDefaultMaterial(FloorIdx : int, SlotIdx : int) : ?material =
        if (FloorIdx = 0):
            if (SlotIdx = 0):
                return Mat_F0_S0_Glass
            if (SlotIdx = 1):
                return Mat_F0_S1_MainOut
            if (SlotIdx = 2):
                return Mat_F0_S2_GlassBorder
            if (SlotIdx = 3):
                return Mat_F0_S3_SecOut
            if (SlotIdx = 4):
                return Mat_F0_S4_SecIn
            if (SlotIdx = 5):
                return Mat_F0_S5_MainIn

        if (FloorIdx = 1):
            if (SlotIdx = 0):
                return Mat_F1_S0_SecOut
            if (SlotIdx = 1):
                return Mat_F1_S1_MainOut
            if (SlotIdx = 2):
                return Mat_F1_S2_GlassBorder
            if (SlotIdx = 3):
                return Mat_F1_S3_Glass

        if (FloorIdx = 2):
            if (SlotIdx = 0):
                return Mat_F2_S0_SecOut
            if (SlotIdx = 1):
                return Mat_F2_S1_MainOut
            if (SlotIdx = 2):
                return Mat_F2_S2_GlassBorder
            if (SlotIdx = 3):
                return Mat_F2_S3_Glass
             
        false
