using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { Meshes }
using { Materils }
using { Texturs }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Controls the visual display of Brainrot stats (Name, Level, Time, etc.)
brainrot_infos_component<public> := class<final_super>(component):

    # --- Material Instances ---
    # These hold the connection to the shaders

    # This component is strictly visual, driven by the parent brainrot_component.
    # No local state caching unless strictly necessary for optimization.

    Mat_Time : Texturs.MI_LifeTime = Texturs.MI_LifeTime{}
    
    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        
        # Auto-Refresh from Parent (Source of Truth)
        if (Parent := Entity.GetParent[]):
            if (BrComp := Parent.GetComponent[brainrot_component]):
                if (Def := BrComp.CurrentDefinition?):
                    # # Print("[InfosComponent] Auto-Refresh: Fetching state from Parent.")
                    Init(Def, BrComp.CurrentNameIndex, BrComp.CurrentLevel, BrComp.CurrentIsWild, GetMutationIndex(BrComp.CurrentMutation))
                else:
                    # Parent not ready yet? Wait for explicit Init call.
                    # # Print("[InfosComponent] Parent found but no Definition set yet.")
            else:
                # # Print("[InfosComponent] Parent has no brainrot_component.")
        else:
            # # Print("[InfosComponent] Orphan component (No Parent). Waiting for Init.")

    # Main Init called by BrainrotComponent on spawn
    Init<public>(Info : brainrot_type, NameIndex : int, Level : int, IsWild : logic, Mutation : int):void =
        # # Print("--- [InfosComponent] INIT BEGAN ---")
        
        # Cache Data REMOVED
        
        MyEnt := Self.Entity

        # 1. Name
        # Calculate Index
        NameVisualIndex := (NameIndex * 1.0) + 0.001
        
        NameMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_ItemNamePlane)
        for (M : NameMeshes):
            if (BaseMC := M.GetComponent[Meshes.SM_ItemNamePlane]):
                if (ConcreteMC := Meshes.SM_ItemNamePlane[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Name(NameVisualIndex)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true
                    # # Print("[InfosComponent] Updated Name: {Info.Name} (Index: {NameIndex})")
            
        # 2. Money
        # Calculate Money
        CurrentMoney := Info.BaseIncomePerSecond * (Level * 1.0)
        
        MoneyMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_MoneyPerSecond)
        for (M : MoneyMeshes):
             if (BaseMC := M.GetComponent[Meshes.SM_MoneyPerSecond]):
                if (ConcreteMC := Meshes.SM_MoneyPerSecond[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Money(CurrentMoney)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true
                    # # Print("[InfosComponent] Updated Money: {CurrentMoney}")

        # 3. Rarity
        # Calculate Rarity Index
        RarityIndex := GetInfosRarityIndex(Info.Rarity)
        RarityVisualIndex := (RarityIndex * 1.0) + 0.001
        
        RarityMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_ItemRarity)
        for (M : RarityMeshes):
            if (BaseMC := M.GetComponent[Meshes.SM_ItemRarity]):
                if (ConcreteMC := Meshes.SM_ItemRarity[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Rarity(RarityVisualIndex)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true
                    # # Print("[InfosComponent] Updated Rarity: {RarityIndex}")

        # 4. Mutation
        # Calculate Mutation Index
        MutationVisualIndex := (Mutation * 1.0) + 0.001
        
        MutationMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_MutationPlane)
        for (M : MutationMeshes):
             if (BaseMC := M.GetComponent[Meshes.SM_MutationPlane]):
                if (ConcreteMC := Meshes.SM_MutationPlane[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Mutation(MutationVisualIndex)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true
                    # # Print("[InfosComponent] Updated Mutation: {Mutation}")
        
        # 5. Level
        # Calculate Level Index
        # Clamp visual index to Avoid texture atlas overflow
        # User requested +2 offset (Atlas starts at Index 2 for Level 1?)
        LevelIndex := ((Level + 2) * 1.0) + 0.001
        LevelMeshess := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_LevelPlane)
        for (M : LevelMeshess):
            if (BaseMC := M.GetComponent[Meshes.SM_LevelPlane]):
                if (ConcreteMC := Meshes.SM_LevelPlane[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Level(LevelIndex)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true
                    # # Print("[InfosComponent] Updated Level: {Level}")
        
        # 6. Lifetime
        if (IsWild?):
            TimeMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_TimePlane)
            for (M : TimeMeshes):
                 if (BaseMC := M.GetComponent[Meshes.SM_TimePlane]):
                    if (ConcreteMC := Meshes.SM_TimePlane[BaseMC]):
                        set Mat_Time.Value = 0.0 # Start full/empty
                        set ConcreteMC.Material_0 = Mat_Time
                        set ConcreteMC.Visible = true
                        # # Print("[InfosComponent] Updated Time: Wild Initialized")
        else:
            HideLifetime()
        # # Print("--- [InfosComponent] INIT COMPLETED ---")

    UpdateLevel<public>(Level : int):void =
        # set Mat_Level.WordIndex = (Level * 1.0) + 0.001 (REMOVED)
        # # Print("[InfosComponent] UPDATE LEVEL: {Level}")
        
        MyEnt := Self.Entity
        # User requested +2 offset
        LevelIndex := ((Level + 2) * 1.0) + 0.001
        
        # Level Mesh
        LevelMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_LevelPlane)
        for (M : LevelMeshes):
            if (BaseMC := M.GetComponent[Meshes.SM_LevelPlane]):
                if (ConcreteMC := Meshes.SM_LevelPlane[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Level(LevelIndex)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true # FORCE VISIBILITY
    
    UpdateMoney<public>(Amount : float):void =
        # set Mat_Money.Value = Amount (REMOVED)
        # # Print("[InfosComponent] UPDATE MONEY: {Amount}")
        
        MyEnt := Self.Entity
        
        # Money Mesh
        MoneyMeshes := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_MoneyPerSecond)
        for (M : MoneyMeshes):
            if (BaseMC := M.GetComponent[Meshes.SM_MoneyPerSecond]):
                if (ConcreteMC := Meshes.SM_MoneyPerSecond[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Money(Amount)
                        set ConcreteMC.Material_0 = CachedMat
                    set ConcreteMC.Visible = true # FORCE VISIBILITY

    UpdateTime<public>(Ratio : float):void =
        set Mat_Time.Value = Ratio
        # Dynamic Lookup
        MyEnt := Self.Entity
        Meshess := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_TimePlane)
        for (M : Meshess):
            if (BaseMC := M.GetComponent[Meshes.SM_TimePlane]):
                if (ConcreteMC := Meshes.SM_TimePlane[BaseMC]):
                    set ConcreteMC.Material_0 = Mat_Time

    UpdateMutation<public>(MutationIndex : int):void =
        # set Mat_Mutation.WordIndex = (MutationIndex * 1.0) + 0.001 (REMOVED)
        MutationVisualIndex := (MutationIndex * 1.0) + 0.001
        
        MyEnt := Self.Entity
        Meshess := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_MutationPlane)
        for (M : Meshess):
            if (BaseMC := M.GetComponent[Meshes.SM_MutationPlane]):
                if (ConcreteMC := Meshes.SM_MutationPlane[BaseMC]):
                    if (GM := GlobalGameManager[GetSession()]):
                        CachedMat := GM.MaterialManager.GetMaterial_Mutation(MutationVisualIndex)
                        set ConcreteMC.Material_0 = CachedMat

    HideLifetime<public>():void =
        # # Print("[InfosComponent] Hiding Lifetime Plane.")
        MyEnt := Self.Entity
        Meshess := MyEnt.FindDescendantEntitiesWithComponent(Meshes.SM_TimePlane)
        for (M : Meshess):
            if (BaseMC := M.GetComponent[Meshes.SM_TimePlane]):
                if (ConcreteMC := Meshes.SM_TimePlane[BaseMC]):
                    set ConcreteMC.Visible = false

    # --- Helpers ---
    
    GetInfosRarityIndex(Rarity : brainrot_rarity) : int =
        case(Rarity):
            brainrot_rarity.Common => 1
            brainrot_rarity.Rare => 2
            brainrot_rarity.Epic => 3
            brainrot_rarity.Legendary => 4
            brainrot_rarity.Mythic => 5
            brainrot_rarity.God => 6
            brainrot_rarity.Secret => 7
            brainrot_rarity.OG => 8

    # --- Validation Logic ---
    ValidateVisuals<public>(Info : brainrot_type, NameIndex : int, Level : int, IsWild : logic, Mutation : int):void =
        # # Print("--- [InfosComponent] VALIDATING VISUALS ---")
        
        # 1. Name
        NameVisualIndex := (NameIndex * 1.0) + 0.001
        NameMeshes := Entity.FindDescendantEntitiesWithComponent(Meshes.SM_ItemNamePlane)
        for (M : NameMeshes):
            if (BaseMC := M.GetComponent[Meshes.SM_ItemNamePlane], ConcreteMC := Meshes.SM_ItemNamePlane[BaseMC]):
                if (GM := GlobalGameManager[GetSession()]):
                    CachedMat := GM.MaterialManager.GetMaterial_Name(NameVisualIndex)
                    set ConcreteMC.Material_0 = CachedMat
                set ConcreteMC.Visible = true

        # 2. Money
        CurrentMoney := Info.BaseIncomePerSecond * (Level * 1.0)
        MoneyMeshes := Entity.FindDescendantEntitiesWithComponent(Meshes.SM_MoneyPerSecond)
        for (M : MoneyMeshes):
             if (BaseMC := M.GetComponent[Meshes.SM_MoneyPerSecond], ConcreteMC := Meshes.SM_MoneyPerSecond[BaseMC]):
                if (GM := GlobalGameManager[GetSession()]):
                    CachedMat := GM.MaterialManager.GetMaterial_Money(CurrentMoney)
                    set ConcreteMC.Material_0 = CachedMat
                set ConcreteMC.Visible = true

        # 3. Rarity
        RarityIndex := GetInfosRarityIndex(Info.Rarity)
        RarityVisualIndex := (RarityIndex * 1.0) + 0.001
        RarityMeshes := Entity.FindDescendantEntitiesWithComponent(Meshes.SM_ItemRarity)
        for (M : RarityMeshes):
            if (BaseMC := M.GetComponent[Meshes.SM_ItemRarity], ConcreteMC := Meshes.SM_ItemRarity[BaseMC]):
                if (GM := GlobalGameManager[GetSession()]):
                    CachedMat := GM.MaterialManager.GetMaterial_Rarity(RarityVisualIndex)
                    set ConcreteMC.Material_0 = CachedMat
                set ConcreteMC.Visible = true

        # 4. Mutation
        MutationVisualIndex := (Mutation * 1.0) + 0.001
        MutationMeshes := Entity.FindDescendantEntitiesWithComponent(Meshes.SM_MutationPlane)
        for (M : MutationMeshes):
             if (BaseMC := M.GetComponent[Meshes.SM_MutationPlane], ConcreteMC := Meshes.SM_MutationPlane[BaseMC]):
                if (GM := GlobalGameManager[GetSession()]):
                    CachedMat := GM.MaterialManager.GetMaterial_Mutation(MutationVisualIndex)
                    set ConcreteMC.Material_0 = CachedMat
                set ConcreteMC.Visible = true
        
        
        # 5. Level
        # User requested +2 offset
        LevelIndex := ((Level + 2) * 1.0) + 0.001
        
        # 6. MUTATION BODY & PARTICLES (Added)
        LevelMeshess := Entity.FindDescendantEntitiesWithComponent(Meshes.SM_LevelPlane)
        for (M : LevelMeshess):
            if (BaseMC := M.GetComponent[Meshes.SM_LevelPlane], ConcreteMC := Meshes.SM_LevelPlane[BaseMC]):
                if (GM := GlobalGameManager[GetSession()]):
                    CachedMat := GM.MaterialManager.GetMaterial_Level(LevelIndex)
                    set ConcreteMC.Material_0 = CachedMat
                set ConcreteMC.Visible = true
        
        # 6. Lifetime
        if (IsWild?):
            TimeMeshes := Entity.FindDescendantEntitiesWithComponent(Meshes.SM_TimePlane)
            for (M : TimeMeshes):
                 if (BaseMC := M.GetComponent[Meshes.SM_TimePlane], ConcreteMC := Meshes.SM_TimePlane[BaseMC]):
                    set Mat_Time.Value = 0.0
                    set ConcreteMC.Material_0 = Mat_Time
                    set ConcreteMC.Visible = true
        else:
            HideLifetime()
        # # Print("--- [InfosComponent] VALIDATION COMPLETE ---")
