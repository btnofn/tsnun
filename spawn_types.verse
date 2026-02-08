using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/Random }

# Enum for selecting the type of object to spawn
spawn_type_enum<public> := enum:
    # Wave Types
    Wave_VerySlow
    Wave_Slow
    Wave_Fast
    Wave_VeryFast
    Wave_Diabolical

    # Gold_Collect_Prefab
    # BrainrotAttackSoundPrefab
    # HitMarkerSoundPrefab
    # DamageTextPrefab
    # Wood_Drop_Prefab
    # GoldBar_Drop_Prefab
    # Diamond_Drop_Prefab
    # Rainbow_Drop_Prefab
    # Add other types here

# Factory function to create entity from Enum
GetEntityFromSpawnType<public>(Type : spawn_type_enum) : entity =
    case(Type):
        spawn_type_enum.Wave_VerySlow => WaveEntity.PF_Wave_VerySlow{}
        spawn_type_enum.Wave_Slow => WaveEntity.PF_Wave_Slow{}  
        spawn_type_enum.Wave_Fast => WaveEntity.PF_Wave_Fast{}
        spawn_type_enum.Wave_VeryFast => WaveEntity.PF_Wave_VeryFast{}
        spawn_type_enum.Wave_Diabolical => WaveEntity.PF_Wave_Diabolical{}

        #spawn_type_enum.Gold_Collect_Prefab => TestVFXCollect.GoldDrop_Prefab{}
        #spawn_type_enum.BrainrotAttackSoundPrefab => AudiosSFX.BrainrotAttackSoundPrefab{}
        #spawn_type_enum.HitMarkerSoundPrefab => AudiosSFX.HitMarkerSoundPrefab{}
        #spawn_type_enum.DamageTextPrefab => VFX.DamageTextPrefab{}
        #spawn_type_enum.Wood_Drop_Prefab => TestVFXCollect.WoodDrop_Prefab{}
        #spawn_type_enum.GoldBar_Drop_Prefab => TestVFXCollect.GoldBarDrop_Prefab{}
        #spawn_type_enum.Diamond_Drop_Prefab => TestVFXCollect.DiamondDrop_Prefab{}
        #spawn_type_enum.Rainbow_Drop_Prefab => TestVFXCollect.RainbowDrop_Prefab{}
        # Waves (Placeholder: User must replace 'entity{}' with their exposed Prefab class, e.g. MyWavePrefab{})
        

# Centralized Loot Logic
# RollDropType<public>() : spawn_type_enum =

    # Roll := GetRandomFloat(0.0, 100.0)
    # # Print("Loot Roll: {Roll}")
    # Rarity Tiers (Refined for scarcity)
    # Rainbow: 0.2% Chance (Very Rare)
    # if (Roll < 0.2):
        # # Print("RollDropType: RAINBOW! ({Roll} < 0.2)")
        # spawn_type_enum.Rainbow_Drop_Prefab
    # Diamond: 0.8% Chance (Rare) - Cumulative < 1.0
    # else if (Roll < 1.0):
        # # Print("RollDropType: DIAMOND! ({Roll} < 1.0)")
        # spawn_type_enum.Diamond_Drop_Prefab
    # GoldBar: 4% Chance (Uncommon) - Cumulative < 5.0
    # else if (Roll < 5.0):
        # # Print("RollDropType: GoldBar ({Roll} < 5.0)")
        # spawn_type_enum.GoldBar_Drop_Prefab
    # Wood: 15% Chance (Common) - Cumulative < 20.0 (User wanted "more rare")
    # else if (Roll < 20.0):
        # # Print("RollDropType: Wood ({Roll} < 20.0)")
        # spawn_type_enum.Wood_Drop_Prefab
    # Gold: 80% Chance (Very Common)
    # else:
        # # Print("RollDropType: Gold Collection")
        # spawn_type_enum.Gold_Collect_Prefab
