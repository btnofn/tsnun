using { /Verse.org/SceneGraph }
using { /Verse.org/Assets }
using { /Verse.org/Simulation }
using { Meshes }

# ==============================================================================
# LUCKY BLOCK ENTITIES
# ==============================================================================
# Refined List: Removed Rainbow/Red. Black is reserved for Events.

# ==============================================================================
# NEW BRAINROT ENTITIES (Based on Rarity Mapping)
# ==============================================================================
# RESTORED MAPPING: ShortID -> PrefabClass
# ==============================================================================

# 3. Main Helper: String ID -> Entity Instance
BrainrotToEntity<public>(BrainrotID : string, ?Mutation : brainrot_mutation = brainrot_mutation.None) : ?entity =
    # 1. Resolve Target ID (Suffix Mapping)
    TargetID := if (Mutation <> brainrot_mutation.None) then "{BrainrotID}{GetMutationSuffix(Mutation)}" else BrainrotID
    
    # DEBUG: Validating Mutation Spawn
    Print("DEBUG [EntitySystem]: Requesting '{BrainrotID}'") 
    if (Mutation <> brainrot_mutation.None):
        Print("DEBUG [EntitySystem]: Mutation Active: {GetMutationSuffix(Mutation)} -> TargetID: '{TargetID}'")
    else:
        Print("DEBUG [EntitySystem]: Base Spawn -> TargetID: '{TargetID}'")
    

    if (TargetID = "lucky_67"):
        return option{LuckyBox.lucky_block_67{}}
    if (TargetID = "lucky_67_gold"):
        return option{LuckyBox.lucky_block_67_gold{}}
    if (TargetID = "lucky_67_diamond"):
        return option{LuckyBox.lucky_block_67_diamond{}}
    if (TargetID = "lucky_67_galaxy"):
        return option{LuckyBox.lucky_block_67_galaxy{}}
    if (TargetID = "lucky_67_lava"):
        return option{LuckyBox.lucky_block_67_lava{}}
    if (TargetID = "lucky_67_rainbow"):
        return option{LuckyBox.lucky_block_67_rainbow{}}
    if (TargetID = "lucky_67_toxic"):
        return option{LuckyBox.lucky_block_67_toxic{}}
    if (TargetID = "lucky_sm"):
        return option{LuckyBox.lucky_block_sm{}}
    if (TargetID = "lucky_sm_gold"):
        return option{LuckyBox.lucky_block_sm_gold{}}
    if (TargetID = "lucky_sm_diamond"):
        return option{LuckyBox.lucky_block_sm_diamond{}}
    if (TargetID = "lucky_sm_galaxy"):
        return option{LuckyBox.lucky_block_sm_galaxy{}}
    if (TargetID = "lucky_sm_lava"):
        return option{LuckyBox.lucky_block_sm_lava{}}
    if (TargetID = "lucky_sm_rainbow"):
        return option{LuckyBox.lucky_block_sm_rainbow{}}
    if (TargetID = "lucky_sm_toxic"):
        return option{LuckyBox.lucky_block_sm_toxic{}}
    if (TargetID = "lucky_taco"):
        return option{LuckyBox.lucky_block_taco{}}
    if (TargetID = "lucky_taco_gold"):
        return option{LuckyBox.lucky_block_taco_gold{}}
    if (TargetID = "lucky_taco_diamond"):
        return option{LuckyBox.lucky_block_taco_diamond{}}
    if (TargetID = "lucky_taco_galaxy"):
        return option{LuckyBox.lucky_block_taco_galaxy{}}
    if (TargetID = "lucky_taco_lava"):
        return option{LuckyBox.lucky_block_taco_lava{}}
    if (TargetID = "lucky_taco_rainbow"):
        return option{LuckyBox.lucky_block_taco_rainbow{}}
    if (TargetID = "lucky_taco_toxic"):
        return option{LuckyBox.lucky_block_taco_toxic{}}
    if (TargetID = "lucky_los_tres"):
        return option{LuckyBox.lucky_block_los_tres{}}
    if (TargetID = "lucky_los_tres_gold"):
        return option{LuckyBox.lucky_block_los_tres_gold{}}
    if (TargetID = "lucky_los_tres_diamond"):
        return option{LuckyBox.lucky_block_los_tres_diamond{}}
    if (TargetID = "lucky_los_tres_galaxy"):
        return option{LuckyBox.lucky_block_los_tres_galaxy{}}
    if (TargetID = "lucky_los_tres_lava"):
        return option{LuckyBox.lucky_block_los_tres_lava{}}
    if (TargetID = "lucky_los_tres_rainbow"):
        return option{LuckyBox.lucky_block_los_tres_rainbow{}}
    if (TargetID = "lucky_los_tres_toxic"):
        return option{LuckyBox.lucky_block_los_tres_toxic{}}
    if (TargetID = "lucky_og"):
        return option{LuckyBox.lucky_block_og_swaggy{}}
    if (TargetID = "lucky_og_gold"):
        return option{LuckyBox.lucky_block_og_swaggy_gold{}}
    if (TargetID = "lucky_og_diamond"):
        return option{LuckyBox.lucky_block_og_swaggy_diamond{}}
    if (TargetID = "lucky_og_galaxy"):
        return option{LuckyBox.lucky_block_og_swaggy_galaxy{}}
    if (TargetID = "lucky_og_lava"):
        return option{LuckyBox.lucky_block_og_swaggy_lava{}}
    if (TargetID = "lucky_og_rainbow"):
        return option{LuckyBox.lucky_block_og_swaggy_rainbow{}}
    if (TargetID = "lucky_og_toxic"):
        return option{LuckyBox.lucky_block_og_swaggy_toxic{}}
    if (TargetID = "lucky_legendary"):
        return option{LuckyBox.lucky_block_legendary{}}
    if (TargetID = "lucky_legendary_gold"):
        return option{LuckyBox.lucky_block_legendary_gold{}}
    if (TargetID = "lucky_legendary_diamond"):
        return option{LuckyBox.lucky_block_legendary_diamond{}}
    if (TargetID = "lucky_legendary_galaxy"):
        return option{LuckyBox.lucky_block_legendary_galaxy{}}
    if (TargetID = "lucky_legendary_lava"):
        return option{LuckyBox.lucky_block_legendary_lava{}}
    if (TargetID = "lucky_legendary_rainbow"):
        return option{LuckyBox.lucky_block_legendary_rainbow{}}
    if (TargetID = "lucky_legendary_toxic"):
        return option{LuckyBox.lucky_block_legendary_toxic{}}
    if (TargetID = "lucky_royal"):
        return option{LuckyBox.lucky_block_royal{}}
    if (TargetID = "lucky_royal_gold"):
        return option{LuckyBox.lucky_block_royal_gold{}}
    if (TargetID = "lucky_royal_diamond"):
        return option{LuckyBox.lucky_block_royal_diamond{}}
    if (TargetID = "lucky_royal_galaxy"):
        return option{LuckyBox.lucky_block_royal_galaxy{}}
    if (TargetID = "lucky_royal_lava"):
        return option{LuckyBox.lucky_block_royal_lava{}}
    if (TargetID = "lucky_royal_rainbow"):
        return option{LuckyBox.lucky_block_royal_rainbow{}}
    if (TargetID = "lucky_royal_toxic"):
        return option{LuckyBox.lucky_block_royal_toxic{}}
    if (TargetID = "lucky_black"):
        return option{LuckyBox.lucky_block_black{}}
    if (TargetID = "lucky_black_gold"):
        return option{LuckyBox.lucky_block_black_gold{}}
    if (TargetID = "lucky_black_diamond"):
        return option{LuckyBox.lucky_block_black_diamond{}}
    if (TargetID = "lucky_black_galaxy"):
        return option{LuckyBox.lucky_block_black_galaxy{}}
    if (TargetID = "lucky_black_lava"):
        return option{LuckyBox.lucky_block_black_lava{}}
    if (TargetID = "lucky_black_rainbow"):
        return option{LuckyBox.lucky_block_black_rainbow{}}
    if (TargetID = "lucky_black_toxic"):
        return option{LuckyBox.lucky_block_black_toxic{}}
    if (TargetID = "lirili_larilla"):
        return option{CommonItems.lirili_larilla{}}
    if (TargetID = "lirili_larilla_gold"):
        return option{CommonItems.lirili_larilla_gold{}}
    if (TargetID = "lirili_larilla_diamond"):
        return option{CommonItems.lirili_larilla_diamond{}}
    if (TargetID = "lirili_larilla_galaxy"):
        return option{CommonItems.lirili_larilla_galaxy{}}
    if (TargetID = "lirili_larilla_lava"):
        return option{CommonItems.lirili_larilla_lava{}}
    if (TargetID = "lirili_larilla_rainbow"):
        return option{CommonItems.lirili_larilla_rainbow{}}
    if (TargetID = "lirili_larilla_toxic"):
        return option{CommonItems.lirili_larilla_toxic{}}
    if (TargetID = "tim_cheese"):
        return option{CommonItems.tim_cheese{}}
    if (TargetID = "tim_cheese_gold"):
        return option{CommonItems.tim_cheese_gold{}}
    if (TargetID = "tim_cheese_diamond"):
        return option{CommonItems.tim_cheese_diamond{}}
    if (TargetID = "tim_cheese_galaxy"):
        return option{CommonItems.tim_cheese_galaxy{}}
    if (TargetID = "tim_cheese_lava"):
        return option{CommonItems.tim_cheese_lava{}}
    if (TargetID = "tim_cheese_rainbow"):
        return option{CommonItems.tim_cheese_rainbow{}}
    if (TargetID = "tim_cheese_toxic"):
        return option{CommonItems.tim_cheese_toxic{}}
    if (TargetID = "fluriflura"):
        return option{CommonItems.fluriflura{}}
    if (TargetID = "fluriflura_gold"):
        return option{CommonItems.fluriflura_gold{}}
    if (TargetID = "fluriflura_diamond"):
        return option{CommonItems.fluriflura_diamond{}}
    if (TargetID = "fluriflura_galaxy"):
        return option{CommonItems.fluriflura_galaxy{}}
    if (TargetID = "fluriflura_lava"):
        return option{CommonItems.fluriflura_lava{}}
    if (TargetID = "fluriflura_rainbow"):
        return option{CommonItems.fluriflura_rainbow{}}
    if (TargetID = "fluriflura_toxic"):
        return option{CommonItems.fluriflura_toxic{}}
    if (TargetID = "svinina_bombardino"):
        return option{CommonItems.svinina_bombardino{}}
    if (TargetID = "svinina_bombardino_gold"):
        return option{CommonItems.svinina_bombardino_gold{}}
    if (TargetID = "svinina_bombardino_diamond"):
        return option{CommonItems.svinina_bombardino_diamond{}}
    if (TargetID = "svinina_bombardino_galaxy"):
        return option{CommonItems.svinina_bombardino_galaxy{}}
    if (TargetID = "svinina_bombardino_lava"):
        return option{CommonItems.svinina_bombardino_lava{}}
    if (TargetID = "svinina_bombardino_rainbow"):
        return option{CommonItems.svinina_bombardino_rainbow{}}
    if (TargetID = "svinina_bombardino_toxic"):
        return option{CommonItems.svinina_bombardino_toxic{}}
    if (TargetID = "pipi_kiwi"):
        return option{CommonItems.pipi_kiwi{}}
    if (TargetID = "pipi_kiwi_gold"):
        return option{CommonItems.pipi_kiwi_gold{}}
    if (TargetID = "pipi_kiwi_diamond"):
        return option{CommonItems.pipi_kiwi_diamond{}}
    if (TargetID = "pipi_kiwi_galaxy"):
        return option{CommonItems.pipi_kiwi_galaxy{}}
    if (TargetID = "pipi_kiwi_lava"):
        return option{CommonItems.pipi_kiwi_lava{}}
    if (TargetID = "pipi_kiwi_rainbow"):
        return option{CommonItems.pipi_kiwi_rainbow{}}
    if (TargetID = "pipi_kiwi_toxic"):
        return option{CommonItems.pipi_kiwi_toxic{}}
    if (TargetID = "bambini_tankini"):
        return option{CommonItems.bambini_tankini{}}
    if (TargetID = "bambini_tankini_gold"):
        return option{CommonItems.bambini_tankini_gold{}}
    if (TargetID = "bambini_tankini_diamond"):
        return option{CommonItems.bambini_tankini_diamond{}}
    if (TargetID = "bambini_tankini_galaxy"):
        return option{CommonItems.bambini_tankini_galaxy{}}
    if (TargetID = "bambini_tankini_lava"):
        return option{CommonItems.bambini_tankini_lava{}}
    if (TargetID = "bambini_tankini_rainbow"):
        return option{CommonItems.bambini_tankini_rainbow{}}
    if (TargetID = "bambini_tankini_toxic"):
        return option{CommonItems.bambini_tankini_toxic{}}
    if (TargetID = "fishini_bossini"):
        return option{CommonItems.fishini_bossini{}}
    if (TargetID = "fishini_bossini_gold"):
        return option{CommonItems.fishini_bossini_gold{}}
    if (TargetID = "fishini_bossini_diamond"):
        return option{CommonItems.fishini_bossini_diamond{}}
    if (TargetID = "fishini_bossini_galaxy"):
        return option{CommonItems.fishini_bossini_galaxy{}}
    if (TargetID = "fishini_bossini_lava"):
        return option{CommonItems.fishini_bossini_lava{}}
    if (TargetID = "fishini_bossini_rainbow"):
        return option{CommonItems.fishini_bossini_rainbow{}}
    if (TargetID = "fishini_bossini_toxic"):
        return option{CommonItems.fishini_bossini_toxic{}}
    if (TargetID = "trippi_troppi"):
        return option{RareItems.trippi_troppi{}}
    <#if (TargetID = "trippi_troppi_gold"):
        return option{RareItems.trippi_troppi_gold{}}
    if (TargetID = "trippi_troppi_diamond"):
        return option{RareItems.trippi_troppi_diamond{}}
    if (TargetID = "trippi_troppi_galaxy"):
        return option{RareItems.trippi_troppi_galaxy{}}
    if (TargetID = "trippi_troppi_lava"):
        return option{RareItems.trippi_troppi_lava{}}
    if (TargetID = "trippi_troppi_rainbow"):
        return option{RareItems.trippi_troppi_rainbow{}}
    if (TargetID = "trippi_troppi_toxic"):
        return option{RareItems.trippi_troppi_toxic{}}
    if (TargetID = "gangster_footera"):
        return option{RareItems.gangster_footera{}}
    if (TargetID = "gangster_footera_gold"):
        return option{RareItems.gangster_footera_gold{}}
    if (TargetID = "gangster_footera_diamond"):
        return option{RareItems.gangster_footera_diamond{}}
    if (TargetID = "gangster_footera_galaxy"):
        return option{RareItems.gangster_footera_galaxy{}}
    if (TargetID = "gangster_footera_lava"):
        return option{RareItems.gangster_footera_lava{}}
    if (TargetID = "gangster_footera_rainbow"):
        return option{RareItems.gangster_footera_rainbow{}}
    if (TargetID = "gangster_footera_toxic"):
        return option{RareItems.gangster_footera_toxic{}}
    if (TargetID = "boneca_ambalabu"):
        return option{RareItems.boneca_ambalabu{}}
    if (TargetID = "boneca_ambalabu_gold"):
        return option{RareItems.boneca_ambalabu_gold{}}
    if (TargetID = "boneca_ambalabu_diamond"):
        return option{RareItems.boneca_ambalabu_diamond{}}
    if (TargetID = "boneca_ambalabu_galaxy"):
        return option{RareItems.boneca_ambalabu_galaxy{}}
    if (TargetID = "boneca_ambalabu_lava"):
        return option{RareItems.boneca_ambalabu_lava{}}
    if (TargetID = "boneca_ambalabu_rainbow"):
        return option{RareItems.boneca_ambalabu_rainbow{}}
    if (TargetID = "boneca_ambalabu_toxic"):
        return option{RareItems.boneca_ambalabu_toxic{}}
    if (TargetID = "ta_ta_ta_ta_sahur"):
        return option{RareItems.ta_ta_ta_ta_sahur{}}
    if (TargetID = "ta_ta_ta_ta_sahur_gold"):
        return option{RareItems.ta_ta_ta_ta_sahur_gold{}}
    if (TargetID = "ta_ta_ta_ta_sahur_diamond"):
        return option{RareItems.ta_ta_ta_ta_sahur_diamond{}}
    if (TargetID = "ta_ta_ta_ta_sahur_galaxy"):
        return option{RareItems.ta_ta_ta_ta_sahur_galaxy{}}
    if (TargetID = "ta_ta_ta_ta_sahur_lava"):
        return option{RareItems.ta_ta_ta_ta_sahur_lava{}}
    if (TargetID = "ta_ta_ta_ta_sahur_rainbow"):
        return option{RareItems.ta_ta_ta_ta_sahur_rainbow{}}
    if (TargetID = "ta_ta_ta_ta_sahur_toxic"):
        return option{RareItems.ta_ta_ta_ta_sahur_toxic{}}
    if (TargetID = "pipi_avocado"):
        return option{RareItems.pipi_avocado{}}
    if (TargetID = "pipi_avocado_gold"):
        return option{RareItems.pipi_avocado_gold{}}
    if (TargetID = "pipi_avocado_diamond"):
        return option{RareItems.pipi_avocado_diamond{}}
    if (TargetID = "pipi_avocado_galaxy"):
        return option{RareItems.pipi_avocado_galaxy{}}
    if (TargetID = "pipi_avocado_lava"):
        return option{RareItems.pipi_avocado_lava{}}
    if (TargetID = "pipi_avocado_rainbow"):
        return option{RareItems.pipi_avocado_rainbow{}}
    if (TargetID = "pipi_avocado_toxic"):
        return option{RareItems.pipi_avocado_toxic{}}
    if (TargetID = "six_seven"):
        return option{RareItems.six_seven{}}
    if (TargetID = "six_seven_gold"):
        return option{RareItems.six_seven_gold{}}
    if (TargetID = "six_seven_diamond"):
        return option{RareItems.six_seven_diamond{}}
    if (TargetID = "six_seven_galaxy"):
        return option{RareItems.six_seven_galaxy{}}
    if (TargetID = "six_seven_lava"):
        return option{RareItems.six_seven_lava{}}
    if (TargetID = "six_seven_rainbow"):
        return option{RareItems.six_seven_rainbow{}}
    if (TargetID = "six_seven_toxic"):
        return option{RareItems.six_seven_toxic{}}#>
    if (TargetID = "cappuccino_assassino"):
        return option{EpicItems.cappuccino_assassino{}}
    if (TargetID = "cappuccino_assassino_gold"):
        return option{EpicItems.cappuccino_assassino_gold{}}
    if (TargetID = "cappuccino_assassino_diamond"):
        return option{EpicItems.cappuccino_assassino_diamond{}}
    if (TargetID = "cappuccino_assassino_galaxy"):
        return option{EpicItems.cappuccino_assassino_galaxy{}}
    if (TargetID = "cappuccino_assassino_lava"):
        return option{EpicItems.cappuccino_assassino_lava{}}
    if (TargetID = "cappuccino_assassino_rainbow"):
        return option{EpicItems.cappuccino_assassino_rainbow{}}
    if (TargetID = "cappuccino_assassino_toxic"):
        return option{EpicItems.cappuccino_assassino_toxic{}}
    if (TargetID = "brr_brr_patapim"):
        return option{EpicItems.brr_brr_patapim{}}
    if (TargetID = "brr_brr_patapim_gold"):
        return option{EpicItems.brr_brr_patapim_gold{}}
    if (TargetID = "brr_brr_patapim_diamond"):
        return option{EpicItems.brr_brr_patapim_diamond{}}
    if (TargetID = "brr_brr_patapim_galaxy"):
        return option{EpicItems.brr_brr_patapim_galaxy{}}
    if (TargetID = "brr_brr_patapim_lava"):
        return option{EpicItems.brr_brr_patapim_lava{}}
    if (TargetID = "brr_brr_patapim_rainbow"):
        return option{EpicItems.brr_brr_patapim_rainbow{}}
    if (TargetID = "brr_brr_patapim_toxic"):
        return option{EpicItems.brr_brr_patapim_toxic{}}
    if (TargetID = "trulimero_trulicina"):
        return option{EpicItems.trulimero_trulicina{}}
    if (TargetID = "trulimero_trulicina_gold"):
        return option{EpicItems.trulimero_trulicina_gold{}}
    if (TargetID = "trulimero_trulicina_diamond"):
        return option{EpicItems.trulimero_trulicina_diamond{}}
    if (TargetID = "trulimero_trulicina_galaxy"):
        return option{EpicItems.trulimero_trulicina_galaxy{}}
    if (TargetID = "trulimero_trulicina_lava"):
        return option{EpicItems.trulimero_trulicina_lava{}}
    if (TargetID = "trulimero_trulicina_rainbow"):
        return option{EpicItems.trulimero_trulicina_rainbow{}}
    if (TargetID = "trulimero_trulicina_toxic"):
        return option{EpicItems.trulimero_trulicina_toxic{}}
    if (TargetID = "bambini_crostini"):
        return option{EpicItems.bambini_crostini{}}
    if (TargetID = "bambini_crostini_gold"):
        return option{EpicItems.bambini_crostini_gold{}}
    if (TargetID = "bambini_crostini_diamond"):
        return option{EpicItems.bambini_crostini_diamond{}}
    if (TargetID = "bambini_crostini_galaxy"):
        return option{EpicItems.bambini_crostini_galaxy{}}
    if (TargetID = "bambini_crostini_lava"):
        return option{EpicItems.bambini_crostini_lava{}}
    if (TargetID = "bambini_crostini_rainbow"):
        return option{EpicItems.bambini_crostini_rainbow{}}
    if (TargetID = "bambini_crostini_toxic"):
        return option{EpicItems.bambini_crostini_toxic{}}
    if (TargetID = "bananita_dolphinita"):
        return option{EpicItems.bananita_dolphinita{}}
    if (TargetID = "bananita_dolphinita_gold"):
        return option{EpicItems.bananita_dolphinita_gold{}}
    if (TargetID = "bananita_dolphinita_diamond"):
        return option{EpicItems.bananita_dolphinita_diamond{}}
    if (TargetID = "bananita_dolphinita_galaxy"):
        return option{EpicItems.bananita_dolphinita_galaxy{}}
    if (TargetID = "bananita_dolphinita_lava"):
        return option{EpicItems.bananita_dolphinita_lava{}}
    if (TargetID = "bananita_dolphinita_rainbow"):
        return option{EpicItems.bananita_dolphinita_rainbow{}}
    if (TargetID = "bananita_dolphinita_toxic"):
        return option{EpicItems.bananita_dolphinita_toxic{}}
    if (TargetID = "brri_bicus_bicus"):
        return option{EpicItems.brri_bicus_bicus{}}
    if (TargetID = "brri_bicus_bicus_gold"):
        return option{EpicItems.brri_bicus_bicus_gold{}}
    if (TargetID = "brri_bicus_bicus_diamond"):
        return option{EpicItems.brri_bicus_bicus_diamond{}}
    if (TargetID = "brri_bicus_bicus_galaxy"):
        return option{EpicItems.brri_bicus_bicus_galaxy{}}
    if (TargetID = "brri_bicus_bicus_lava"):
        return option{EpicItems.brri_bicus_bicus_lava{}}
    if (TargetID = "brri_bicus_bicus_rainbow"):
        return option{EpicItems.brri_bicus_bicus_rainbow{}}
    if (TargetID = "brri_bicus_bicus_toxic"):
        return option{EpicItems.brri_bicus_bicus_toxic{}}
    if (TargetID = "salamino_penguino"):
        return option{EpicItems.salamino_penguino{}}
    if (TargetID = "salamino_penguino_gold"):
        return option{EpicItems.salamino_penguino_gold{}}
    if (TargetID = "salamino_penguino_diamond"):
        return option{EpicItems.salamino_penguino_diamond{}}
    if (TargetID = "salamino_penguino_galaxy"):
        return option{EpicItems.salamino_penguino_galaxy{}}
    if (TargetID = "salamino_penguino_lava"):
        return option{EpicItems.salamino_penguino_lava{}}
    if (TargetID = "salamino_penguino_rainbow"):
        return option{EpicItems.salamino_penguino_rainbow{}}
    if (TargetID = "salamino_penguino_toxic"):
        return option{EpicItems.salamino_penguino_toxic{}}
    if (TargetID = "chimpanzini_bananini"):
        return option{LegendaryItems.chimpanzini_bananini{}}
    if (TargetID = "chimpanzini_bananini_gold"):
        return option{LegendaryItems.chimpanzini_bananini_gold{}}
    if (TargetID = "chimpanzini_bananini_diamond"):
        return option{LegendaryItems.chimpanzini_bananini_diamond{}}
    if (TargetID = "chimpanzini_bananini_galaxy"):
        return option{LegendaryItems.chimpanzini_bananini_galaxy{}}
    if (TargetID = "chimpanzini_bananini_lava"):
        return option{LegendaryItems.chimpanzini_bananini_lava{}}
    if (TargetID = "chimpanzini_bananini_rainbow"):
        return option{LegendaryItems.chimpanzini_bananini_rainbow{}}
    if (TargetID = "chimpanzini_bananini_toxic"):
        return option{LegendaryItems.chimpanzini_bananini_toxic{}}
    if (TargetID = "tirilikalika_tirilikalako"):
        return option{LegendaryItems.tirilikalika_tirilikalako{}}
    if (TargetID = "tirilikalika_tirilikalako_gold"):
        return option{LegendaryItems.tirilikalika_tirilikalako_gold{}}
    if (TargetID = "tirilikalika_tirilikalako_diamond"):
        return option{LegendaryItems.tirilikalika_tirilikalako_diamond{}}
    if (TargetID = "tirilikalika_tirilikalako_galaxy"):
        return option{LegendaryItems.tirilikalika_tirilikalako_galaxy{}}
    if (TargetID = "tirilikalika_tirilikalako_lava"):
        return option{LegendaryItems.tirilikalika_tirilikalako_lava{}}
    if (TargetID = "tirilikalika_tirilikalako_rainbow"):
        return option{LegendaryItems.tirilikalika_tirilikalako_rainbow{}}
    if (TargetID = "tirilikalika_tirilikalako_toxic"):
        return option{LegendaryItems.tirilikalika_tirilikalako_toxic{}}
    if (TargetID = "ballerina_cappuccina"):
        return option{LegendaryItems.ballerina_cappuccina{}}
    if (TargetID = "ballerina_cappuccina_gold"):
        return option{LegendaryItems.ballerina_cappuccina_gold{}}
    if (TargetID = "ballerina_cappuccina_diamond"):
        return option{LegendaryItems.ballerina_cappuccina_diamond{}}
    if (TargetID = "ballerina_cappuccina_galaxy"):
        return option{LegendaryItems.ballerina_cappuccina_galaxy{}}
    if (TargetID = "ballerina_cappuccina_lava"):
        return option{LegendaryItems.ballerina_cappuccina_lava{}}
    if (TargetID = "ballerina_cappuccina_rainbow"):
        return option{LegendaryItems.ballerina_cappuccina_rainbow{}}
    if (TargetID = "ballerina_cappuccina_toxic"):
        return option{LegendaryItems.ballerina_cappuccina_toxic{}}
    if (TargetID = "burbaloni"):
        return option{LegendaryItems.burbaloni{}}
    if (TargetID = "burbaloni_gold"):
        return option{LegendaryItems.burbaloni_gold{}}
    if (TargetID = "burbaloni_diamond"):
        return option{LegendaryItems.burbaloni_diamond{}}
    if (TargetID = "burbaloni_galaxy"):
        return option{LegendaryItems.burbaloni_galaxy{}}
    if (TargetID = "burbaloni_lava"):
        return option{LegendaryItems.burbaloni_lava{}}
    if (TargetID = "burbaloni_rainbow"):
        return option{LegendaryItems.burbaloni_rainbow{}}
    if (TargetID = "burbaloni_toxic"):
        return option{LegendaryItems.burbaloni_toxic{}}
    if (TargetID = "chef_crabracadabra"):
        return option{LegendaryItems.chef_crabracadabra{}}
    if (TargetID = "chef_crabracadabra_gold"):
        return option{LegendaryItems.chef_crabracadabra_gold{}}
    if (TargetID = "chef_crabracadabra_diamond"):
        return option{LegendaryItems.chef_crabracadabra_diamond{}}
    if (TargetID = "chef_crabracadabra_galaxy"):
        return option{LegendaryItems.chef_crabracadabra_galaxy{}}
    if (TargetID = "chef_crabracadabra_lava"):
        return option{LegendaryItems.chef_crabracadabra_lava{}}
    if (TargetID = "chef_crabracadabra_rainbow"):
        return option{LegendaryItems.chef_crabracadabra_rainbow{}}
    if (TargetID = "chef_crabracadabra_toxic"):
        return option{LegendaryItems.chef_crabracadabra_toxic{}}
    if (TargetID = "glorbo_fruttodillo"):
        return option{LegendaryItems.glorbo_fruttodillo{}}
    if (TargetID = "glorbo_fruttodillo_gold"):
        return option{LegendaryItems.glorbo_fruttodillo_gold{}}
    if (TargetID = "glorbo_fruttodillo_diamond"):
        return option{LegendaryItems.glorbo_fruttodillo_diamond{}}
    if (TargetID = "glorbo_fruttodillo_galaxy"):
        return option{LegendaryItems.glorbo_fruttodillo_galaxy{}}
    if (TargetID = "glorbo_fruttodillo_lava"):
        return option{LegendaryItems.glorbo_fruttodillo_lava{}}
    if (TargetID = "glorbo_fruttodillo_rainbow"):
        return option{LegendaryItems.glorbo_fruttodillo_rainbow{}}
    if (TargetID = "glorbo_fruttodillo_toxic"):
        return option{LegendaryItems.glorbo_fruttodillo_toxic{}}
    if (TargetID = "blueberrinni_octopusini"):
        return option{LegendaryItems.blueberrinni_octopusini{}}
    if (TargetID = "blueberrinni_octopusini_gold"):
        return option{LegendaryItems.blueberrinni_octopusini_gold{}}
    if (TargetID = "blueberrinni_octopusini_diamond"):
        return option{LegendaryItems.blueberrinni_octopusini_diamond{}}
    if (TargetID = "blueberrinni_octopusini_galaxy"):
        return option{LegendaryItems.blueberrinni_octopusini_galaxy{}}
    if (TargetID = "blueberrinni_octopusini_lava"):
        return option{LegendaryItems.blueberrinni_octopusini_lava{}}
    if (TargetID = "blueberrinni_octopusini_rainbow"):
        return option{LegendaryItems.blueberrinni_octopusini_rainbow{}}
    if (TargetID = "blueberrinni_octopusini_toxic"):
        return option{LegendaryItems.blueberrinni_octopusini_toxic{}}
    if (TargetID = "pipi_potato"):
        return option{LegendaryItems.pipi_potato{}}
    if (TargetID = "pipi_potato_gold"):
        return option{LegendaryItems.pipi_potato_gold{}}
    if (TargetID = "pipi_potato_diamond"):
        return option{LegendaryItems.pipi_potato_diamond{}}
    if (TargetID = "pipi_potato_galaxy"):
        return option{LegendaryItems.pipi_potato_galaxy{}}
    if (TargetID = "pipi_potato_lava"):
        return option{LegendaryItems.pipi_potato_lava{}}
    if (TargetID = "pipi_potato_rainbow"):
        return option{LegendaryItems.pipi_potato_rainbow{}}
    if (TargetID = "pipi_potato_toxic"):
        return option{LegendaryItems.pipi_potato_toxic{}}
    if (TargetID = "strawberrelli_flamingelli"):
        return option{LegendaryItems.strawberrelli_flamingelli{}}
    if (TargetID = "strawberrelli_flamingelli_gold"):
        return option{LegendaryItems.strawberrelli_flamingelli_gold{}}
    if (TargetID = "strawberrelli_flamingelli_diamond"):
        return option{LegendaryItems.strawberrelli_flamingelli_diamond{}}
    if (TargetID = "strawberrelli_flamingelli_galaxy"):
        return option{LegendaryItems.strawberrelli_flamingelli_galaxy{}}
    if (TargetID = "strawberrelli_flamingelli_lava"):
        return option{LegendaryItems.strawberrelli_flamingelli_lava{}}
    if (TargetID = "strawberrelli_flamingelli_rainbow"):
        return option{LegendaryItems.strawberrelli_flamingelli_rainbow{}}
    if (TargetID = "strawberrelli_flamingelli_toxic"):
        return option{LegendaryItems.strawberrelli_flamingelli_toxic{}}
    if (TargetID = "sigma_boy"):
        return option{LegendaryItems.sigma_boy{}}
    if (TargetID = "sigma_boy_gold"):
        return option{LegendaryItems.sigma_boy_gold{}}
    if (TargetID = "sigma_boy_diamond"):
        return option{LegendaryItems.sigma_boy_diamond{}}
    if (TargetID = "sigma_boy_galaxy"):
        return option{LegendaryItems.sigma_boy_galaxy{}}
    if (TargetID = "sigma_boy_lava"):
        return option{LegendaryItems.sigma_boy_lava{}}
    if (TargetID = "sigma_boy_rainbow"):
        return option{LegendaryItems.sigma_boy_rainbow{}}
    if (TargetID = "sigma_boy_toxic"):
        return option{LegendaryItems.sigma_boy_toxic{}}
    if (TargetID = "frigo_camelo"):
        return option{MythicItems.frigo_camelo{}}
    <#if (TargetID = "frigo_camelo_gold"):
        return option{MythicItems.frigo_camelo_gold{}}
    if (TargetID = "frigo_camelo_diamond"):
        return option{MythicItems.frigo_camelo_diamond{}}
    if (TargetID = "frigo_camelo_galaxy"):
        return option{MythicItems.frigo_camelo_galaxy{}}
    if (TargetID = "frigo_camelo_lava"):
        return option{MythicItems.frigo_camelo_lava{}}
    if (TargetID = "frigo_camelo_rainbow"):
        return option{MythicItems.frigo_camelo_rainbow{}}
    if (TargetID = "frigo_camelo_toxic"):
        return option{MythicItems.frigo_camelo_toxic{}}
    if (TargetID = "orangutini_ananassini"):
        return option{MythicItems.orangutini_ananassini{}}
    if (TargetID = "orangutini_ananassini_gold"):
        return option{MythicItems.orangutini_ananassini_gold{}}
    if (TargetID = "orangutini_ananassini_diamond"):
        return option{MythicItems.orangutini_ananassini_diamond{}}
    if (TargetID = "orangutini_ananassini_galaxy"):
        return option{MythicItems.orangutini_ananassini_galaxy{}}
    if (TargetID = "orangutini_ananassini_lava"):
        return option{MythicItems.orangutini_ananassini_lava{}}
    if (TargetID = "orangutini_ananassini_rainbow"):
        return option{MythicItems.orangutini_ananassini_rainbow{}}
    if (TargetID = "orangutini_ananassini_toxic"):
        return option{MythicItems.orangutini_ananassini_toxic{}}
    if (TargetID = "bombardiro_crocodilo"):
        return option{MythicItems.bombardiro_crocodilo{}}
    if (TargetID = "bombardiro_crocodilo_gold"):
        return option{MythicItems.bombardiro_crocodilo_gold{}}
    if (TargetID = "bombardiro_crocodilo_diamond"):
        return option{MythicItems.bombardiro_crocodilo_diamond{}}
    if (TargetID = "bombardiro_crocodilo_galaxy"):
        return option{MythicItems.bombardiro_crocodilo_galaxy{}}
    if (TargetID = "bombardiro_crocodilo_lava"):
        return option{MythicItems.bombardiro_crocodilo_lava{}}
    if (TargetID = "bombardiro_crocodilo_rainbow"):
        return option{MythicItems.bombardiro_crocodilo_rainbow{}}
    if (TargetID = "bombardiro_crocodilo_toxic"):
        return option{MythicItems.bombardiro_crocodilo_toxic{}}
    if (TargetID = "spioniro_golubiro"):
        return option{MythicItems.spioniro_golubiro{}}
    if (TargetID = "spioniro_golubiro_gold"):
        return option{MythicItems.spioniro_golubiro_gold{}}
    if (TargetID = "spioniro_golubiro_diamond"):
        return option{MythicItems.spioniro_golubiro_diamond{}}
    if (TargetID = "spioniro_golubiro_galaxy"):
        return option{MythicItems.spioniro_golubiro_galaxy{}}
    if (TargetID = "spioniro_golubiro_lava"):
        return option{MythicItems.spioniro_golubiro_lava{}}
    if (TargetID = "spioniro_golubiro_rainbow"):
        return option{MythicItems.spioniro_golubiro_rainbow{}}
    if (TargetID = "spioniro_golubiro_toxic"):
        return option{MythicItems.spioniro_golubiro_toxic{}}
    if (TargetID = "bombombini_gusini"):
        return option{MythicItems.bombombini_gusini{}}
    if (TargetID = "bombombini_gusini_gold"):
        return option{MythicItems.bombombini_gusini_gold{}}
    if (TargetID = "bombombini_gusini_diamond"):
        return option{MythicItems.bombombini_gusini_diamond{}}
    if (TargetID = "bombombini_gusini_galaxy"):
        return option{MythicItems.bombombini_gusini_galaxy{}}
    if (TargetID = "bombombini_gusini_lava"):
        return option{MythicItems.bombombini_gusini_lava{}}
    if (TargetID = "bombombini_gusini_rainbow"):
        return option{MythicItems.bombombini_gusini_rainbow{}}
    if (TargetID = "bombombini_gusini_toxic"):
        return option{MythicItems.bombombini_gusini_toxic{}}
    if (TargetID = "zibra_zubra_zibralini"):
        return option{MythicItems.zibra_zubra_zibralini{}}
    if (TargetID = "zibra_zubra_zibralini_gold"):
        return option{MythicItems.zibra_zubra_zibralini_gold{}}
    if (TargetID = "zibra_zubra_zibralini_diamond"):
        return option{MythicItems.zibra_zubra_zibralini_diamond{}}
    if (TargetID = "zibra_zubra_zibralini_galaxy"):
        return option{MythicItems.zibra_zubra_zibralini_galaxy{}}
    if (TargetID = "zibra_zubra_zibralini_lava"):
        return option{MythicItems.zibra_zubra_zibralini_lava{}}
    if (TargetID = "zibra_zubra_zibralini_rainbow"):
        return option{MythicItems.zibra_zubra_zibralini_rainbow{}}
    if (TargetID = "zibra_zubra_zibralini_toxic"):
        return option{MythicItems.zibra_zubra_zibralini_toxic{}}
    if (TargetID = "cavallo_virtuoso"):
        return option{MythicItems.cavallo_virtuoso{}}
    if (TargetID = "cavallo_virtuoso_gold"):
        return option{MythicItems.cavallo_virtuoso_gold{}}
    if (TargetID = "cavallo_virtuoso_diamond"):
        return option{MythicItems.cavallo_virtuoso_diamond{}}
    if (TargetID = "cavallo_virtuoso_galaxy"):
        return option{MythicItems.cavallo_virtuoso_galaxy{}}
    if (TargetID = "cavallo_virtuoso_lava"):
        return option{MythicItems.cavallo_virtuoso_lava{}}
    if (TargetID = "cavallo_virtuoso_rainbow"):
        return option{MythicItems.cavallo_virtuoso_rainbow{}}
    if (TargetID = "cavallo_virtuoso_toxic"):
        return option{MythicItems.cavallo_virtuoso_toxic{}}
    if (TargetID = "gorillo_watermelondrillo"):
        return option{MythicItems.gorillo_watermelondrillo{}}
    if (TargetID = "gorillo_watermelondrillo_gold"):
        return option{MythicItems.gorillo_watermelondrillo_gold{}}
    if (TargetID = "gorillo_watermelondrillo_diamond"):
        return option{MythicItems.gorillo_watermelondrillo_diamond{}}
    if (TargetID = "gorillo_watermelondrillo_galaxy"):
        return option{MythicItems.gorillo_watermelondrillo_galaxy{}}
    if (TargetID = "gorillo_watermelondrillo_lava"):
        return option{MythicItems.gorillo_watermelondrillo_lava{}}
    if (TargetID = "gorillo_watermelondrillo_rainbow"):
        return option{MythicItems.gorillo_watermelondrillo_rainbow{}}
    if (TargetID = "gorillo_watermelondrillo_toxic"):
        return option{MythicItems.gorillo_watermelondrillo_toxic{}}
    if (TargetID = "ganganzelli_trulala"):
        return option{MythicItems.ganganzelli_trulala{}}
    if (TargetID = "ganganzelli_trulala_gold"):
        return option{MythicItems.ganganzelli_trulala_gold{}}
    if (TargetID = "ganganzelli_trulala_diamond"):
        return option{MythicItems.ganganzelli_trulala_diamond{}}
    if (TargetID = "ganganzelli_trulala_galaxy"):
        return option{MythicItems.ganganzelli_trulala_galaxy{}}
    if (TargetID = "ganganzelli_trulala_lava"):
        return option{MythicItems.ganganzelli_trulala_lava{}}
    if (TargetID = "ganganzelli_trulala_rainbow"):
        return option{MythicItems.ganganzelli_trulala_rainbow{}}
    if (TargetID = "ganganzelli_trulala_toxic"):
        return option{MythicItems.ganganzelli_trulala_toxic{}}
    if (TargetID = "tob_tobi_tobi"):
        return option{MythicItems.tob_tobi_tobi{}}
    if (TargetID = "tob_tobi_tobi_gold"):
        return option{MythicItems.tob_tobi_tobi_gold{}}
    if (TargetID = "tob_tobi_tobi_diamond"):
        return option{MythicItems.tob_tobi_tobi_diamond{}}
    if (TargetID = "tob_tobi_tobi_galaxy"):
        return option{MythicItems.tob_tobi_tobi_galaxy{}}
    if (TargetID = "tob_tobi_tobi_lava"):
        return option{MythicItems.tob_tobi_tobi_lava{}}
    if (TargetID = "tob_tobi_tobi_rainbow"):
        return option{MythicItems.tob_tobi_tobi_rainbow{}}
    if (TargetID = "tob_tobi_tobi_toxic"):
        return option{MythicItems.tob_tobi_tobi_toxic{}}
    if (TargetID = "te_te_te_sahur"):
        return option{MythicItems.te_te_te_sahur{}}
    if (TargetID = "te_te_te_sahur_gold"):
        return option{MythicItems.te_te_te_sahur_gold{}}
    if (TargetID = "te_te_te_sahur_diamond"):
        return option{MythicItems.te_te_te_sahur_diamond{}}
    if (TargetID = "te_te_te_sahur_galaxy"):
        return option{MythicItems.te_te_te_sahur_galaxy{}}
    if (TargetID = "te_te_te_sahur_lava"):
        return option{MythicItems.te_te_te_sahur_lava{}}
    if (TargetID = "te_te_te_sahur_rainbow"):
        return option{MythicItems.te_te_te_sahur_rainbow{}}
    if (TargetID = "te_te_te_sahur_toxic"):
        return option{MythicItems.te_te_te_sahur_toxic{}}#>
    if (TargetID = "cocofanto_elefanto"):
        return option{GodItems.cocofanto_elefanto{}}
    if (TargetID = "cocofanto_elefanto_gold"):
        return option{GodItems.cocofanto_elefanto_gold{}}
    if (TargetID = "cocofanto_elefanto_diamond"):
        return option{GodItems.cocofanto_elefanto_diamond{}}
    if (TargetID = "cocofanto_elefanto_galaxy"):
        return option{GodItems.cocofanto_elefanto_galaxy{}}
    if (TargetID = "cocofanto_elefanto_lava"):
        return option{GodItems.cocofanto_elefanto_lava{}}
    if (TargetID = "cocofanto_elefanto_rainbow"):
        return option{GodItems.cocofanto_elefanto_rainbow{}}
    if (TargetID = "cocofanto_elefanto_toxic"):
        return option{GodItems.cocofanto_elefanto_toxic{}}
    if (TargetID = "girafa_celestre"):
        return option{GodItems.girafa_celestre{}}
    if (TargetID = "girafa_celestre_gold"):
        return option{GodItems.girafa_celestre_gold{}}
    if (TargetID = "girafa_celestre_diamond"):
        return option{GodItems.girafa_celestre_diamond{}}
    if (TargetID = "girafa_celestre_galaxy"):
        return option{GodItems.girafa_celestre_galaxy{}}
    if (TargetID = "girafa_celestre_lava"):
        return option{GodItems.girafa_celestre_lava{}}
    if (TargetID = "girafa_celestre_rainbow"):
        return option{GodItems.girafa_celestre_rainbow{}}
    if (TargetID = "girafa_celestre_toxic"):
        return option{GodItems.girafa_celestre_toxic{}}
    if (TargetID = "matteo"):
        return option{GodItems.matteo{}}
    if (TargetID = "matteo_gold"):
        return option{GodItems.matteo_gold{}}
    if (TargetID = "matteo_diamond"):
        return option{GodItems.matteo_diamond{}}
    if (TargetID = "matteo_galaxy"):
        return option{GodItems.matteo_galaxy{}}
    if (TargetID = "matteo_lava"):
        return option{GodItems.matteo_lava{}}
    if (TargetID = "matteo_rainbow"):
        return option{GodItems.matteo_rainbow{}}
    if (TargetID = "matteo_toxic"):
        return option{GodItems.matteo_toxic{}}
    if (TargetID = "tralalero_tralala"):
        return option{GodItems.tralalero_tralala{}}
    if (TargetID = "tralalero_tralala_gold"):
        return option{GodItems.tralalero_tralala_gold{}}
    if (TargetID = "tralalero_tralala_diamond"):
        return option{GodItems.tralalero_tralala_diamond{}}
    if (TargetID = "tralalero_tralala_galaxy"):
        return option{GodItems.tralalero_tralala_galaxy{}}
    if (TargetID = "tralalero_tralala_lava"):
        return option{GodItems.tralalero_tralala_lava{}}
    if (TargetID = "tralalero_tralala_rainbow"):
        return option{GodItems.tralalero_tralala_rainbow{}}
    if (TargetID = "tralalero_tralala_toxic"):
        return option{GodItems.tralalero_tralala_toxic{}}
    if (TargetID = "los_crocodillitos"):
        return option{GodItems.los_crocodillitos{}}
    if (TargetID = "los_crocodillitos_gold"):
        return option{GodItems.los_crocodillitos_gold{}}
    if (TargetID = "los_crocodillitos_diamond"):
        return option{GodItems.los_crocodillitos_diamond{}}
    if (TargetID = "los_crocodillitos_galaxy"):
        return option{GodItems.los_crocodillitos_galaxy{}}
    if (TargetID = "los_crocodillitos_lava"):
        return option{GodItems.los_crocodillitos_lava{}}
    if (TargetID = "los_crocodillitos_rainbow"):
        return option{GodItems.los_crocodillitos_rainbow{}}
    if (TargetID = "los_crocodillitos_toxic"):
        return option{GodItems.los_crocodillitos_toxic{}}
    if (TargetID = "od_din_din_dun"):
        return option{GodItems.od_din_din_dun{}}
    if (TargetID = "od_din_din_dun_gold"):
        return option{GodItems.od_din_din_dun_gold{}}
    if (TargetID = "od_din_din_dun_diamond"):
        return option{GodItems.od_din_din_dun_diamond{}}
    if (TargetID = "od_din_din_dun_galaxy"):
        return option{GodItems.od_din_din_dun_galaxy{}}
    if (TargetID = "od_din_din_dun_lava"):
        return option{GodItems.od_din_din_dun_lava{}}
    if (TargetID = "od_din_din_dun_rainbow"):
        return option{GodItems.od_din_din_dun_rainbow{}}
    if (TargetID = "od_din_din_dun_toxic"):
        return option{GodItems.od_din_din_dun_toxic{}}
    if (TargetID = "alessio"):
        return option{GodItems.alessio{}}
    if (TargetID = "alessio_gold"):
        return option{GodItems.alessio_gold{}}
    if (TargetID = "alessio_diamond"):
        return option{GodItems.alessio_diamond{}}
    if (TargetID = "alessio_galaxy"):
        return option{GodItems.alessio_galaxy{}}
    if (TargetID = "alessio_lava"):
        return option{GodItems.alessio_lava{}}
    if (TargetID = "alessio_rainbow"):
        return option{GodItems.alessio_rainbow{}}
    if (TargetID = "alessio_toxic"):
        return option{GodItems.alessio_toxic{}}
    if (TargetID = "espresso_signora"):
        return option{GodItems.espresso_signora{}}
    if (TargetID = "espresso_signora_gold"):
        return option{GodItems.espresso_signora_gold{}}
    if (TargetID = "espresso_signora_diamond"):
        return option{GodItems.espresso_signora_diamond{}}
    if (TargetID = "espresso_signora_galaxy"):
        return option{GodItems.espresso_signora_galaxy{}}
    if (TargetID = "espresso_signora_lava"):
        return option{GodItems.espresso_signora_lava{}}
    if (TargetID = "espresso_signora_rainbow"):
        return option{GodItems.espresso_signora_rainbow{}}
    if (TargetID = "espresso_signora_toxic"):
        return option{GodItems.espresso_signora_toxic{}}
    if (TargetID = "orcalero_orcala"):
        return option{GodItems.orcalero_orcala{}}
    if (TargetID = "orcalero_orcala_gold"):
        return option{GodItems.orcalero_orcala_gold{}}
    if (TargetID = "orcalero_orcala_diamond"):
        return option{GodItems.orcalero_orcala_diamond{}}
    if (TargetID = "orcalero_orcala_galaxy"):
        return option{GodItems.orcalero_orcala_galaxy{}}
    if (TargetID = "orcalero_orcala_lava"):
        return option{GodItems.orcalero_orcala_lava{}}
    if (TargetID = "orcalero_orcala_rainbow"):
        return option{GodItems.orcalero_orcala_rainbow{}}
    if (TargetID = "orcalero_orcala_toxic"):
        return option{GodItems.orcalero_orcala_toxic{}}
    if (TargetID = "bulbito_traktorito"):
        return option{GodItems.bulbito_traktorito{}}
    if (TargetID = "bulbito_traktorito_gold"):
        return option{GodItems.bulbito_traktorito_gold{}}
    if (TargetID = "bulbito_traktorito_diamond"):
        return option{GodItems.bulbito_traktorito_diamond{}}
    if (TargetID = "bulbito_traktorito_galaxy"):
        return option{GodItems.bulbito_traktorito_galaxy{}}
    if (TargetID = "bulbito_traktorito_lava"):
        return option{GodItems.bulbito_traktorito_lava{}}
    if (TargetID = "bulbito_traktorito_rainbow"):
        return option{GodItems.bulbito_traktorito_rainbow{}}
    if (TargetID = "bulbito_traktorito_toxic"):
        return option{GodItems.bulbito_traktorito_toxic{}}
    if (TargetID = "ballerino_lololo"):
        return option{GodItems.ballerino_lololo{}}
    if (TargetID = "ballerino_lololo_gold"):
        return option{GodItems.ballerino_lololo_gold{}}
    if (TargetID = "ballerino_lololo_diamond"):
        return option{GodItems.ballerino_lololo_diamond{}}
    if (TargetID = "ballerino_lololo_galaxy"):
        return option{GodItems.ballerino_lololo_galaxy{}}
    if (TargetID = "ballerino_lololo_lava"):
        return option{GodItems.ballerino_lololo_lava{}}
    if (TargetID = "ballerino_lololo_rainbow"):
        return option{GodItems.ballerino_lololo_rainbow{}}
    if (TargetID = "ballerino_lololo_toxic"):
        return option{GodItems.ballerino_lololo_toxic{}}
    if (TargetID = "brr_es_teh_patipum"):
        return option{GodItems.brr_es_teh_patipum{}}
    if (TargetID = "brr_es_teh_patipum_gold"):
        return option{GodItems.brr_es_teh_patipum_gold{}}
    if (TargetID = "brr_es_teh_patipum_diamond"):
        return option{GodItems.brr_es_teh_patipum_diamond{}}
    if (TargetID = "brr_es_teh_patipum_galaxy"):
        return option{GodItems.brr_es_teh_patipum_galaxy{}}
    if (TargetID = "brr_es_teh_patipum_lava"):
        return option{GodItems.brr_es_teh_patipum_lava{}}
    if (TargetID = "brr_es_teh_patipum_rainbow"):
        return option{GodItems.brr_es_teh_patipum_rainbow{}}
    if (TargetID = "brr_es_teh_patipum_toxic"):
        return option{GodItems.brr_es_teh_patipum_toxic{}}
    if (TargetID = "piccione_macchina"):
        return option{GodItems.piccione_macchina{}}
    if (TargetID = "piccione_macchina_gold"):
        return option{GodItems.piccione_macchina_gold{}}
    if (TargetID = "piccione_macchina_diamond"):
        return option{GodItems.piccione_macchina_diamond{}}
    if (TargetID = "piccione_macchina_galaxy"):
        return option{GodItems.piccione_macchina_galaxy{}}
    if (TargetID = "piccione_macchina_lava"):
        return option{GodItems.piccione_macchina_lava{}}
    if (TargetID = "piccione_macchina_rainbow"):
        return option{GodItems.piccione_macchina_rainbow{}}
    if (TargetID = "piccione_macchina_toxic"):
        return option{GodItems.piccione_macchina_toxic{}}
    if (TargetID = "mastodontico_telepiedone"):
        return option{GodItems.mastodontico_telepiedone{}}
    if (TargetID = "mastodontico_telepiedone_gold"):
        return option{GodItems.mastodontico_telepiedone_gold{}}
    if (TargetID = "mastodontico_telepiedone_diamond"):
        return option{GodItems.mastodontico_telepiedone_diamond{}}
    if (TargetID = "mastodontico_telepiedone_galaxy"):
        return option{GodItems.mastodontico_telepiedone_galaxy{}}
    if (TargetID = "mastodontico_telepiedone_lava"):
        return option{GodItems.mastodontico_telepiedone_lava{}}
    if (TargetID = "mastodontico_telepiedone_rainbow"):
        return option{GodItems.mastodontico_telepiedone_rainbow{}}
    if (TargetID = "mastodontico_telepiedone_toxic"):
        return option{GodItems.mastodontico_telepiedone_toxic{}}
    if (TargetID = "pakrahmat"):
        return option{GodItems.pakrahmat{}}
    if (TargetID = "pakrahmat_gold"):
        return option{GodItems.pakrahmat_gold{}}
    if (TargetID = "pakrahmat_diamond"):
        return option{GodItems.pakrahmat_diamond{}}
    if (TargetID = "pakrahmat_galaxy"):
        return option{GodItems.pakrahmat_galaxy{}}
    if (TargetID = "pakrahmat_lava"):
        return option{GodItems.pakrahmat_lava{}}
    if (TargetID = "pakrahmat_rainbow"):
        return option{GodItems.pakrahmat_rainbow{}}
    if (TargetID = "pakrahmat_toxic"):
        return option{GodItems.pakrahmat_toxic{}}
    if (TargetID = "garama"):
        return option{GodItems.garama{}}
    if (TargetID = "garama_gold"):
        return option{GodItems.garama_gold{}}
    if (TargetID = "garama_diamond"):
        return option{GodItems.garama_diamond{}}
    if (TargetID = "garama_galaxy"):
        return option{GodItems.garama_galaxy{}}
    if (TargetID = "garama_lava"):
        return option{GodItems.garama_lava{}}
    if (TargetID = "garama_rainbow"):
        return option{GodItems.garama_rainbow{}}
    if (TargetID = "garama_toxic"):
        return option{GodItems.garama_toxic{}}
    if (TargetID = "gigalitraktos_spidorobos"):
        return option{GodItems.gigalitraktos_spidorobos{}}
    if (TargetID = "gigalitraktos_spidorobos_gold"):
        return option{GodItems.gigalitraktos_spidorobos_gold{}}
    if (TargetID = "gigalitraktos_spidorobos_diamond"):
        return option{GodItems.gigalitraktos_spidorobos_diamond{}}
    if (TargetID = "gigalitraktos_spidorobos_galaxy"):
        return option{GodItems.gigalitraktos_spidorobos_galaxy{}}
    if (TargetID = "gigalitraktos_spidorobos_lava"):
        return option{GodItems.gigalitraktos_spidorobos_lava{}}
    if (TargetID = "gigalitraktos_spidorobos_rainbow"):
        return option{GodItems.gigalitraktos_spidorobos_rainbow{}}
    if (TargetID = "gigalitraktos_spidorobos_toxic"):
        return option{GodItems.gigalitraktos_spidorobos_toxic{}}
    if (TargetID = "il_sacro_cabrospag"):
        return option{GodItems.il_sacro_cabrospag{}}
    if (TargetID = "il_sacro_cabrospag_gold"):
        return option{GodItems.il_sacro_cabrospag_gold{}}
    if (TargetID = "il_sacro_cabrospag_diamond"):
        return option{GodItems.il_sacro_cabrospag_diamond{}}
    if (TargetID = "il_sacro_cabrospag_galaxy"):
        return option{GodItems.il_sacro_cabrospag_galaxy{}}
    if (TargetID = "il_sacro_cabrospag_lava"):
        return option{GodItems.il_sacro_cabrospag_lava{}}
    if (TargetID = "il_sacro_cabrospag_rainbow"):
        return option{GodItems.il_sacro_cabrospag_rainbow{}}
    if (TargetID = "il_sacro_cabrospag_toxic"):
        return option{GodItems.il_sacro_cabrospag_toxic{}}
    <#if (TargetID = "jack_ob_sahur"):
        return option{SecretItems.job_job_job_sahur{}}
    if (TargetID = "jack_ob_sahur_gold"):
        return option{SecretItems.job_job_job_sahur_gold{}}
    if (TargetID = "jack_ob_sahur_diamond"):
        return option{SecretItems.job_job_job_sahur_diamond{}}
    if (TargetID = "jack_ob_sahur_galaxy"):
        return option{SecretItems.job_job_job_sahur_galaxy{}}
    if (TargetID = "jack_ob_sahur_lava"):
        return option{SecretItems.job_job_job_sahur_lava{}}
    if (TargetID = "jack_ob_sahur_rainbow"):
        return option{SecretItems.job_job_job_sahur_rainbow{}}
    if (TargetID = "jack_ob_sahur_toxic"):
        return option{SecretItems.job_job_job_sahur_toxic{}}
    if (TargetID = "tung_tung_sahur"):
        return option{SecretItems.tung_tung_sahur{}}
    if (TargetID = "tung_tung_sahur_gold"):
        return option{SecretItems.tung_tung_sahur_gold{}}
    if (TargetID = "tung_tung_sahur_diamond"):
        return option{SecretItems.tung_tung_sahur_diamond{}}
    if (TargetID = "tung_tung_sahur_galaxy"):
        return option{SecretItems.tung_tung_sahur_galaxy{}}
    if (TargetID = "tung_tung_sahur_lava"):
        return option{SecretItems.tung_tung_sahur_lava{}}
    if (TargetID = "tung_tung_sahur_rainbow"):
        return option{SecretItems.tung_tung_sahur_rainbow{}}
    if (TargetID = "tung_tung_sahur_toxic"):
        return option{SecretItems.tung_tung_sahur_toxic{}}
    if (TargetID = "pot_hotspot"):
        return option{SecretItems.pot_hotspot{}}
    if (TargetID = "pot_hotspot_gold"):
        return option{SecretItems.pot_hotspot_gold{}}
    if (TargetID = "pot_hotspot_diamond"):
        return option{SecretItems.pot_hotspot_diamond{}}
    if (TargetID = "pot_hotspot_galaxy"):
        return option{SecretItems.pot_hotspot_galaxy{}}
    if (TargetID = "pot_hotspot_lava"):
        return option{SecretItems.pot_hotspot_lava{}}
    if (TargetID = "pot_hotspot_rainbow"):
        return option{SecretItems.pot_hotspot_rainbow{}}
    if (TargetID = "pot_hotspot_toxic"):
        return option{SecretItems.pot_hotspot_toxic{}}
    if (TargetID = "chicleteira_bicicleteira"):
        return option{SecretItems.chicleteira_bicicleteira{}}
    if (TargetID = "chicleteira_bicicleteira_gold"):
        return option{SecretItems.chicleteira_bicicleteira_gold{}}
    if (TargetID = "chicleteira_bicicleteira_diamond"):
        return option{SecretItems.chicleteira_bicicleteira_diamond{}}
    if (TargetID = "chicleteira_bicicleteira_galaxy"):
        return option{SecretItems.chicleteira_bicicleteira_galaxy{}}
    if (TargetID = "chicleteira_bicicleteira_lava"):
        return option{SecretItems.chicleteira_bicicleteira_lava{}}
    if (TargetID = "chicleteira_bicicleteira_rainbow"):
        return option{SecretItems.chicleteira_bicicleteira_rainbow{}}
    if (TargetID = "chicleteira_bicicleteira_toxic"):
        return option{SecretItems.chicleteira_bicicleteira_toxic{}}
    if (TargetID = "esok_sekolah"):
        return option{SecretItems.esok_sekolah{}}
    if (TargetID = "esok_sekolah_gold"):
        return option{SecretItems.esok_sekolah_gold{}}
    if (TargetID = "esok_sekolah_diamond"):
        return option{SecretItems.esok_sekolah_diamond{}}
    if (TargetID = "esok_sekolah_galaxy"):
        return option{SecretItems.esok_sekolah_galaxy{}}
    if (TargetID = "esok_sekolah_lava"):
        return option{SecretItems.esok_sekolah_lava{}}
    if (TargetID = "esok_sekolah_rainbow"):
        return option{SecretItems.esok_sekolah_rainbow{}}
    if (TargetID = "esok_sekolah_toxic"):
        return option{SecretItems.esok_sekolah_toxic{}}
    if (TargetID = "ketupat_kepat"):
        return option{SecretItems.ketupat_kepat{}}
    if (TargetID = "ketupat_kepat_gold"):
        return option{SecretItems.ketupat_kepat_gold{}}
    if (TargetID = "ketupat_kepat_diamond"):
        return option{SecretItems.ketupat_kepat_diamond{}}
    if (TargetID = "ketupat_kepat_galaxy"):
        return option{SecretItems.ketupat_kepat_galaxy{}}
    if (TargetID = "ketupat_kepat_lava"):
        return option{SecretItems.ketupat_kepat_lava{}}
    if (TargetID = "ketupat_kepat_rainbow"):
        return option{SecretItems.ketupat_kepat_rainbow{}}
    if (TargetID = "ketupat_kepat_toxic"):
        return option{SecretItems.ketupat_kepat_toxic{}}
    if (TargetID = "ketchuru_musturu"):
        return option{SecretItems.ketchuru_musturu{}}
    if (TargetID = "ketchuru_musturu_gold"):
        return option{SecretItems.ketchuru_musturu_gold{}}
    if (TargetID = "ketchuru_musturu_diamond"):
        return option{SecretItems.ketchuru_musturu_diamond{}}
    if (TargetID = "ketchuru_musturu_galaxy"):
        return option{SecretItems.ketchuru_musturu_galaxy{}}
    if (TargetID = "ketchuru_musturu_lava"):
        return option{SecretItems.ketchuru_musturu_lava{}}
    if (TargetID = "ketchuru_musturu_rainbow"):
        return option{SecretItems.ketchuru_musturu_rainbow{}}
    if (TargetID = "ketchuru_musturu_toxic"):
        return option{SecretItems.ketchuru_musturu_toxic{}}
    if (TargetID = "dragon_cannelloni"):
        return option{SecretItems.dragon_cannelloni{}}
    if (TargetID = "dragon_cannelloni_gold"):
        return option{SecretItems.dragon_cannelloni_gold{}}
    if (TargetID = "dragon_cannelloni_diamond"):
        return option{SecretItems.dragon_cannelloni_diamond{}}
    if (TargetID = "dragon_cannelloni_galaxy"):
        return option{SecretItems.dragon_cannelloni_galaxy{}}
    if (TargetID = "dragon_cannelloni_lava"):
        return option{SecretItems.dragon_cannelloni_lava{}}
    if (TargetID = "dragon_cannelloni_rainbow"):
        return option{SecretItems.dragon_cannelloni_rainbow{}}
    if (TargetID = "dragon_cannelloni_toxic"):
        return option{SecretItems.dragon_cannelloni_toxic{}}
    if (TargetID = "la_grande"):
        return option{SecretItems.la_grande{}}
    if (TargetID = "la_grande_gold"):
        return option{SecretItems.la_grande_gold{}}
    if (TargetID = "la_grande_diamond"):
        return option{SecretItems.la_grande_diamond{}}
    if (TargetID = "la_grande_galaxy"):
        return option{SecretItems.la_grande_galaxy{}}
    if (TargetID = "la_grande_lava"):
        return option{SecretItems.la_grande_lava{}}
    if (TargetID = "la_grande_rainbow"):
        return option{SecretItems.la_grande_rainbow{}}
    if (TargetID = "la_grande_toxic"):
        return option{SecretItems.la_grande_toxic{}}
    if (TargetID = "la_vaca"):
        return option{SecretItems.la_vaca{}}
    if (TargetID = "la_vaca_gold"):
        return option{SecretItems.la_vaca_gold{}}
    if (TargetID = "la_vaca_diamond"):
        return option{SecretItems.la_vaca_diamond{}}
    if (TargetID = "la_vaca_galaxy"):
        return option{SecretItems.la_vaca_galaxy{}}
    if (TargetID = "la_vaca_lava"):
        return option{SecretItems.la_vaca_lava{}}
    if (TargetID = "la_vaca_rainbow"):
        return option{SecretItems.la_vaca_rainbow{}}
    if (TargetID = "la_vaca_toxic"):
        return option{SecretItems.la_vaca_toxic{}}
    if (TargetID = "los_job_jobsitos"):
        return option{SecretItems.los_job_jobsitos{}}
    if (TargetID = "los_job_jobsitos_gold"):
        return option{SecretItems.los_job_jobsitos_gold{}}
    if (TargetID = "los_job_jobsitos_diamond"):
        return option{SecretItems.los_job_jobsitos_diamond{}}
    if (TargetID = "los_job_jobsitos_galaxy"):
        return option{SecretItems.los_job_jobsitos_galaxy{}}
    if (TargetID = "los_job_jobsitos_lava"):
        return option{SecretItems.los_job_jobsitos_lava{}}
    if (TargetID = "los_job_jobsitos_rainbow"):
        return option{SecretItems.los_job_jobsitos_rainbow{}}
    if (TargetID = "los_job_jobsitos_toxic"):
        return option{SecretItems.los_job_jobsitos_toxic{}}
    if (TargetID = "los_lirilitos"):
        return option{SecretItems.los_lirilitos{}}
    if (TargetID = "los_lirilitos_gold"):
        return option{SecretItems.los_lirilitos_gold{}}
    if (TargetID = "los_lirilitos_diamond"):
        return option{SecretItems.los_lirilitos_diamond{}}
    if (TargetID = "los_lirilitos_galaxy"):
        return option{SecretItems.los_lirilitos_galaxy{}}
    if (TargetID = "los_lirilitos_lava"):
        return option{SecretItems.los_lirilitos_lava{}}
    if (TargetID = "los_lirilitos_rainbow"):
        return option{SecretItems.los_lirilitos_rainbow{}}
    if (TargetID = "los_lirilitos_toxic"):
        return option{SecretItems.los_lirilitos_toxic{}}
    if (TargetID = "los_orcaleritos"):
        return option{SecretItems.los_orcaleritos{}}
    if (TargetID = "los_orcaleritos_gold"):
        return option{SecretItems.los_orcaleritos_gold{}}
    if (TargetID = "los_orcaleritos_diamond"):
        return option{SecretItems.los_orcaleritos_diamond{}}
    if (TargetID = "los_orcaleritos_galaxy"):
        return option{SecretItems.los_orcaleritos_galaxy{}}
    if (TargetID = "los_orcaleritos_lava"):
        return option{SecretItems.los_orcaleritos_lava{}}
    if (TargetID = "los_orcaleritos_rainbow"):
        return option{SecretItems.los_orcaleritos_rainbow{}}
    if (TargetID = "los_orcaleritos_toxic"):
        return option{SecretItems.los_orcaleritos_toxic{}}
    if (TargetID = "los_spijuniritos"):
        return option{SecretItems.los_spijuniritos{}}
    if (TargetID = "los_spijuniritos_gold"):
        return option{SecretItems.los_spijuniritos_gold{}}
    if (TargetID = "los_spijuniritos_diamond"):
        return option{SecretItems.los_spijuniritos_diamond{}}
    if (TargetID = "los_spijuniritos_galaxy"):
        return option{SecretItems.los_spijuniritos_galaxy{}}
    if (TargetID = "los_spijuniritos_lava"):
        return option{SecretItems.los_spijuniritos_lava{}}
    if (TargetID = "los_spijuniritos_rainbow"):
        return option{SecretItems.los_spijuniritos_rainbow{}}
    if (TargetID = "los_spijuniritos_toxic"):
        return option{SecretItems.los_spijuniritos_toxic{}}
    if (TargetID = "los_tralaleritas"):
        return option{SecretItems.los_tralaleritas{}}
    if (TargetID = "los_tralaleritas_gold"):
        return option{SecretItems.los_tralaleritas_gold{}}
    if (TargetID = "los_tralaleritas_diamond"):
        return option{SecretItems.los_tralaleritas_diamond{}}
    if (TargetID = "los_tralaleritas_galaxy"):
        return option{SecretItems.los_tralaleritas_galaxy{}}
    if (TargetID = "los_tralaleritas_lava"):
        return option{SecretItems.los_tralaleritas_lava{}}
    if (TargetID = "los_tralaleritas_rainbow"):
        return option{SecretItems.los_tralaleritas_rainbow{}}
    if (TargetID = "los_tralaleritas_toxic"):
        return option{SecretItems.los_tralaleritas_toxic{}}
    if (TargetID = "los_tung_tung_citos"):
        return option{SecretItems.los_tung_tung_citos{}}
    if (TargetID = "los_tung_tung_citos_gold"):
        return option{SecretItems.los_tung_tung_citos_gold{}}
    if (TargetID = "los_tung_tung_citos_diamond"):
        return option{SecretItems.los_tung_tung_citos_diamond{}}
    if (TargetID = "los_tung_tung_citos_galaxy"):
        return option{SecretItems.los_tung_tung_citos_galaxy{}}
    if (TargetID = "los_tung_tung_citos_lava"):
        return option{SecretItems.los_tung_tung_citos_lava{}}
    if (TargetID = "los_tung_tung_citos_rainbow"):
        return option{SecretItems.los_tung_tung_citos_rainbow{}}
    if (TargetID = "los_tung_tung_citos_toxic"):
        return option{SecretItems.los_tung_tung_citos_toxic{}}
    if (TargetID = "los_vaquitas_saturnitas"):
        return option{SecretItems.los_vaquitas_saturnitas{}}
    if (TargetID = "los_vaquitas_saturnitas_gold"):
        return option{SecretItems.los_vaquitas_saturnitas_gold{}}
    if (TargetID = "los_vaquitas_saturnitas_diamond"):
        return option{SecretItems.los_vaquitas_saturnitas_diamond{}}
    if (TargetID = "los_vaquitas_saturnitas_galaxy"):
        return option{SecretItems.los_vaquitas_saturnitas_galaxy{}}
    if (TargetID = "los_vaquitas_saturnitas_lava"):
        return option{SecretItems.los_vaquitas_saturnitas_lava{}}
    if (TargetID = "los_vaquitas_saturnitas_rainbow"):
        return option{SecretItems.los_vaquitas_saturnitas_rainbow{}}
    if (TargetID = "los_vaquitas_saturnitas_toxic"):
        return option{SecretItems.los_vaquitas_saturnitas_toxic{}}
    if (TargetID = "to_to_to_sahur"):
        return option{SecretItems.to_to_to_sahur{}}
    if (TargetID = "to_to_to_sahur_gold"):
        return option{SecretItems.to_to_to_sahur_gold{}}
    if (TargetID = "to_to_to_sahur_diamond"):
        return option{SecretItems.to_to_to_sahur_diamond{}}
    if (TargetID = "to_to_to_sahur_galaxy"):
        return option{SecretItems.to_to_to_sahur_galaxy{}}
    if (TargetID = "to_to_to_sahur_lava"):
        return option{SecretItems.to_to_to_sahur_lava{}}
    if (TargetID = "to_to_to_sahur_rainbow"):
        return option{SecretItems.to_to_to_sahur_rainbow{}}
    if (TargetID = "to_to_to_sahur_toxic"):
        return option{SecretItems.to_to_to_sahur_toxic{}}
    if (TargetID = "karkerkar_kurkur"):
        return option{SecretItems.karkerkar_kurkur{}}
    if (TargetID = "karkerkar_kurkur_gold"):
        return option{SecretItems.karkerkar_kurkur_gold{}}
    if (TargetID = "karkerkar_kurkur_diamond"):
        return option{SecretItems.karkerkar_kurkur_diamond{}}
    if (TargetID = "karkerkar_kurkur_galaxy"):
        return option{SecretItems.karkerkar_kurkur_galaxy{}}
    if (TargetID = "karkerkar_kurkur_lava"):
        return option{SecretItems.karkerkar_kurkur_lava{}}
    if (TargetID = "karkerkar_kurkur_rainbow"):
        return option{SecretItems.karkerkar_kurkur_rainbow{}}
    if (TargetID = "karkerkar_kurkur_toxic"):
        return option{SecretItems.karkerkar_kurkur_toxic{}}
    if (TargetID = "torrtuginni_dragon"):
        return option{SecretItems.torrtuginni_dragon{}}
    if (TargetID = "torrtuginni_dragon_gold"):
        return option{SecretItems.torrtuginni_dragon_gold{}}
    if (TargetID = "torrtuginni_dragon_diamond"):
        return option{SecretItems.torrtuginni_dragon_diamond{}}
    if (TargetID = "torrtuginni_dragon_galaxy"):
        return option{SecretItems.torrtuginni_dragon_galaxy{}}
    if (TargetID = "torrtuginni_dragon_lava"):
        return option{SecretItems.torrtuginni_dragon_lava{}}
    if (TargetID = "torrtuginni_dragon_rainbow"):
        return option{SecretItems.torrtuginni_dragon_rainbow{}}
    if (TargetID = "torrtuginni_dragon_toxic"):
        return option{SecretItems.torrtuginni_dragon_toxic{}}
    if (TargetID = "trenostruzzo_turbo"):
        return option{SecretItems.trenostruzzo_turbo{}}
    if (TargetID = "trenostruzzo_turbo_gold"):
        return option{SecretItems.trenostruzzo_turbo_gold{}}
    if (TargetID = "trenostruzzo_turbo_diamond"):
        return option{SecretItems.trenostruzzo_turbo_diamond{}}
    if (TargetID = "trenostruzzo_turbo_galaxy"):
        return option{SecretItems.trenostruzzo_turbo_galaxy{}}
    if (TargetID = "trenostruzzo_turbo_lava"):
        return option{SecretItems.trenostruzzo_turbo_lava{}}
    if (TargetID = "trenostruzzo_turbo_rainbow"):
        return option{SecretItems.trenostruzzo_turbo_rainbow{}}
    if (TargetID = "trenostruzzo_turbo_toxic"):
        return option{SecretItems.trenostruzzo_turbo_toxic{}}#>

    # Validation Fallback
    # Print("BrainrotToEntity: Unknown ID '{TargetID}' (Original: {BrainrotID})")
    
    # FALLBACK: If mutation variant fails, try base!
    if (TargetID <> BrainrotID):
        # Print("BrainrotToEntity: Attempting fallback to Base ID '{BrainrotID}'...")
        return BrainrotToEntity(BrainrotID)

    return false

# --- INFOS PREFAB ---
PF_InfosEntity<public> := Entities.PF_InfosEntity
