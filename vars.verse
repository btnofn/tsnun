using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/Devices }
using { /Verse.org/SceneGraph }

# Global Constants
# MaxStackSize Removed (Use Controller.MaxCarryCapacity)
BasePlayerSpeed<public> : float = 1.0 # Multiplier
TsunamiSpeedDefault<public> : float = 500.0

# Singleton / Global Access Pattern for Scene Graph Managers
var GlobalMapManager<public> : weak_map(session, map_manager_component) = map{}
var GlobalGameManager<public> : weak_map(session, game_manager_component) = map{}
var GlobalSpeedManager<public> : weak_map(session, speed_manager_component) = map{}
var GlobalCarryManager<public> : weak_map(session, carry_manager_component) = map{}
var GlobalCommerceManager<public> : weak_map(session, commerce_manager_component) = map{}
var GlobalRebirthManager<public> : weak_map(session, rebirth_manager_component) = map{}

# Enum Definitions
brainrot_visual_enum<public> := enum:
    Default
    Skibidi_Toilet
    Camera_Man
    Speakerman
    Grimace_Shake
    # User can add more here

rarity_enum<public> := enum:
    Common
    Uncommon
    Rare
    Epic
    Legendary
    Brainrot # The highest tier

# Shop Types for Scene Graph Prefabs
shop_type_enum<public> := enum:
    Speed
    Carry
    Waves # Maybe "Money"?
    Rebirth
    Items
    Commerce

status_enum<public> := enum:
    Wild        # On the ground, decaying
    Carried     # Attached to player
    Palletized  # Generating income

# Data Structures
brainrot_definition<public> := struct:
    Name<public> : string
    Rarity<public> : rarity_enum
    BaseIncome<public> : float
    DecayTime<public> : float = 15.0 # Seconds before despawn
    VisualMesh<public> : creative_prop_asset
    Icon<public> : texture

# Global Manager References (Singletons)

GetMutationSuffix<public>(Mutation : brainrot_mutation) : string =
    case(Mutation):
        brainrot_mutation.Gold => "_gold"
        brainrot_mutation.Diamond => "_diamond"
        brainrot_mutation.Rainbow => "_rainbow"
        brainrot_mutation.Galaxy => "_galaxy"
        brainrot_mutation.Toxic => "_toxic"
        brainrot_mutation.Lava => "_lava"
        _ => ""
var GlobalMapManagerWeak : weak_map(session, map_manager_component) = map{}  

# Helper to access singleton
GetGlobalMapManager()<transacts>:?map_manager_component =
    S := GetSession()
    if (GMMW := GlobalMapManagerWeak[S]):
        # # Print("DEBUG [Vars]: GlobalLookup SUCCESS.")
        return option{GMMW}
    # # Print("DEBUG [Vars]: GlobalLookup FAILED (Map Empty for Session).")
    false

GetGlobalGameManager()<transacts>:?game_manager_component =
    if (GM := GlobalGameManager[GetSession()]):
        return option{GM}
    false

# Brainrot Definition Structure
placed_brainrot_info<public> := struct<concrete><persistable>:
    BrainrotID<public> : string = "default_id"
    Level<public> : int = 1
    FloorIndex<public> : int = 0
    SlotIndex<public> : int = 0
    MutationIndex<public> : int = 0
    Rarity<public> : int = 0
    MoneyPerSecond<public> : int = 0

# Player Data
player_save_data<public> := class<final><persistable>:
    Version<public> : int = 2 # Incremented version
    SpeedLevel<public> : int = 0
    CarryCapacityLevel<public> : int = 0
    Gold<public> : int = 0
    Rebirths<public> : int = 0
    BaseLevel<public> : int = 0
    # Key: Hash (FloorIdx * 100 + SlotIdx) -> Val: Info
    PlacedBrainrots<public> : [int]placed_brainrot_info = map{}
    
    # Paint Persistence
    UnlockedPaints<public> : [int]int = map{0 => 1} 
    AppliedPaints<public> : [int]int = map{}

    # --- BRAINROT COLLECTION PERSISTENCE ---
    # Key: Brainrot ID (string) -> Value: Entry with Mutation info
    UnlockedCollection<public> : [string]brainrot_save_entry = map{}

    # Inventory / Stats
    EquippedItems<public> : []int = array{}
    UnlockedItems<public> : []int = array{}
    SelectedItem<public> : int = 0
    LastTimeWheelSpin<public> : int = 0

    # VIP Status
    IsVIP<public> : logic = false
    
    # Auto-Collect
    HasAutoCollect<public> : logic = false

    # X2 Multiplier
    HasX2Multiplier<public> : logic = false
    
    # Pinpad Persistence
    # Key: Code String -> Value: Timestamp (Int)
    UsedPinpadCodes<public> : [string]int = map{}
    
    # Zone Persistence
    # Key: Zone ID -> Value: 1 (Unlocked)
    UnlockedZones<public> : [string]int = map{}

