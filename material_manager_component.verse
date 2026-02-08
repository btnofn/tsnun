using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { Materils }
using { Texturs }

# Caches material instances. Not a component, just a manager class.
material_manager<public> := class():

    # --- Caches ---
    # Maps Value -> Material Instance
    var Cache_Name : [float]material = map{}
    var Cache_Level : [float]material = map{}
    var Cache_Rarity : [float]material = map{}
    var Cache_Mutation : [float]material = map{}
    var Cache_Money : [float]material = map{}
    
    # --- Retrievers ---
    
    GetMaterial_Name<public>(Index : float):material=
        if (Existing := Cache_Name[Index]):
            return Existing
        else:
            NewMat := Materils.MI_ItemName{}
            set NewMat.WordIndex = Index
            if (set Cache_Name[Index] = NewMat):
                # Print("[MaterialManager] Created New Name Mat for Index: {Index}")
            return NewMat

    GetMaterial_Level<public>(Index : float):material=
        if (Existing := Cache_Level[Index]):
            return Existing
        else:
            NewMat := Texturs.MI_Level{}
            set NewMat.WordIndex = Index
            if (set Cache_Level[Index] = NewMat):
                # Print("[MaterialManager] Created New Level Mat for Index: {Index}")
            return NewMat

    GetMaterial_Rarity<public>(Index : float):material=
        if (Existing := Cache_Rarity[Index]):
            return Existing
        else:
            NewMat := Materils.MI_Rarity{}
            set NewMat.WordIndex = Index
            if (set Cache_Rarity[Index] = NewMat):
                # Print("[MaterialManager] Created New Rarity Mat for Index: {Index}")
            return NewMat

    GetMaterial_Mutation<public>(Index : float):material=
        if (Existing := Cache_Mutation[Index]):
            return Existing
        else:
            NewMat := Materils.MI_ItemMutation{}
            set NewMat.WordIndex = Index
            if (set Cache_Mutation[Index] = NewMat):
                # Print("[MaterialManager] Created New Mutation Mat for Index: {Index}")
            return NewMat

    GetMaterial_Money<public>(Amount : float):material=
        if (Existing := Cache_Money[Amount]):
            return Existing
        else:
            NewMat := Texturs.MI_MoneyPerSecond2{}
            set NewMat.Value = Amount
            if (set Cache_Money[Amount] = NewMat):
                # Print("[MaterialManager] Created New Money Mat for Amount: {Amount}")
            return NewMat

    # --- Mutation Body Materials ---
    # 1=Gold, 2=Diamond, 3=Rainbow, 4=Eternal(Galaxy), 5=Toxic, 6=Lava
    GetMaterial_Body_Mutation<public>(Index : int):?material=
        # Map indices to User Requested Materials
        if (Index = 1): # Gold
            return option{Materils.MI_GoldMat{}}
        else if (Index = 2): # Diamond
            return option{Materils.MI_DiamondMat{}}
        else if (Index = 3): # Rainbow
            return option{Materils.MI_RainbowMat{}}
        else if (Index = 4): # Galaxy
            return option{Materils.MI_GalaxyMat{}}
        else if (Index = 6): # Lava
            return option{Materils.MI_LavaMat{}}
        
        # Default/None for others
        return false
