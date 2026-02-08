
using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }

# Weighing for a single drop
loot_entry<public> := struct<concrete>:
    @editable
    BrainrotID : string = "pipicoco"
    @editable
    Weight : int = 10

# Definition of a Lucky Block outcome
lucky_block_definition<public> := struct<concrete>:
    @editable
    BlockID : string = "lucky_block_common"
    @editable
    LootTable : []loot_entry = array{}

# Global Access via Weak Map
var GlobalLuckyBlockManager : weak_map(session, lucky_block_manager_component) = map{}

# Scene Graph Component for Lucky Block Logic
lucky_block_manager_component<public> := class<final_super>(component):

    @editable
    LuckyBlocks : []lucky_block_definition = array{
        # --- COMMON BLOCKS (Drop Common Items) ---
        lucky_block_definition{ 
            BlockID := "lucky_67", 
            LootTable := array{
                loot_entry{BrainrotID := "lirili_larilla", Weight := 10},
                loot_entry{BrainrotID := "tim_cheese", Weight := 10},
                loot_entry{BrainrotID := "fluriflura", Weight := 10},
                loot_entry{BrainrotID := "svinina_bombardino", Weight := 10},
                loot_entry{BrainrotID := "pipi_kiwi", Weight := 10},
                loot_entry{BrainrotID := "bambini_tankini", Weight := 10},
                loot_entry{BrainrotID := "fishini_bossini", Weight := 10}
            } 
        },
        lucky_block_definition{ 
            BlockID := "lucky_sm", 
            LootTable := array{
                loot_entry{BrainrotID := "lirili_larilla", Weight := 10},
                loot_entry{BrainrotID := "tim_cheese", Weight := 10},
                loot_entry{BrainrotID := "fluriflura", Weight := 10},
                loot_entry{BrainrotID := "svinina_bombardino", Weight := 10},
                loot_entry{BrainrotID := "pipi_kiwi", Weight := 10},
                loot_entry{BrainrotID := "bambini_tankini", Weight := 10},
                loot_entry{BrainrotID := "fishini_bossini", Weight := 10}
            } 
        },

        # --- RARE BLOCKS (Drop Rare Items) ---
        lucky_block_definition{ 
            BlockID := "lucky_taco", 
            LootTable := array{
                loot_entry{BrainrotID := "trippi_troppi", Weight := 10},
                loot_entry{BrainrotID := "gangster_footera", Weight := 10},
                loot_entry{BrainrotID := "boneca_ambalabu", Weight := 10},
                loot_entry{BrainrotID := "ta_ta_ta_ta_sahur", Weight := 10},
                loot_entry{BrainrotID := "pipi_avocado", Weight := 10},
                loot_entry{BrainrotID := "six_seven", Weight := 10}
            } 
        },
        lucky_block_definition{ 
            BlockID := "lucky_los_tres", 
            LootTable := array{
                loot_entry{BrainrotID := "trippi_troppi", Weight := 10},
                loot_entry{BrainrotID := "gangster_footera", Weight := 10},
                loot_entry{BrainrotID := "boneca_ambalabu", Weight := 10},
                loot_entry{BrainrotID := "ta_ta_ta_ta_sahur", Weight := 10},
                loot_entry{BrainrotID := "pipi_avocado", Weight := 10},
                loot_entry{BrainrotID := "six_seven", Weight := 10}
            } 
        },

        # --- EPIC BLOCKS (Drop Epic Items) ---
        lucky_block_definition{ 
            BlockID := "lucky_og", 
            LootTable := array{
                loot_entry{BrainrotID := "cappuccino_assassino", Weight := 10},
                loot_entry{BrainrotID := "brr_brr_patapim", Weight := 10},
                loot_entry{BrainrotID := "trulimero_trulicina", Weight := 10},
                loot_entry{BrainrotID := "bambini_crostini", Weight := 10},
                loot_entry{BrainrotID := "bananita_dolphinita", Weight := 10},
                loot_entry{BrainrotID := "brri_bicus_bicus", Weight := 10},
                loot_entry{BrainrotID := "salamino_penguino", Weight := 10}
            } 
        },

        # --- LEGENDARY BLOCKS (Drop Legendary Items) ---
        lucky_block_definition{ 
            BlockID := "lucky_legendary", 
            LootTable := array{
                loot_entry{BrainrotID := "chimpanzini_bananini", Weight := 10},
                loot_entry{BrainrotID := "tirilikalika_tirilikalako", Weight := 10},
                loot_entry{BrainrotID := "ballerina_cappuccina", Weight := 10},
                loot_entry{BrainrotID := "burbaloni", Weight := 10},
                loot_entry{BrainrotID := "chef_crabracadabra", Weight := 10},
                loot_entry{BrainrotID := "glorbo_fruttodillo", Weight := 10},
                loot_entry{BrainrotID := "blueberrinni_octopusini", Weight := 10},
                loot_entry{BrainrotID := "pipi_potato", Weight := 10},
                loot_entry{BrainrotID := "strawberrelli_flamingelli", Weight := 10},
                loot_entry{BrainrotID := "sigma_boy", Weight := 10}
            } 
        },

        # --- MYTHIC/ROYAL BLOCKS (Drop Mythic Items) ---
        lucky_block_definition{ 
            BlockID := "lucky_royal", 
            LootTable := array{
                loot_entry{BrainrotID := "frigo_camelo", Weight := 10},
                loot_entry{BrainrotID := "orangutini_ananassini", Weight := 10},
                loot_entry{BrainrotID := "bombardiro_crocodilo", Weight := 10},
                loot_entry{BrainrotID := "spioniro_golubiro", Weight := 10},
                loot_entry{BrainrotID := "bombombini_gusini", Weight := 10},
                loot_entry{BrainrotID := "zibra_zubra_zibralini", Weight := 10},
                loot_entry{BrainrotID := "cavallo_virtuoso", Weight := 10},
                loot_entry{BrainrotID := "gorillo_watermelondrillo", Weight := 10},
                loot_entry{BrainrotID := "ganganzelli_trulala", Weight := 10},
                loot_entry{BrainrotID := "tob_tobi_tobi", Weight := 10},
                loot_entry{BrainrotID := "te_te_te_sahur", Weight := 10}
            } 
        },

        # --- BLACK/EVENT BLOCKS (Can Drop GOD Tier or High Tier with Mutation) ---
        lucky_block_definition{ 
            BlockID := "lucky_black", 
            LootTable := array{
                # GOD TIER PRIZES
                loot_entry{BrainrotID := "cocofanto_elefanto", Weight := 10},
                loot_entry{BrainrotID := "girafa_celestre", Weight := 10},
                loot_entry{BrainrotID := "matteo", Weight := 10},
                loot_entry{BrainrotID := "tralalero_tralala", Weight := 10},
                loot_entry{BrainrotID := "los_crocodillitos", Weight := 10},
                loot_entry{BrainrotID := "od_din_din_dun", Weight := 10},
                loot_entry{BrainrotID := "alessio", Weight := 10},
                loot_entry{BrainrotID := "espresso_signora", Weight := 10},
                loot_entry{BrainrotID := "orcalero_orcala", Weight := 10},
                loot_entry{BrainrotID := "bulbito_traktorito", Weight := 10},
                loot_entry{BrainrotID := "ballerino_lololo", Weight := 10},
                loot_entry{BrainrotID := "brr_es_teh_patipum", Weight := 10},
                loot_entry{BrainrotID := "piccione_macchina", Weight := 10},
                loot_entry{BrainrotID := "mastodontico_telepiedone", Weight := 10},
                loot_entry{BrainrotID := "pakrahmat", Weight := 10},
                loot_entry{BrainrotID := "garama", Weight := 10},
                loot_entry{BrainrotID := "gigalitraktos_spidorobos", Weight := 10},
                loot_entry{BrainrotID := "il_sacro_cabrospag", Weight := 10}
            } 
        }
    }

    OnBeginSimulation<override>():void =
        if (set GlobalLuckyBlockManager[GetSession()] = Self):
            # Print("[LuckyBlockManager] ✅ Component Active & Registered Global Singleton.")

    IsLuckyBlock<public>(ID : string) : logic =
        # # Print("DEBUG [LBM]: Checking IsLuckyBlock('{ID}')...")
        for (Block : LuckyBlocks):
             if (Block.BlockID = ID):
                return true
        return false

    RollLoot<public>(BlockID : string, Mutation : brainrot_mutation) : ?string =
        var MaybeDef : ?lucky_block_definition = false
        for (Block : LuckyBlocks):
            if (Block.BlockID = BlockID):
                set MaybeDef = option{Block}

        if (Def := MaybeDef?):
            var TotalWeight : int = 0
            for (Entry : Def.LootTable):
                set TotalWeight += Entry.Weight

            if (TotalWeight > 0):
                Roll := GetRandomInt(0, TotalWeight - 1)

                var CurrentWeight : int = 0
                for (Entry : Def.LootTable):
                    set CurrentWeight += Entry.Weight
                    if (Roll < CurrentWeight):
                        # Print("LuckyBlockManager: Rolled {Roll}/{TotalWeight} -> Winner: {Entry.BrainrotID}")
                        return option{Entry.BrainrotID}
            else:
                # Print("LuckyBlockManager: Error - Total Weight is 0 for {BlockID}")
        else:
            # Print("LuckyBlockManager: Error - Definition not found for {BlockID}")
             
        return false

    # Hook into Global Event Manager
    GetActiveEventMutation<public>() : brainrot_mutation =
        if (EM := GlobalEventManager[GetSession()]):
            return EM.GetActiveMutation()
        return brainrot_mutation.None

    # Checks if the brainrot is valid and initializes it for the player
    InitializeBrainRotForPlayer<public>(BrainRot : brainrot_component, Owner : agent):void=
        # # Print("LBM: Initializing BrainRot for Player.")
        NoOp := 0



