using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Verse.org/Assets }
using { /Verse.org/SpatialMath }

# Marker for a Floor (Attached to Floor Entity)
player_base_floor_component<public> := class<final_super>(component):
    
    @editable
    FloorIndex<public> : int = 0

    # Local Coords
    HiddenZ : float = -3500.0
    Floor1_VisibleZ : float = 546.0
    Floor2_VisibleZ : float = 1016.0
    
    # State
    var IsVisible : logic = true # Default to true for F0

    OnBeginSimulation<override>():void =
        # Initialize
        if (FloorIndex = 1 or FloorIndex = 2):
            HideFloor()
        else:
            ShowFloor()

    ShowFloor<public>():void =
        if (not IsVisible?):
            set IsVisible = true
            TargetZ := if (FloorIndex = 1) then Floor1_VisibleZ else Floor2_VisibleZ
            # Using positional vector3 to avoid name ambiguity
            Target := (/Verse.org/SpatialMath:)vector3{Forward := -14.0, Left:= 0.0, Up:= TargetZ }
            
            T := transform{Translation:=Target, Rotation:=IdentityRotation(), Scale:=vector3{Forward := 1.0, Left:= 1.0, Up:= 1.0}}
            Entity.SetLocalTransform(T)
            # Print("DEBUG [Floor {FloorIndex}]: Shown at Z={TargetZ}.")

    HideFloor<public>():void =
        if (IsVisible? or (FloorIndex > 0)): # Force update on Init
            set IsVisible = false
            Target := vector3{Forward := 0.0, Left:= 0.0, Up:= HiddenZ }
            
            T := transform{Translation:=Target, Rotation:=IdentityRotation(), Scale:=vector3{Forward := 1.0, Left:= 1.0, Up:= 1.0}}
            Entity.SetLocalTransform(T)
            # Print("DEBUG [Floor {FloorIndex}]: Hidden.")


    SetSlotMaterial<public>(SlotIndex : int, Mat : material):void =
        # Check Self for Mesh Component
        if (MeshComp := Entity.GetComponent[mesh_component]):
            if (Floor0Mesh := Meshes.Floor_0[MeshComp]):
                set Floor0Mesh.MainOutsideMat = Mat
                # Print("DEBUG [Floor]: SetSlotMaterial called for Floor 0.")
            else if (Floor1Mesh := Meshes.Floor_1[MeshComp]):
                set Floor1Mesh.MainOutsideMat = Mat
                # Print("DEBUG [Floor]: SetSlotMaterial called for Floor 1.")
            else if (Floor2Mesh := Meshes.Floor_2[MeshComp]):
                set Floor2Mesh.MainOutsideMat = Mat
                # Print("DEBUG [Floor]: SetSlotMaterial called for Floor 2.")
            else:
                # Print("DEBUG [Floor]: No mesh component found on Floor Entity.")    
        else:
            # Print("DEBUG [Floor]: No mesh component found on Floor Entity.")

# Wrapper for Placement Zone (Attached to 'PlaceZone' Entity)
placement_zone_component<public> := class<final_super>(component):
    # We expect a interactable_message_component on the same entity
    var Interactable : ?interactable_message_component = false

    OnBeginSimulation<override>():void =
        if (I := Entity.GetComponent[interactable_message_component]):
            set Interactable = option{I}
        else:
            # Print("ERROR: placement_zone_component needs a interactable_message_component on the same entity!")

# Wrapper for Money Collection Zone (Attached to 'MoneyZone' Entity)
money_zone_component<public> := class<final_super>(component):
    # We expect a interactable_message_component on the same entity
    var Interactable : ?interactable_message_component = false

    OnBeginSimulation<override>():void =
        if (I := Entity.GetComponent[interactable_message_component]):
            set Interactable = option{I}
        else:
            # Print("ERROR: money_zone_component needs a interactable_message_component on the same entity!")

# Wave System Markers
wave_start_component<public> := class<final_super>(component):
    @editable
    Index : int = 0

wave_end_component<public> := class<final_super>(component):
    @editable
    Index : int = 0