brainrot_save_entry<public> := struct<concrete><persistable>:
    # 0 = Normal, 1 = Gold, 2 = Diamond, etc.
    UnlockedMutations<public> : []int = array{0}

# Constructor Helper for Immutable Pattern
MakePlayerSaveData<public><constructor>(OldTable : player_save_data, ?SpeedLevel:int = OldTable.SpeedLevel, ?CarryCapacityLevel:int = OldTable.CarryCapacityLevel, ?Gold:int = OldTable.Gold, ?Rebirths:int = OldTable.Rebirths, ?BaseLevel:int = OldTable.BaseLevel, ?PlacedBrainrots:[int]placed_brainrot_info = OldTable.PlacedBrainrots, ?UnlockedPaints:[int]int = OldTable.UnlockedPaints, ?AppliedPaints:[int]int = OldTable.AppliedPaints, ?UnlockedCollection:[string]brainrot_save_entry = OldTable.UnlockedCollection, ?EquippedItems:[]int = OldTable.EquippedItems, ?UnlockedItems:[]int = OldTable.UnlockedItems, ?SelectedItem:int = OldTable.SelectedItem, ?LastTimeWheelSpin:int = OldTable.LastTimeWheelSpin, ?IsVIP:logic = OldTable.IsVIP, ?HasAutoCollect:logic = OldTable.HasAutoCollect, ?HasX2Multiplier:logic = OldTable.HasX2Multiplier, ?UsedPinpadCodes:[string]int = OldTable.UsedPinpadCodes, ?UnlockedZones:[string]int = OldTable.UnlockedZones) := player_save_data:
    Version := OldTable.Version
    SpeedLevel := SpeedLevel
    CarryCapacityLevel := CarryCapacityLevel
    Gold := Gold
    Rebirths := Rebirths
    BaseLevel := BaseLevel
    PlacedBrainrots := PlacedBrainrots
    UnlockedPaints := UnlockedPaints
    AppliedPaints := AppliedPaints
    UnlockedCollection := UnlockedCollection
    EquippedItems := EquippedItems
    UnlockedItems := UnlockedItems
    SelectedItem := SelectedItem
    LastTimeWheelSpin := LastTimeWheelSpin
    IsVIP := IsVIP
    HasAutoCollect := HasAutoCollect
    HasX2Multiplier := HasX2Multiplier
    UsedPinpadCodes := UsedPinpadCodes
    UnlockedZones := UnlockedZones
    
# Removed misplaced maps from here

# Paint System Definitions
base_paint_enum<public> := enum:
    Default
    Gold
    SciFi
    Candy
    Cyberpunk
    DarkMatter

GetPaintIndex<public>(Paint : base_paint_enum) : int =
    case(Paint):
        base_paint_enum.Default => 0
        base_paint_enum.Gold => 1
        base_paint_enum.SciFi => 2
        base_paint_enum.Candy => 3
        base_paint_enum.Cyberpunk => 4
        base_paint_enum.DarkMatter => 5

GetPaintFromIndex<public>(Index : int) : base_paint_enum =
    case(Index):
        1 => base_paint_enum.Gold
        2 => base_paint_enum.SciFi
        3 => base_paint_enum.Candy
        4 => base_paint_enum.Cyberpunk
        5 => base_paint_enum.DarkMatter
        _ => base_paint_enum.Default

# Wave Definitions
wave_definition<public> := class<concrete>:

    @editable
    Name : string = "Default Wave"

    @editable
    SpeedKMH : float = 20.0 # Speed in Km/H

    @editable
    # Pool of pre-placed Creative Props (Classic MoveTo System)
    # Drag 5-10 duplicate props here in the Editor
    PropsPool : []creative_prop = array{}
    
    # Runtime State Tracking (managed by Manager, matched by index or reference?)
    # Since we can't edit checking 'IsBusy' on the prop directly without a wrapper or map.
    # Map failed. 
    # Let's try Map with checking 'if (creative_prop = creative_prop)'? No.
    
    # Alternative: The Manager builds the wrapper at runtime.
    # We keep PropsPool as []creative_prop (Easy for User).
    # The Manager converts this to internal list of Wrappers on Begin.
    
    @editable
    Damage : float = 100.0

wave_difficulty_enum<public> := enum:
    VerySlow
    Slow
    Fast
    VeryFast
    Diabolical

 
