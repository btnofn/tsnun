using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Fortnite.com/Devices }
using { /Verse.org/SceneGraph }

# Enums
brainrot_rarity<public> := enum:
    Common
    Rare       # Previously Uncommon
    Epic       # Previously Rare
    Legendary
    Mythic
    God        # Previously BrainrotGod
    Secret     # New
    OG         # Oldest Gallery / Original

brainrot_mutation<public> := enum:
    None
    Gold
    Diamond
    Rainbow 
    Galaxy
    Toxic
    Lava

# Helper Functions (File-level)
GetRarityIndex<public>(Rarity : brainrot_rarity) : int =
    case(Rarity):
        brainrot_rarity.Common => 1
        brainrot_rarity.Rare => 2
        brainrot_rarity.Epic => 3
        brainrot_rarity.Legendary => 4
        brainrot_rarity.Mythic => 5
        brainrot_rarity.God => 6
        brainrot_rarity.Secret => 7
        brainrot_rarity.OG => 8

GetMutationIndex<public>(Mutation : brainrot_mutation) : int =
    case(Mutation):
        brainrot_mutation.None => 0
        brainrot_mutation.Gold => 1
        brainrot_mutation.Diamond => 2
        brainrot_mutation.Rainbow => 3
        brainrot_mutation.Galaxy => 4
        brainrot_mutation.Toxic => 5
        brainrot_mutation.Lava => 6

GetMutationFromIndex<public>(Index : int) : brainrot_mutation =
    case(Index):
        1 => brainrot_mutation.Gold
        2 => brainrot_mutation.Diamond
        3 => brainrot_mutation.Rainbow
        4 => brainrot_mutation.Galaxy
        5 => brainrot_mutation.Toxic
        6 => brainrot_mutation.Lava
        _ => brainrot_mutation.None


# Defines a single collectible type
# NOTE: Mesh/Visual are now handled by Entity Prefabs in BrainrotEntities/
brainrot_type<public> := struct<concrete>:
    @editable
    ID : string = "default_id"  # Lowercase ID, must match BrainrotToEntity() mapping

    @editable
    Name : string = "Brainrot"  # Display name (ex: "Pipicoco")

    @editable
    LockedImage : texture = Texturs.DefaultTexture0 # Image displayed when locked

    @editable
    Icon : texture = Texturs.DefaultTexture0  # Normal Variation

    @editable
    ImageGold : texture = Texturs.DefaultTexture0

    @editable
    ImageDiamond : texture = Texturs.DefaultTexture0

    @editable
    ImageLava : texture = Texturs.DefaultTexture0

    @editable
    ImageGalaxy : texture = Texturs.DefaultTexture0

    @editable
    ImageRainbow : texture = Texturs.DefaultTexture0

    @editable
    ImageToxic : texture = Texturs.DefaultTexture0

    @editable
    Rarity : brainrot_rarity = brainrot_rarity.Common
    
    @editable
    ScoreValue : int = 10  # Points gained when collected

    @editable
    Cost : int = 100       # Purchase cost in Shop
    
    @editable
    BaseIncomePerSecond : float = 10.0  # Income generation per second
    
    @editable
    PossibleMutations : []brainrot_mutation = array{brainrot_mutation.None}  # For future mutations

    # Shared Runtime Wrapper
carried_item<public> := struct:
    Definition<public> : brainrot_type
    # Scene Graph Entity (spawned from Entity Prefab)
    Entity<public> : entity
    OriginalOwner<public> : ?agent = false  # Track for stealing logic

# Weighted rarity entry for zone spawn configuration
# Each zone defines an array of these to control spawn probabilities
rarity_weight<public> := struct<concrete>:
    @editable
    Rarity : brainrot_rarity = brainrot_rarity.Common

    @editable
    Weight : int = 10  # Relative weight (e.g. Common=70, Rare=20, Epic=8, Legendary=2)

GetMutationPrefab<public>(Mutation : brainrot_mutation) : entity =
    case(Mutation):
        brainrot_mutation.None => MutationEntities.PF_GoldMutation{}
        brainrot_mutation.Gold => MutationEntities.PF_GoldMutation{}
        brainrot_mutation.Diamond => MutationEntities.PF_DiamondMutation{}
        brainrot_mutation.Rainbow => MutationEntities.PF_RainbowMutation{}
        brainrot_mutation.Galaxy => MutationEntities.PF_GalaxyMutation{}
        brainrot_mutation.Toxic => MutationEntities.PF_ToxicMutation{}
        brainrot_mutation.Lava => MutationEntities.PF_LavaMutation{}
