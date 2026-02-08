using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/Marketplace } # REQUIRED for Entitlements

# Placeholder Texture
Default_Offer_Icon<internal> : texture = Texturs.DefaultTexture0
DefaultTexture<internal> : texture = Texturs.DefaultTexture0

# --- BASE ENTITLEMENT ---
my_island_entitlement := class<abstract><castable>(entitlement){}

# ======================================================================================
# 1. VIP PACK (Permanent, Exclusive Area) Price: 500
# ======================================================================================
VIPPack_Module<public> := module:
    Name<public><localizes> : message = "VIP Pack (50k Gold + Access)"
    Description<public><localizes> : message = "Unlocks the VIP Lounge. Includes +50,000 Gold instantly!"
    ShortDescription<public><localizes> : message = "VIP Access + 50k Gold"

vip_pack<public> := class<concrete>(my_island_entitlement):
    # Entitlement Properties
    var Name<override>:message = VIPPack_Module.Name
    var Description<override>:message = VIPPack_Module.Description
    var ShortDescription<override>:message = VIPPack_Module.ShortDescription
    var Icon<override>:texture = Texturs.VIPIconText
    
    # Flags
    PaidArea<override>:logic = true
    ConsequentialToGameplay<override>:logic = true
    MaxCount<override>:int = 1
    Consumable<override>:logic = false

