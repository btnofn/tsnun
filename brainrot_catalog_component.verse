using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /Verse.org/SceneGraph }

# This component replaces the functionality of brainrot_catalog_device
# It should be attached to the Game Manager entity (PF_GameManager)

brainrot_catalog_component<public> := class<final_super>(component):

    @editable
    Catalog : []brainrot_type = array{
        # --- LUCKY BLOCKS ---
        brainrot_type{ID:="lucky_67", Name:="_67 Lucky Box", Rarity:=brainrot_rarity.Common, Cost:=150, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_sm", Name:="SM Lucky Box", Rarity:=brainrot_rarity.Common, Cost:=250, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_taco", Name:="Taco Lucky Box", Rarity:=brainrot_rarity.Rare, Cost:=1500, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_los_tres", Name:="Los Tres Lucky Box", Rarity:=brainrot_rarity.Rare, Cost:=5000, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_og", Name:="OG Swaggy Lucky Box", Rarity:=brainrot_rarity.Epic, Cost:=15000, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_legendary", Name:="Legendary Lucky Box", Rarity:=brainrot_rarity.Legendary, Cost:=50000, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_royal", Name:="Royal Lucky Box", Rarity:=brainrot_rarity.Mythic, Cost:=250000, BaseIncomePerSecond:=0.0},
        brainrot_type{ID:="lucky_black", Name:="Lucky Box Black", Rarity:=brainrot_rarity.God, Cost:=1000000, BaseIncomePerSecond:=0.0},

        # --- COMMON ---
        # brainrot_type{ID:="noobini_pizzanini", Name:="Noobini Pizzanini", Rarity:=brainrot_rarity.Common, Cost:=25, BaseIncomePerSecond:=1.0},
        brainrot_type{ID:="lirili_larilla", Name:="Lirili Larilà", Rarity:=brainrot_rarity.Common, Cost:=250, BaseIncomePerSecond:=3.0},
        brainrot_type{ID:="tim_cheese", Name:="Tim Cheese", Rarity:=brainrot_rarity.Common, Cost:=500, BaseIncomePerSecond:=5.0},
        brainrot_type{ID:="fluriflura", Name:="Fluriflura", Rarity:=brainrot_rarity.Common, Cost:=750, BaseIncomePerSecond:=7.0},
        # brainrot_type{ID:="talpa_di_fero", Name:="Talpa Di Fero", Rarity:=brainrot_rarity.Common, Cost:=1000, BaseIncomePerSecond:=9.0},
        # brainrot_type{ID:="noobini_santanini", Name:="Noobini Santanini", Rarity:=brainrot_rarity.Common, Cost:=1100, BaseIncomePerSecond:=11.0},
        brainrot_type{ID:="svinina_bombardino", Name:="Svinina Bombardino", Rarity:=brainrot_rarity.Common, Cost:=1200, BaseIncomePerSecond:=10.0},
        # brainrot_type{ID:="raccooni_jandelini", Name:="Raccooni Jandelini", Rarity:=brainrot_rarity.Common, Cost:=1300, BaseIncomePerSecond:=12.0},
        brainrot_type{ID:="pipi_kiwi", Name:="Pipi Kiwi", Rarity:=brainrot_rarity.Common, Cost:=1500, BaseIncomePerSecond:=13.0},
        # brainrot_type{ID:="tartaragno", Name:="Tartaragno", Rarity:=brainrot_rarity.Common, Cost:=1500, BaseIncomePerSecond:=13.0},
        # brainrot_type{ID:="pipi_corni", Name:="Pipi Corni", Rarity:=brainrot_rarity.Common, Cost:=1700, BaseIncomePerSecond:=14.0},
        brainrot_type{ID:="bambini_tankini", Name:="Bambini Tankini", Rarity:=brainrot_rarity.Common, Cost:=1800, BaseIncomePerSecond:=15.0},
        brainrot_type{ID:="fishini_bossini", Name:="Fishini Bossini", Rarity:=brainrot_rarity.Common, Cost:=1900, BaseIncomePerSecond:=16.0},

        # --- RARE ---
        brainrot_type{ID:="trippi_troppi", Name:="Trippi Troppi", Rarity:=brainrot_rarity.Rare, Cost:=2000, BaseIncomePerSecond:=15.0},
        brainrot_type{ID:="gangster_footera", Name:="Gangster Footera", Rarity:=brainrot_rarity.Rare, Cost:=4000, BaseIncomePerSecond:=30.0},
        # brainrot_type{ID:="bandito_bobritto", Name:="Bandito Bobritto", Rarity:=brainrot_rarity.Rare, Cost:=4500, BaseIncomePerSecond:=35.0},
        brainrot_type{ID:="boneca_ambalabu", Name:="Boneca Ambalabu", Rarity:=brainrot_rarity.Rare, Cost:=5000, BaseIncomePerSecond:=40.0},
        # brainrot_type{ID:="cacto_hipopotamo", Name:="Cacto Hipopotamo", Rarity:=brainrot_rarity.Rare, Cost:=6500, BaseIncomePerSecond:=50.0},
        brainrot_type{ID:="ta_ta_ta_ta_sahur", Name:="Ta Ta Ta Ta Sahur", Rarity:=brainrot_rarity.Rare, Cost:=7500, BaseIncomePerSecond:=55.0},
        # brainrot_type{ID:="tric_trac_baraboom", Name:="Tric Trac Baraboom", Rarity:=brainrot_rarity.Rare, Cost:=9000, BaseIncomePerSecond:=65.0},
        # brainrot_type{ID:="frogo_elfo", Name:="Frogo Elfo", Rarity:=brainrot_rarity.Rare, Cost:=9200, BaseIncomePerSecond:=67.0},
        brainrot_type{ID:="pipi_avocado", Name:="Pipi Avocado", Rarity:=brainrot_rarity.Rare, Cost:=9500, BaseIncomePerSecond:=70.0},
        # brainrot_type{ID:="pinealotto_fruttarino", Name:="Pinealotto Fruttarino", Rarity:=brainrot_rarity.Rare, Cost:=9700, BaseIncomePerSecond:=75.0},
        brainrot_type{ID:="six_seven", Name:="Six Seven", Rarity:=brainrot_rarity.Rare, Cost:=9800, BaseIncomePerSecond:=75.0},

        # --- EPIC ---
        brainrot_type{ID:="cappuccino_assassino", Name:="Cappuccino Assassino", Rarity:=brainrot_rarity.Epic, Cost:=10000, BaseIncomePerSecond:=75.0},
        # brainrot_type{ID:="bandito_axolito", Name:="Bandito Axolito", Rarity:=brainrot_rarity.Epic, Cost:=12500, BaseIncomePerSecond:=90.0},
        brainrot_type{ID:="brr_brr_patapim", Name:="Brr Brr Patapim", Rarity:=brainrot_rarity.Epic, Cost:=15000, BaseIncomePerSecond:=100.0},
        # brainrot_type{ID:="avocadini_antilopini", Name:="Avocadini Antilopini", Rarity:=brainrot_rarity.Epic, Cost:=17500, BaseIncomePerSecond:=115.0},
        brainrot_type{ID:="trulimero_trulicina", Name:="Trulimero Trulicina", Rarity:=brainrot_rarity.Epic, Cost:=20000, BaseIncomePerSecond:=125.0},
        brainrot_type{ID:="bambini_crostini", Name:="Bambini Crostini", Rarity:=brainrot_rarity.Epic, Cost:=22500, BaseIncomePerSecond:=135.0},
        # brainrot_type{ID:="malame_amarele", Name:="Malame Amarele", Rarity:=brainrot_rarity.Epic, Cost:=23500, BaseIncomePerSecond:=140.0},
        brainrot_type{ID:="bananita_dolphinita", Name:="Bananita Dolphinita", Rarity:=brainrot_rarity.Epic, Cost:=25000, BaseIncomePerSecond:=150.0},
        # brainrot_type{ID:="perochello_lemonchello", Name:="Perochello Lemonchello", Rarity:=brainrot_rarity.Epic, Cost:=27500, BaseIncomePerSecond:=160.0},
        brainrot_type{ID:="brri_bicus_bicus", Name:="Brri Brri Bicus", Rarity:=brainrot_rarity.Epic, Cost:=30000, BaseIncomePerSecond:=175.0},
        # brainrot_type{ID:="avocadini_guffo", Name:="Avocadini Guffo", Rarity:=brainrot_rarity.Epic, Cost:=35000, BaseIncomePerSecond:=225.0},
        # brainrot_type{ID:="ti_ti_ti_sahur", Name:="Ti Ti Ti Sahur", Rarity:=brainrot_rarity.Epic, Cost:=37500, BaseIncomePerSecond:=225.0},
        # brainrot_type{ID:="mangolini_parrocini", Name:="Mangolini Parrocini", Rarity:=brainrot_rarity.Epic, Cost:=38500, BaseIncomePerSecond:=235.0},
        # brainrot_type{ID:="frogato_pirato", Name:="Frogato Pirato", Rarity:=brainrot_rarity.Epic, Cost:=39000, BaseIncomePerSecond:=240.0},
        brainrot_type{ID:="salamino_penguino", Name:="Salamino Penguino", Rarity:=brainrot_rarity.Epic, Cost:=40000, BaseIncomePerSecond:=250.0},
        # brainrot_type{ID:="doi_doi_do", Name:="Doi Doi Do", Rarity:=brainrot_rarity.Epic, Cost:=41000, BaseIncomePerSecond:=260.0},
        # brainrot_type{ID:="penguin_tree", Name:="Penguin Tree", Rarity:=brainrot_rarity.Epic, Cost:=42000, BaseIncomePerSecond:=270.0},
        # brainrot_type{ID:="wombo_rollo", Name:="Wombo Rollo", Rarity:=brainrot_rarity.Epic, Cost:=42500, BaseIncomePerSecond:=275.0},
        # brainrot_type{ID:="penguino_cocosino", Name:="Penguino Cocosino", Rarity:=brainrot_rarity.Epic, Cost:=45000, BaseIncomePerSecond:=300.0},
        # brainrot_type{ID:="mummio_rappitto", Name:="Mummio Rappitto", Rarity:=brainrot_rarity.Epic, Cost:=47500, BaseIncomePerSecond:=325.0},

        # --- LEGENDARY ---
        brainrot_type{ID:="chimpanzini_bananini", Name:="Chimpanzini Bananini", Rarity:=brainrot_rarity.Legendary, Cost:=50000, BaseIncomePerSecond:=300.0},
        brainrot_type{ID:="tirilikalika_tirilikalako", Name:="Tirilikalika Tirilikalako", Rarity:=brainrot_rarity.Legendary, Cost:=75000, BaseIncomePerSecond:=450.0},
        brainrot_type{ID:="ballerina_cappuccina", Name:="Ballerina Cappuccina", Rarity:=brainrot_rarity.Legendary, Cost:=100000, BaseIncomePerSecond:=500.0},
        brainrot_type{ID:="burbaloni", Name:="Burbaloni", Rarity:=brainrot_rarity.Legendary, Cost:=100000, BaseIncomePerSecond:=600.0},
        brainrot_type{ID:="chef_crabracadabra", Name:="Chef Crabracadabra", Rarity:=brainrot_rarity.Legendary, Cost:=150000, BaseIncomePerSecond:=600.0},
        # brainrot_type{ID:="lionel_cactuseli", Name:="Lionel Cactuseli", Rarity:=brainrot_rarity.Legendary, Cost:=175000, BaseIncomePerSecond:=650.0},
        brainrot_type{ID:="glorbo_fruttodillo", Name:="Glorbo Fruttodillo", Rarity:=brainrot_rarity.Legendary, Cost:=200000, BaseIncomePerSecond:=750.0},
        # brainrot_type{ID:="quivoli_ameleoni", Name:="Quivoli Ameleoni", Rarity:=brainrot_rarity.Legendary, Cost:=225000, BaseIncomePerSecond:=900.0},
        brainrot_type{ID:="blueberrinni_octopusini", Name:="Blueberrinni Octopusini", Rarity:=brainrot_rarity.Legendary, Cost:=250000, BaseIncomePerSecond:=1000.0},
        # brainrot_type{ID:="caramello_filtrello", Name:="Caramello Filtrello", Rarity:=brainrot_rarity.Legendary, Cost:=255000, BaseIncomePerSecond:=1000.0},
        brainrot_type{ID:="pipi_potato", Name:="Pipi Potato", Rarity:=brainrot_rarity.Legendary, Cost:=265000, BaseIncomePerSecond:=1100.0},
        brainrot_type{ID:="strawberrelli_flamingelli", Name:="Strawberrelli Flamingelli", Rarity:=brainrot_rarity.Legendary, Cost:=275000, BaseIncomePerSecond:=1100.0},
        # brainrot_type{ID:="cocosini_mama", Name:="Cocosini Mama", Rarity:=brainrot_rarity.Legendary, Cost:=285000, BaseIncomePerSecond:=1200.0},
        # brainrot_type{ID:="pandaccini_bananini", Name:="Pandaccini Bananini", Rarity:=brainrot_rarity.Legendary, Cost:=300000, BaseIncomePerSecond:=1250.0},
        # brainrot_type{ID:="quackula", Name:="Quackula", Rarity:=brainrot_rarity.Legendary, Cost:=310000, BaseIncomePerSecond:=1200.0},
        # brainrot_type{ID:="pi_pi_watermelon", Name:="Pi Pi Watermelon", Rarity:=brainrot_rarity.Legendary, Cost:=315000, BaseIncomePerSecond:=1300.0},
        # brainrot_type{ID:="signore_carapace", Name:="Signore Carapace", Rarity:=brainrot_rarity.Legendary, Cost:=320000, BaseIncomePerSecond:=1300.0},
        brainrot_type{ID:="sigma_boy", Name:="Sigma Boy", Rarity:=brainrot_rarity.Legendary, Cost:=325000, BaseIncomePerSecond:=1350.0},
        # brainrot_type{ID:="chocco_bunny", Name:="Chocco Bunny", Rarity:=brainrot_rarity.Legendary, Cost:=327500, BaseIncomePerSecond:=1400.0},
        # brainrot_type{ID:="puffaball", Name:="Puffaball", Rarity:=brainrot_rarity.Legendary, Cost:=330000, BaseIncomePerSecond:=1500.0},
        # brainrot_type{ID:="sigma_girl", Name:="Sigma Girl", Rarity:=brainrot_rarity.Legendary, Cost:=340000, BaseIncomePerSecond:=1800.0},
        # brainrot_type{ID:="buho_de_fuego", Name:="Buho de Fuego", Rarity:=brainrot_rarity.Legendary, Cost:=345000, BaseIncomePerSecond:=1800.0},

        # --- MYTHIC ---
        brainrot_type{ID:="frigo_camelo", Name:="Frigo Camelo", Rarity:=brainrot_rarity.Mythic, Cost:=350000, BaseIncomePerSecond:=1900.0},
        brainrot_type{ID:="orangutini_ananassini", Name:="Orangutini Ananassini", Rarity:=brainrot_rarity.Mythic, Cost:=400000, BaseIncomePerSecond:=2000.0},
        # brainrot_type{ID:="rhino_toasterino", Name:="Rhino Toasterino", Rarity:=brainrot_rarity.Mythic, Cost:=450000, BaseIncomePerSecond:=2100.0},
        brainrot_type{ID:="bombardiro_crocodilo", Name:="Bombardiro Crocodilo", Rarity:=brainrot_rarity.Mythic, Cost:=500000, BaseIncomePerSecond:=2500.0},
        brainrot_type{ID:="spioniro_golubiro", Name:="Spioniro Golubiro", Rarity:=brainrot_rarity.Mythic, Cost:=750000, BaseIncomePerSecond:=3500.0},
        brainrot_type{ID:="bombombini_gusini", Name:="Bombombini Gusini", Rarity:=brainrot_rarity.Mythic, Cost:=1000000, BaseIncomePerSecond:=5000.0},
        brainrot_type{ID:="zibra_zubra_zibralini", Name:="Zibra Zubra Zibralini", Rarity:=brainrot_rarity.Mythic, Cost:=1000000, BaseIncomePerSecond:=6000.0},
        # brainrot_type{ID:="tigrilini_watermelini", Name:="Tigrilini Watermelini", Rarity:=brainrot_rarity.Mythic, Cost:=1700000, BaseIncomePerSecond:=6500.0},
        # brainrot_type{ID:="avocadorilla", Name:="Avocadorilla", Rarity:=brainrot_rarity.Mythic, Cost:=2000000, BaseIncomePerSecond:=7000.0},
        brainrot_type{ID:="cavallo_virtuoso", Name:="Cavallo Virtuoso", Rarity:=brainrot_rarity.Mythic, Cost:=2500000, BaseIncomePerSecond:=7500.0},
        # brainrot_type{ID:="gorillo_subwoofero", Name:="Gorillo Subwoofero", Rarity:=brainrot_rarity.Mythic, Cost:=2700000, BaseIncomePerSecond:=7700.0},
        brainrot_type{ID:="gorillo_watermelondrillo", Name:="Gorillo Watermelondrillo", Rarity:=brainrot_rarity.Mythic, Cost:=3000000, BaseIncomePerSecond:=8000.0},
        # brainrot_type{ID:="stoppo_luminino", Name:="Stoppo Luminino", Rarity:=brainrot_rarity.Mythic, Cost:=3000000, BaseIncomePerSecond:=8000.0},
        brainrot_type{ID:="ganganzelli_trulala", Name:="Ganganzelli Trulala", Rarity:=brainrot_rarity.Mythic, Cost:=3500000, BaseIncomePerSecond:=9000.0},
        # brainrot_type{ID:="lerulerulerule", Name:="Lerulerulerule", Rarity:=brainrot_rarity.Mythic, Cost:=3500000, BaseIncomePerSecond:=8700.0},
        brainrot_type{ID:="tob_tobi_tobi", Name:="Tob Tobi Tobi", Rarity:=brainrot_rarity.Mythic, Cost:=3500000, BaseIncomePerSecond:=8500.0},
        brainrot_type{ID:="te_te_te_sahur", Name:="Te Te Te Sahur", Rarity:=brainrot_rarity.Mythic, Cost:=4000000, BaseIncomePerSecond:=9500.0},
        # brainrot_type{ID:="rhino_helicopterino", Name:="Rhino Helicopterino", Rarity:=brainrot_rarity.Mythic, Cost:=4100000, BaseIncomePerSecond:=11000.0},
        # brainrot_type{ID:="magi_ribbitini", Name:="Magi Ribbitini", Rarity:=brainrot_rarity.Mythic, Cost:=4200000, BaseIncomePerSecond:=11500.0},
        # brainrot_type{ID:="los_noobinis", Name:="Los Noobinis", Rarity:=brainrot_rarity.Mythic, Cost:=4300000, BaseIncomePerSecond:=12500.0},

        # --- GOD ---
        brainrot_type{ID:="cocofanto_elefanto", Name:="Cocofanto Elefanto", Rarity:=brainrot_rarity.God, Cost:=5000000, BaseIncomePerSecond:=17500.0},
        # brainrot_type{ID:="antonio", Name:="Antonio", Rarity:=brainrot_rarity.God, Cost:=6000000, BaseIncomePerSecond:=18500.0},
        brainrot_type{ID:="girafa_celestre", Name:="Girafa Celestre", Rarity:=brainrot_rarity.God, Cost:=7500000, BaseIncomePerSecond:=20000.0},
        # brainrot_type{ID:="gattatino_neonino", Name:="Gattatino Neonino", Rarity:=brainrot_rarity.God, Cost:=7500000, BaseIncomePerSecond:=35000.0},
        brainrot_type{ID:="matteo", Name:="Matteo", Rarity:=brainrot_rarity.God, Cost:=10000000, BaseIncomePerSecond:=50000.0},
        brainrot_type{ID:="tralalero_tralala", Name:="Tralalero Tralala", Rarity:=brainrot_rarity.God, Cost:=10000000, BaseIncomePerSecond:=50000.0},
        brainrot_type{ID:="los_crocodillitos", Name:="Los Crocodillitos", Rarity:=brainrot_rarity.God, Cost:=12500000, BaseIncomePerSecond:=55000.0},
        brainrot_type{ID:="od_din_din_dun", Name:="Odin Din Din Dun", Rarity:=brainrot_rarity.God, Cost:=15000000, BaseIncomePerSecond:=75000.0},
        brainrot_type{ID:="alessio", Name:="Alessio", Rarity:=brainrot_rarity.God, Cost:=17500000, BaseIncomePerSecond:=85000.0},
        brainrot_type{ID:="espresso_signora", Name:="Espresso Signora", Rarity:=brainrot_rarity.God, Cost:=25000000, BaseIncomePerSecond:=70000.0},
        brainrot_type{ID:="orcalero_orcala", Name:="Orcalero Orcala", Rarity:=brainrot_rarity.God, Cost:=25000000, BaseIncomePerSecond:=100000.0},
        brainrot_type{ID:="bulbito_traktorito", Name:="Bulbito Traktorito", Rarity:=brainrot_rarity.God, Cost:=35000000, BaseIncomePerSecond:=205000.0},
        brainrot_type{ID:="ballerino_lololo", Name:="Ballerino Lololo", Rarity:=brainrot_rarity.God, Cost:=35100000, BaseIncomePerSecond:=200000.0},
        brainrot_type{ID:="brr_es_teh_patipum", Name:="Brr es Teh Patipum", Rarity:=brainrot_rarity.God, Cost:=40000000, BaseIncomePerSecond:=225000.0},
        brainrot_type{ID:="piccione_macchina", Name:="Piccione Macchina", Rarity:=brainrot_rarity.God, Cost:=40000000, BaseIncomePerSecond:=225000.0},
        # brainrot_type{ID:="los_orcalitos", Name:="Los Orcalitos", Rarity:=brainrot_rarity.God, Cost:=45000000, BaseIncomePerSecond:=235000.0},
        brainrot_type{ID:="mastodontico_telepiedone", Name:="Mastodontico Telepiedone", Rarity:=brainrot_rarity.God, Cost:=47500000, BaseIncomePerSecond:=275000.0},
        brainrot_type{ID:="pakrahmat", Name:="Pakrahmat", Rarity:=brainrot_rarity.God, Cost:=37500000, BaseIncomePerSecond:=200000.0},
        brainrot_type{ID:="garama", Name:="Garama", Rarity:=brainrot_rarity.God, Cost:=38500000, BaseIncomePerSecond:=210000.0},
        brainrot_type{ID:="gigalitraktos_spidorobos", Name:="Gigalitraktos Spidorobos", Rarity:=brainrot_rarity.God, Cost:=39500000, BaseIncomePerSecond:=220000.0},
        brainrot_type{ID:="il_sacro_cabrospag", Name:="Il Sacro Cabrospag", Rarity:=brainrot_rarity.God, Cost:=40500000, BaseIncomePerSecond:=230000.0},

        # --- SECRET ---
        # brainrot_type{ID:="la_vacca_saturno", Name:="La Vacca Saturno", Rarity:=brainrot_rarity.Secret, Cost:=50000000, BaseIncomePerSecond:=300000.0},
        brainrot_type{ID:="jack_ob_sahur", Name:="Job Job Job Sahur", Rarity:=brainrot_rarity.Secret, Cost:=175000000, BaseIncomePerSecond:=700000.0},
        brainrot_type{ID:="tung_tung_sahur", Name:="Tung Tung Sahur", Rarity:=brainrot_rarity.Secret, Cost:=500000000, BaseIncomePerSecond:=1500000.0},
        brainrot_type{ID:="pot_hotspot", Name:="Pot Hotspot", Rarity:=brainrot_rarity.Secret, Cost:=600000000, BaseIncomePerSecond:=2500000.0},
        brainrot_type{ID:="chicleteira_bicicleteira", Name:="Chicleteira Bicicleteira", Rarity:=brainrot_rarity.Secret, Cost:=750000000, BaseIncomePerSecond:=3500000.0},
        brainrot_type{ID:="esok_sekolah", Name:="Esok Sekolah", Rarity:=brainrot_rarity.Secret, Cost:=3500000000, BaseIncomePerSecond:=30000000.0},
        brainrot_type{ID:="ketupat_kepat", Name:="Ketupat Kepat", Rarity:=brainrot_rarity.Secret, Cost:=5000000000, BaseIncomePerSecond:=35000000.0},
        brainrot_type{ID:="ketchuru_musturu", Name:="Ketchuru And Musturu", Rarity:=brainrot_rarity.Secret, Cost:=7500000000, BaseIncomePerSecond:=42500000.0},
        brainrot_type{ID:="dragon_cannelloni", Name:="Dragon Cannelloni", Rarity:=brainrot_rarity.Secret, Cost:=250000000000, BaseIncomePerSecond:=250000000.0},
        # brainrot_type{ID:="dragon_gingerini", Name:="Dragon Gingerini", Rarity:=brainrot_rarity.Secret, Cost:=300000000000, BaseIncomePerSecond:=300000000.0},
        # brainrot_type{ID:="hydra_dragon", Name:="Hydra Dragon Cannelloni", Rarity:=brainrot_rarity.Secret, Cost:=350000000000, BaseIncomePerSecond:=350000000.0},
        brainrot_type{ID:="la_grande", Name:="La Grande", Rarity:=brainrot_rarity.Secret, Cost:=125000000, BaseIncomePerSecond:=500000.0},
        brainrot_type{ID:="la_vaca", Name:="La Vaca", Rarity:=brainrot_rarity.Secret, Cost:=50000000, BaseIncomePerSecond:=300000.0},
        brainrot_type{ID:="los_job_jobsitos", Name:="Los Job Jobsitos", Rarity:=brainrot_rarity.Secret, Cost:=100000000, BaseIncomePerSecond:=600000.0},
        brainrot_type{ID:="los_lirilitos", Name:="Los Lirilitos", Rarity:=brainrot_rarity.Secret, Cost:=100000000, BaseIncomePerSecond:=600000.0},
        brainrot_type{ID:="los_orcaleritos", Name:="Los Orcaleritos", Rarity:=brainrot_rarity.Secret, Cost:=200000000, BaseIncomePerSecond:=1000000.0},
        brainrot_type{ID:="los_spijuniritos", Name:="Los Spijuniritos", Rarity:=brainrot_rarity.Secret, Cost:=250000000, BaseIncomePerSecond:=1200000.0},
        brainrot_type{ID:="los_tralaleritas", Name:="Los Tralaleritas", Rarity:=brainrot_rarity.Secret, Cost:=300000000, BaseIncomePerSecond:=1500000.0},
        brainrot_type{ID:="los_tung_tung_citos", Name:="Los Tung Tung Citos", Rarity:=brainrot_rarity.Secret, Cost:=350000000, BaseIncomePerSecond:=1800000.0},
        brainrot_type{ID:="los_vaquitas_saturnitas", Name:="Los Vaquitas Saturnitas", Rarity:=brainrot_rarity.Secret, Cost:=400000000, BaseIncomePerSecond:=2000000.0},
        brainrot_type{ID:="to_to_to_sahur", Name:="To To To Sahur", Rarity:=brainrot_rarity.Secret, Cost:=575000000, BaseIncomePerSecond:=2500000.0},
        brainrot_type{ID:="karkerkar_kurkur", Name:="Karkerkar Kurkur", Rarity:=brainrot_rarity.Secret, Cost:=600000000, BaseIncomePerSecond:=3000000.0},
        brainrot_type{ID:="torrtuginni_dragon", Name:="Torrtuginni Dragon", Rarity:=brainrot_rarity.Secret, Cost:=125000000, BaseIncomePerSecond:=500000.0},
        brainrot_type{ID:="trenostruzzo_turbo", Name:="Trenostruzzo Turbo", Rarity:=brainrot_rarity.Secret, Cost:=42500000, BaseIncomePerSecond:=200000.0}

        # --- OG ---
        # brainrot_type{ID:="skibidi_toilet", Name:="Skibidi Toilet", Rarity:=brainrot_rarity.OG, Cost:=400000000000, BaseIncomePerSecond:=400000000.0},
        # brainrot_type{ID:="meowl", Name:="Meowl", Rarity:=brainrot_rarity.OG, Cost:=450000000000, BaseIncomePerSecond:=450000000.0},
        # brainrot_type{ID:="strawberry_elephant", Name:="Strawberry Elephant", Rarity:=brainrot_rarity.OG, Cost:=550000000000, BaseIncomePerSecond:=550000000.0}
    }

    OnBeginSimulation<override>():void =
        if (set GlobalBrainrotCatalog[GetSession()] = Self) {}
        # Print("BrainrotCatalogComponent: Initialized with {Catalog.Length} entries.")

    GetRandomBrainrot<public>() : ?brainrot_type =
        if (Catalog.Length > 0):
            Index := GetRandomInt(0, Catalog.Length - 1)
            if (Item := Catalog[Index]):
                return option{Item}
        return false

    GetBrainrotByID<public>(ID : string) : ?brainrot_type =
        for (Item : Catalog):
             if (Item.ID = ID):
                return option{Item}
        return false

    GetRandomBrainrotFromFilter<public>(AllowedIDs : []string) : ?brainrot_type =
        # 1. Build list of allowed entries
        var Pool : []brainrot_type = array{}
        if (AllowedIDs.Length = 0):
            set Pool = Catalog
        else:
            for (Item : Catalog):
                for (Allowed : AllowedIDs):
                    if (Item.ID = Allowed):
                        set Pool += array{Item}

        # 2. Pick Random
        if (Pool.Length > 0):
            Index := GetRandomInt(0, Pool.Length - 1)
            if (Item := Pool[Index]):
                return option{Item}

        return false

    # Returns a random brainrot of the given rarity from the catalog
    GetRandomBrainrotFromRarity<public>(TargetRarity : brainrot_rarity) : ?brainrot_type =
        # 1. Build pool of entries matching the target rarity
        var Pool : []brainrot_type = array{}
        for (Item : Catalog):
            if (Item.Rarity = TargetRarity):
                set Pool += array{Item}

        # 2. Pick random from pool
        if (Pool.Length > 0):
            Index := GetRandomInt(0, Pool.Length - 1)
            if (Item := Pool[Index]):
                return option{Item}

        return false

    # Sorted List for Visual Indexing (1-Based)
    SortedIDs : []string = array{
        "alessio",
        "ballerina_cappuccina",
        "ballerino_lololo",
        "bambini_crostini",
        "bambini_tankini",
        "bananita_dolphinita",
        "blueberrinni_octopusini",
        "bombardiro_crocodilo",
        "bombombini_gusini",
        "boneca_ambalabu",
        "brr_brr_patapim",
        "brr_es_teh_patipum",
        "brri_bicus_bicus",
        "bulbito_traktorito",
        "burbaloni",
        "cappuccino_assassino",
        "cavallo_virtuoso",
        "chef_crabracadabra",
        "chicleteira_bicicleteira",
        "chimpanzini_bananini",
        "cocofanto_elefanto",
        "dragon_cannelloni",
        "esok_sekolah",
        "espresso_signora",
        "fishini_bossini",
        "fluriflura",
        "frigo_camelo",
        "ganganzelli_trulala",
        "gangster_footera",
        "garama",
        "gigalitraktos_spidorobos",
        "girafa_celestre",
        "glorbo_fruttodillo",
        "gorillo_watermelondrillo",
        "il_sacro_cabrospag",
        "jack_ob_sahur",
        "ketchuru_musturu",
        "ketupat_kepat",
        "karkerkar_kurkur",
        "la_grande",
        "la_vaca",
        "lirili_larilla",
        "los_crocodillitos",
        "los_job_jobsitos",
        "los_lirilitos",
        "los_orcaleritos",
        "los_spijuniritos",
        "los_tralaleritas",
        "los_tung_tung_citos",
        "los_vaquitas_saturnitas",
        "lucky_67",
        "lucky_black",
        "lucky_legendary",
        "lucky_los_tres",
        "lucky_og",
        "lucky_royal",
        "lucky_sm",
        "lucky_taco",
        "mastodontico_telepiedone",
        "matteo",
        "od_din_din_dun",
        "orangutini_ananassini",
        "orcalero_orcala",
        "pakrahmat",
        "piccione_macchina",
        "pipi_avocado",
        "pipi_kiwi",
        "pipi_potato",
        "pot_hotspot",
        "salamino_penguino",
        "sigma_boy",
        "six_seven",
        "spioniro_golubiro",
        "strawberrelli_flamingelli",
        "svinina_bombardino",
        "ta_ta_ta_ta_sahur",
        "te_te_te_sahur",
        "tim_cheese",
        "tirilikalika_tirilikalako",
        "to_to_to_sahur",
        "tob_tobi_tobi",
        "torrtuginni_dragon",
        "tralalero_tralala",
        "trenostruzzo_turbo",
        "trippi_troppi",
        "trulimero_trulicina",
        "tung_tung_sahur",
        "zibra_zubra_zibralini"
    }

    GetAlphabeticalIndex<public>(TargetID : string) : int =
        # Returns 1-based index from SortedList
        # 0 if not found
        for (I := 0..SortedIDs.Length - 1):
             if (SortedIDs[I] = TargetID):
                 return I + 1
        return 0