vip_offer<public> := class(entitlement_offer):
    var Name<override>:message = VIPPack_Module.Name
    var Description<override>:message = VIPPack_Module.Description
    var ShortDescription<override>:message = VIPPack_Module.ShortDescription
    var Icon<override>:texture = Texturs.VIPIconText
    Price<override>:price_dimension = MakePriceVBucks(700.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = vip_pack

# ======================================================================================
# 2. SPEED UPGRADES (Consumable) Prices: 50, 200, 350
# ======================================================================================
Speed1_Module<public> := module:
    Name<public><localizes> : message = "Speed Boost (+1)"
    Description<public><localizes> : message = "Instantly gain +1 Speed Level."
    ShortDescription<public><localizes> : message = "+1 Speed"

speed_boost_1<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = Speed1_Module.Name
    var Description<override>:message = Speed1_Module.Description
    var ShortDescription<override>:message = Speed1_Module.ShortDescription
    var Icon<override>:texture = Texturs._1SpeedImage
    
    # Consumable
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

speed_1_offer<public> := class(entitlement_offer):
    var Name<override>:message = Speed1_Module.Name
    var Description<override>:message = Speed1_Module.Description
    var ShortDescription<override>:message = Speed1_Module.ShortDescription
    var Icon<override>:texture = Texturs._1SpeedImage
    Price<override>:price_dimension = MakePriceVBucks(50.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = speed_boost_1


Speed5_Module<public> := module:
    Name<public><localizes> : message = "Speed Pack (+5)"
    Description<public><localizes> : message = "Instantly gain +5 Speed Level."
    ShortDescription<public><localizes> : message = "+5 Speed"

speed_boost_5<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = Speed5_Module.Name
    var Description<override>:message = Speed5_Module.Description
    var ShortDescription<override>:message = Speed5_Module.ShortDescription
    var Icon<override>:texture = Texturs._5SpeedImage
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

speed_5_offer<public> := class(entitlement_offer):
    var Name<override>:message = Speed5_Module.Name
    var Description<override>:message = Speed5_Module.Description
    var ShortDescription<override>:message = Speed5_Module.ShortDescription
    var Icon<override>:texture = Texturs._5SpeedImage
    Price<override>:price_dimension = MakePriceVBucks(200.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = speed_boost_5


Speed10_Module<public> := module:
    Name<public><localizes> : message = "Speed Bundle (+10)"
    Description<public><localizes> : message = "Instantly gain +10 Speed Level."
    ShortDescription<public><localizes> : message = "+10 Speed"

speed_boost_10<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = Speed10_Module.Name
    var Description<override>:message = Speed10_Module.Description
    var ShortDescription<override>:message = Speed10_Module.ShortDescription
    var Icon<override>:texture = Texturs._10SpeedImage
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

speed_10_offer<public> := class(entitlement_offer):
    var Name<override>:message = Speed10_Module.Name
    var Description<override>:message = Speed10_Module.Description
    var ShortDescription<override>:message = Speed10_Module.ShortDescription
    var Icon<override>:texture = Texturs._10SpeedImage
    Price<override>:price_dimension = MakePriceVBucks(350.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = speed_boost_10

# ======================================================================================
# 3. CUSTOM WAVES (Consumable) Prices: 100, 150, 200 (Adjusted slightly up for balance)
# User Req: Gold 100 -> Rainbow 150.
# OK: Gold 100, Diamond 125, Rainbow 150.
# ======================================================================================
WaveGold_Module<public> := module:
    Name<public><localizes> : message = "Golden Wave"
    Description<public><localizes> : message = "Summons a Golden Wave."
    ShortDescription<public><localizes> : message = "Golden Wave"

wave_gold<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = WaveGold_Module.Name
    var Description<override>:message = WaveGold_Module.Description
    var ShortDescription<override>:message = WaveGold_Module.ShortDescription
    var Icon<override>:texture = Texturs.GoldWaveIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

wave_gold_offer<public> := class(entitlement_offer):
    var Name<override>:message = WaveGold_Module.Name
    var Description<override>:message = WaveGold_Module.Description
    var ShortDescription<override>:message = WaveGold_Module.ShortDescription
    var Icon<override>:texture = Texturs.GoldWaveIcon
    Price<override>:price_dimension = MakePriceVBucks(100.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = wave_gold


WaveDiamond_Module<public> := module:
    Name<public><localizes> : message = "Diamond Wave"
    Description<public><localizes> : message = "Summons a Diamond Wave."
    ShortDescription<public><localizes> : message = "Diamond Wave"

wave_diamond<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = WaveDiamond_Module.Name
    var Description<override>:message = WaveDiamond_Module.Description
    var ShortDescription<override>:message = WaveDiamond_Module.ShortDescription
    var Icon<override>:texture = Texturs.DiamondWaveIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

wave_diamond_offer<public> := class(entitlement_offer):
    var Name<override>:message = WaveDiamond_Module.Name
    var Description<override>:message = WaveDiamond_Module.Description
    var ShortDescription<override>:message = WaveDiamond_Module.ShortDescription
    var Icon<override>:texture = Texturs.DiamondWaveIcon
    Price<override>:price_dimension = MakePriceVBucks(125.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = wave_diamond


WaveRainbow_Module<public> := module:
    Name<public><localizes> : message = "Rainbow Wave"
    Description<public><localizes> : message = "Summons a Rainbow Wave."
    ShortDescription<public><localizes> : message = "Rainbow Wave"

wave_rainbow<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = WaveRainbow_Module.Name
    var Description<override>:message = WaveRainbow_Module.Description
    var ShortDescription<override>:message = WaveRainbow_Module.ShortDescription
    var Icon<override>:texture = Texturs.RainbowWaveIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

wave_rainbow_offer<public> := class(entitlement_offer):
    var Name<override>:message = WaveRainbow_Module.Name
    var Description<override>:message = WaveRainbow_Module.Description
    var ShortDescription<override>:message = WaveRainbow_Module.ShortDescription
    var Icon<override>:texture = Texturs.RainbowWaveIcon
    Price<override>:price_dimension = MakePriceVBucks(150.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = wave_rainbow

# --- ADDED WAVES ---

WaveToxic_Module<public> := module:
    Name<public><localizes> : message = "Toxic Wave"
    Description<public><localizes> : message = "Summons a Toxic Wave."
    ShortDescription<public><localizes> : message = "Toxic Wave"

wave_toxic<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = WaveToxic_Module.Name
    var Description<override>:message = WaveToxic_Module.Description
    var ShortDescription<override>:message = WaveToxic_Module.ShortDescription
    var Icon<override>:texture = Texturs.ToxicWaveIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

wave_toxic_offer<public> := class(entitlement_offer):
    var Name<override>:message = WaveToxic_Module.Name
    var Description<override>:message = WaveToxic_Module.Description
    var ShortDescription<override>:message = WaveToxic_Module.ShortDescription
    var Icon<override>:texture = Texturs.ToxicWaveIcon
    Price<override>:price_dimension = MakePriceVBucks(175.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = wave_toxic

WaveGalaxy_Module<public> := module:
    Name<public><localizes> : message = "Galaxy Wave"
    Description<public><localizes> : message = "Summons a Galaxy Wave."
    ShortDescription<public><localizes> : message = "Galaxy Wave"

wave_galaxy<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = WaveGalaxy_Module.Name
    var Description<override>:message = WaveGalaxy_Module.Description
    var ShortDescription<override>:message = WaveGalaxy_Module.ShortDescription
    var Icon<override>:texture = Texturs.GalaxyWaveIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

wave_galaxy_offer<public> := class(entitlement_offer):
    var Name<override>:message = WaveGalaxy_Module.Name
    var Description<override>:message = WaveGalaxy_Module.Description
    var ShortDescription<override>:message = WaveGalaxy_Module.ShortDescription
    var Icon<override>:texture = Texturs.GalaxyWaveIcon
    Price<override>:price_dimension = MakePriceVBucks(200.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = wave_galaxy

WaveLava_Module<public> := module:
    Name<public><localizes> : message = "Lava Wave"
    Description<public><localizes> : message = "Summons a Lava Wave."
    ShortDescription<public><localizes> : message = "Lava Wave"

wave_lava<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = WaveLava_Module.Name
    var Description<override>:message = WaveLava_Module.Description
    var ShortDescription<override>:message = WaveLava_Module.ShortDescription
    var Icon<override>:texture = Texturs.LavaWaveIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

wave_lava_offer<public> := class(entitlement_offer):
    var Name<override>:message = WaveLava_Module.Name
    var Description<override>:message = WaveLava_Module.Description
    var ShortDescription<override>:message = WaveLava_Module.ShortDescription
    var Icon<override>:texture = Texturs.LavaWaveIcon
    Price<override>:price_dimension = MakePriceVBucks(250.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = wave_lava

# ======================================================================================
# 4. GAMEPLAY BOOSTS (Permanent) Prices: 800, 300, 100
# ======================================================================================
MultiplierX2_Module<public> := module:
    Name<public><localizes> : message = "2x Gold Multiplier"
    Description<public><localizes> : message = "Permanently doubles all gold earnings."
    ShortDescription<public><localizes> : message = "2x Gold Forever"

multiplier_x2<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = MultiplierX2_Module.Name
    var Description<override>:message = MultiplierX2_Module.Description
    var ShortDescription<override>:message = MultiplierX2_Module.ShortDescription
    var Icon<override>:texture = Texturs.X2OfferImage
    MaxCount<override>:int = 1
    ConsequentialToGameplay<override>:logic = true

multiplier_x2_offer<public> := class(entitlement_offer):
    var Name<override>:message = MultiplierX2_Module.Name
    var Description<override>:message = MultiplierX2_Module.Description
    var ShortDescription<override>:message = MultiplierX2_Module.ShortDescription
    var Icon<override>:texture = Texturs.X2OfferImage
    Price<override>:price_dimension = MakePriceVBucks(450.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = multiplier_x2


AutoCollect_Module<public> := module:
    Name<public><localizes> : message = "Auto-Collect Magnet"
    Description<public><localizes> : message = "Automatically collects ALL pending money every second! (Silent)"
    ShortDescription<public><localizes> : message = "Auto-Collect Money"

auto_collect<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = AutoCollect_Module.Name
    var Description<override>:message = AutoCollect_Module.Description
    var ShortDescription<override>:message = AutoCollect_Module.ShortDescription
    var Icon<override>:texture = Texturs.AutoCollectIcon
    MaxCount<override>:int = 1
    ConsequentialToGameplay<override>:logic = true

auto_collect_offer<public> := class(entitlement_offer):
    var Name<override>:message = AutoCollect_Module.Name
    var Description<override>:message = AutoCollect_Module.Description
    var ShortDescription<override>:message = AutoCollect_Module.ShortDescription
    var Icon<override>:texture = Texturs.AutoCollectIcon
    Price<override>:price_dimension = MakePriceVBucks(350.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = auto_collect


# Rebirth Token is consumable
RebirthToken_Module<public> := module:
    Name<public><localizes> : message = "Rebirth Token"
    Description<public><localizes> : message = "Perform a Rebirth instantly."
    ShortDescription<public><localizes> : message = "Instant Rebirth"

rebirth_token<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = RebirthToken_Module.Name
    var Description<override>:message = RebirthToken_Module.Description
    var ShortDescription<override>:message = RebirthToken_Module.ShortDescription
    var Icon<override>:texture = Texturs.RebirthIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 100
    ConsequentialToGameplay<override>:logic = true

rebirth_token_offer<public> := class(entitlement_offer):
    var Name<override>:message = RebirthToken_Module.Name
    var Description<override>:message = RebirthToken_Module.Description
    var ShortDescription<override>:message = RebirthToken_Module.ShortDescription
    var Icon<override>:texture = Texturs.RebirthIcon
    Price<override>:price_dimension = MakePriceVBucks(100.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = rebirth_token


# ======================================================================================
# 6. COSMETICS Prices: 100, 150, 200
# ======================================================================================
PaintGold_Module<public> := module:
    Name<public><localizes> : message = "Base Style: Gold Walls"
    Description<public><localizes> : message = "Permanently unlocks the Gold material style for your base's exterior walls."
    ShortDescription<public><localizes> : message = "Gold Wall Style"

paint_gold<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = PaintGold_Module.Name
    var Description<override>:message = PaintGold_Module.Description
    var ShortDescription<override>:message = PaintGold_Module.ShortDescription
    var Icon<override>:texture = Texturs.GoldBasePaint
    # Paints are owned, not consumed.
    MaxCount<override>:int = 1
    # Cosmetic ? If it grants NO advantage.
    ConsequentialToGameplay<override>:logic = false

paint_gold_offer<public> := class(entitlement_offer):
    var Name<override>:message = PaintGold_Module.Name
    var Description<override>:message = PaintGold_Module.Description
    var ShortDescription<override>:message = PaintGold_Module.ShortDescription
    var Icon<override>:texture = Texturs.GoldBasePaint
    Price<override>:price_dimension = MakePriceVBucks(100.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = paint_gold


PaintDiamond_Module<public> := module:
    Name<public><localizes> : message = "Base Style: Diamond Walls"
    Description<public><localizes> : message = "Permanently unlocks the Diamond material style for your base's exterior walls."
    ShortDescription<public><localizes> : message = "Diamond Wall Style"

paint_diamond<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = PaintDiamond_Module.Name
    var Description<override>:message = PaintDiamond_Module.Description
    var ShortDescription<override>:message = PaintDiamond_Module.ShortDescription
    var Icon<override>:texture = Texturs.DiamondBasePaint
    MaxCount<override>:int = 1
    ConsequentialToGameplay<override>:logic = false

paint_diamond_offer<public> := class(entitlement_offer):
    var Name<override>:message = PaintDiamond_Module.Name
    var Description<override>:message = PaintDiamond_Module.Description
    var ShortDescription<override>:message = PaintDiamond_Module.ShortDescription
    var Icon<override>:texture = Texturs.DiamondBasePaint
    Price<override>:price_dimension = MakePriceVBucks(150.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = paint_diamond

PaintRainbow_Module<public> := module:
    Name<public><localizes> : message = "Base Style: Rainbow Walls"
    Description<public><localizes> : message = "Permanently unlocks the Rainbow material style for your base's exterior walls."
    ShortDescription<public><localizes> : message = "Rainbow Wall Style"

paint_rainbow<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = PaintRainbow_Module.Name
    var Description<override>:message = PaintRainbow_Module.Description
    var ShortDescription<override>:message = PaintRainbow_Module.ShortDescription
    var Icon<override>:texture = Texturs.RainbowBasePaint
    MaxCount<override>:int = 1
    ConsequentialToGameplay<override>:logic = false

paint_rainbow_offer<public> := class(entitlement_offer):
    var Name<override>:message = PaintRainbow_Module.Name
    var Description<override>:message = PaintRainbow_Module.Description
    var ShortDescription<override>:message = PaintRainbow_Module.ShortDescription
    var Icon<override>:texture = Texturs.RainbowBasePaint
    Price<override>:price_dimension = MakePriceVBucks(200.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = paint_rainbow

# ======================================================================================
# 7. CARRY UPGRADES (Consumable) Price: 150
# ======================================================================================
CarryUpgrade_Module<public> := module:
    Name<public><localizes> : message = "Carry Upgrade (+1)"
    Description<public><localizes> : message = "Permanently increases Carry Capacity by 1."
    ShortDescription<public><localizes> : message = "+1 Carry"

# ======================================================================================
# CARRY UPGRADES (Split Entitlements for Marketplace Safety)
# ======================================================================================

# Tier 1 (150)
carry_upgrade_1<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

carry_upgrade_offer<public> := class(entitlement_offer):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Price<override>:price_dimension = MakePriceVBucks(150.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = carry_upgrade_1

# Tier 2 (175)
carry_upgrade_2<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

carry_upgrade_offer_tier2<public> := class(entitlement_offer):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Price<override>:price_dimension = MakePriceVBucks(170.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = carry_upgrade_2

# Tier 3 (200)
carry_upgrade_3<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

carry_upgrade_offer_tier3<public> := class(entitlement_offer):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Price<override>:price_dimension = MakePriceVBucks(200.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = carry_upgrade_3

# Tier 4 (235)
carry_upgrade_4<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

carry_upgrade_offer_tier4<public> := class(entitlement_offer):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Price<override>:price_dimension = MakePriceVBucks(240.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = carry_upgrade_4

# Tier 5 (280)
carry_upgrade_5<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

carry_upgrade_offer_tier5<public> := class(entitlement_offer):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Price<override>:price_dimension = MakePriceVBucks(290.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = carry_upgrade_5

# Tier 6 (350)
carry_upgrade_6<public> := class<concrete>(my_island_entitlement):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Consumable<override>:logic = true
    MaxCount<override>:int = 9999
    ConsequentialToGameplay<override>:logic = true

carry_upgrade_offer_tier6<public> := class(entitlement_offer):
    var Name<override>:message = CarryUpgrade_Module.Name
    var Description<override>:message = CarryUpgrade_Module.Description
    var ShortDescription<override>:message = CarryUpgrade_Module.ShortDescription
    var Icon<override>:texture = Texturs.CarryIcon
    Price<override>:price_dimension = MakePriceVBucks(350.0)
    @editable
    EntitlementType<override>:concrete_subtype(entitlement) = carry_upgrade_6
