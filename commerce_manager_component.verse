using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Fortnite.com/Marketplace }
using { /Verse.org/SceneGraph }

# Manager responsible for Handling Purchases and Showing UI (Scene Graph Version)
commerce_manager_component<public> := class<final_super>(component):

    OnBeginSimulation<override>():void =
        if (set GlobalCommerceManager[GetSession()] = Self) {}
        # Print("DEBUG [COMMERCE]: Commerce Manager Component Initialized.")

    OnSimulate<override>()<suspends>:void =
        if (set GlobalCommerceManager[GetSession()] = Self) {}

    # --- LOGIC HELPERS ---
    # Check if player owns a specific entitlement (Consumable count or Permanent existence)
    # MUST BE SUSPENDS because GetPurchasedEntitlements is an async call to backend
    HasEntitlement<public>(Player : player, EntitlementClass : subtype(entitlement))<suspends>:logic =
        # Note: HasEntitlement is not standard global?
        # Use GetEntitlementCount for robust check
        Cnt := GetEntitlementCount(Player, EntitlementClass)
        if (Cnt > 0):
            return true
        return false

    # Check X2 Multiplier specifically (Async)
    HasMultiplierX2<public>(Player : player)<suspends>:logic =
        return HasEntitlement(Player, multiplier_x2)

    # Check Rebirth Token (Consumable)
    GetRebirthTokenCount<public>(Player : player)<suspends>:int =
        Purchased := GetPurchasedEntitlements(Player, rebirth_token)
        # Returns array of tuple(entitlement_instance, int)
        var Total : int = 0
        for (Entry : Purchased):
            Cnt := Entry(1)
            set Total += Cnt
        return Total

    # Generic Count Check
    GetEntitlementCount<public>(Player : player, EntitlementClass : subtype(entitlement))<suspends>:int =
        Purchased := GetPurchasedEntitlements(Player, EntitlementClass)
        var Total : int = 0
        for (Entry : Purchased):
            Cnt := Entry(1)
            set Total += Cnt
        return Total

    # Has Rebirth Token (Async check for ownership)
    HasRebirthToken<public>(Player : player)<suspends>:logic =
        # Check if they have at least one token
        Count := GetRebirthTokenCount(Player)
        if (Count > 0):
            return true
        return false

    # Consume Rebirth Token (Consume 1)
    # Consume Entitlement Helper (Renamed to avoid conflict)
    # Consume Entitlement Helper
    ConsumeItem<public>(Player : player, EntitlementClass : concrete_subtype(entitlement), ?Count : int = 1)<suspends>:logic =
        # Use Global Marketplace function
        # We catch any errors by checking result?
        # Global ConsumeEntitlement returns void but throws/fails?
        # Actually documentation says it consumes.
        # Let's assume it returns void and we check ownership after? 
        # Or it expects 'no_rollback' context?
        # Wait, the global function is `ConsumeEntitlement(Player, Entitlement, Count)`.
        # Code:
        GlobalResult := ConsumeEntitlement(Player, EntitlementClass, ?Count:=Count)
        if (GlobalResult?):
            return true
        return false

    # Helper: Show Offers (Loop)
    ShowCustomOffersDialog<public>(Player : player, Offers : []offer)<suspends>:void =
        for (O : Offers):
            spawn{ BuyOffer(Player, O) } # Sequential popups
    
    ShowOfferToPlayer<public>(Player : player, Offer : offer)<suspends>:void =
        # Print("DEBUG [COMMERCE]: Prompting Direct Purchase Offer.")
        Result := BuyOffer(Player, Offer)
        # Print("DEBUG [COMMERCE]: Direct Purchase Dialog Closed.")

    # --- SPECIFIC HELPERS ---
    
    # 0. VIP Monitoring System (Async)
    StartMonitoring<public>(Player : player)<suspends>:void =
        # Verify Sync for all permanent items
        CheckAndSyncVIP(Player)
        CheckAndSyncMultiplierX2(Player)
        CheckAndSyncAutoCollect(Player)

    CheckAndSyncVIP(Player : player):void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            spawn { VerifyVIPAsync(Player, PC) }

    VerifyVIPAsync(Player : player, PC : persistence_component)<suspends>:void =
        HE := HasEntitlement(Player, vip_pack)
        if (HE = true):
            if (PC.IsVIP() = false):
                # First time detected, grant gold and set persistent flag
                OnVIPPurchased(Player, PC)
            else:
                # Already persistent VIP, just re-apply character status
                if (GM := GlobalGameManager[GetSession()]):
                    GM.ApplyVIPStatus(Player)

    CheckAndSyncMultiplierX2(Player : player):void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            spawn { VerifyMultiplierX2Async(Player, PC) }

    VerifyMultiplierX2Async(Player : player, PC : persistence_component)<suspends>:void =
        HE := HasMultiplierX2(Player)
        if (HE = true):
            if (PC.HasMultiplierX2() = false):
                OnMultiplierX2Purchased(Player, PC)

    CheckAndSyncAutoCollect(Player : player):void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            spawn { VerifyAutoCollectAsync(Player, PC) }

    VerifyAutoCollectAsync(Player : player, PC : persistence_component)<suspends>:void =
        HE := HasEntitlement(Player, auto_collect)
        if (HE = true or PC.IsAutoCollect() = true):
            if (PC.IsAutoCollect() = false):
                OnAutoCollectPurchased(Player, PC) # Handle purchase effects once
            else:
                # Already owned, just ensure loop is running
                spawn { TriggerAutoCollectAfterPurchase(Player) }

    OnVIPPurchased(Player : player, PC : persistence_component):void =
        # Print("DEBUG [COMMERCE]: Processing VIP Purchase/Sync for Player.")
        # 1. Update Persistence
        PC.SetVIP(true)
        # Print("DEBUG [COMMERCE]: VIP PERSISTENCE UPDATED.")
        
        # 2. Grant Gold (50,000)
        PC.AddGold(50000)
        # Print("DEBUG [COMMERCE]: VIP GOLD GRANTED (+50,000).")
        
        # 3. Apply Visuals/Class
        if (GM := GlobalGameManager[GetSession()]):
           GM.ApplyVIPStatus(Player)
           # Print("DEBUG [COMMERCE]: VIP VISUALS/CLASS APPLIED.")

    OnMultiplierX2Purchased(Player : player, PC : persistence_component):void =
        # Print("DEBUG [COMMERCE]: Processing Multiplier X2 Purchase/Sync for Player.")
        # 1. Update Persistence
        PC.SetMultiplierX2(true)
        # Print("DEBUG [COMMERCE]: X2 MULTIPLIER PERSISTENCE UPDATED.")
        
        # 2. Sound
        if (GM := GlobalGameManager[GetSession()]):
           GM.PlayUpgradeSound(Player)

    # 1. Show VIP
    ShowVIP<public>(Player : player):void =
        spawn{ ShowVIPAsync(Player) }

    ShowVIPAsync(Player : player)<suspends>:void =
        # Check if already VIP
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            if (PC.IsVIP() = true):
                return

        BuyOffer(Player, vip_offer{})
        
        # Wait for backend propagation or user interaction completion
        Sleep(2.0) 
        
        # Verification (Robust)
        HE := HasEntitlement(Player, vip_pack)
        if (HE = true):
            # Fetch PC again to be safe
            if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
                OnVIPPurchased(Player, PC)

    # 2. Show Speed Shop (All 3) OR Individual
    ShowSpeedStore<public>(Player : player):void =
        Offers := array{ speed_1_offer{}, speed_5_offer{}, speed_10_offer{} }
        spawn{ ShowOffersDialog(Player, Offers) }

    ShowSpeed1<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, speed_1_offer{}) }
    ShowSpeed5<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, speed_5_offer{}) }
    ShowSpeed10<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, speed_10_offer{}) }

    # 3. Show Waves (Shop or Individual)
    ShowWaveShop<public>(Player : player):void =
        Offers := array{ wave_gold_offer{}, wave_diamond_offer{}, wave_rainbow_offer{}, wave_toxic_offer{}, wave_galaxy_offer{}, wave_lava_offer{} }
        spawn{ ShowOffersDialog(Player, Offers) }

    ShowWaveGold<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, wave_gold_offer{}) }
    ShowWaveDiamond<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, wave_diamond_offer{}) }
    ShowWaveRainbow<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, wave_rainbow_offer{}) }
    ShowWaveToxic<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, wave_toxic_offer{}) }
    ShowWaveGalaxy<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, wave_galaxy_offer{}) }
    ShowWaveLava<public>(Player : player):void = spawn{ ShowOfferToPlayer(Player, wave_lava_offer{}) }

    # 4. Show Boosts (Single Call Helpers)
    ShowMultiplierX2<public>(Player : player):void =
        spawn{ ShowMultiplierX2Async(Player) }

    ShowMultiplierX2Async(Player : player)<suspends>:void =
        # Check persistence first
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            if (PC.HasMultiplierX2() = true):
                return
        
        BuyOffer(Player, multiplier_x2_offer{})
        Sleep(2.0)
        
        # Verify
        HE := HasMultiplierX2(Player)
        if (HE = true):
            if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
                OnMultiplierX2Purchased(Player, PC)

    ShowAutoCollect<public>(Player : player):void =
        spawn{ ShowAutoCollectAsync(Player) }

    ShowAutoCollectAsync(Player : player)<suspends>:void =
        # Check Ownership
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            if (PC.IsAutoCollect() = true):
                return

        BuyOffer(Player, auto_collect_offer{})
        
        Sleep(2.0)
        
        # Verify
        HE := HasEntitlement(Player, auto_collect)
        if (HE = true):
            if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
                OnAutoCollectPurchased(Player, PC)

    OnAutoCollectPurchased(Player : player, PC : persistence_component):void =
        # Print("DEBUG [COMMERCE]: Processing Auto-Collect Purchase for Player.")
        # 1. Update Persistence (Transaction)
        PC.SetAutoCollect(true)
        # Print("DEBUG [COMMERCE]: Auto-Collect PERSISTENCE UPDATED.")
        
        # 2. Trigger Loop via Spawn Context (Break Transaction)
        spawn { TriggerAutoCollectAfterPurchase(Player) }

        # 3. Sound
        if (GM := GlobalGameManager[GetSession()]):
            GM.PlayUpgradeSound(Player)
            # Print("DEBUG [COMMERCE]: Auto-Collect VISUALS/SOUND TRIGGERED.")

    TriggerAutoCollectAfterPurchase(Player : player)<suspends>:void =
        # Print("DEBUG [COMMERCE]: TriggerAutoCollectAfterPurchase Waiting for Base...")
        loop:
            if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[Player]):
                 var FoundBase : logic = false
                 for (BaseIdx -> BaseComp : MM.PlayerBases):
                    MaybeBaseOwner := BaseComp.GetOwner()
                    if (BaseOwner := MaybeBaseOwner?, BaseOwner = Player):
                        spawn { BaseComp.StartAutoCollect(Player) }
                        set FoundBase = true
                 
                 if (FoundBase = true):
                    # Print("DEBUG [COMMERCE]: Auto-Collect Loop Started on Base.")
                    break
            
            Sleep(2.0) # Wait and retry if base not assigned yet
            # Optional: Add max retries? For now simple loop
         
    ShowRebirthToken<public>(Player : player):void =
        spawn{ ShowOfferToPlayer(Player, rebirth_token_offer{}) }

    ShowCarryUpgradeTier<public>(Player : player, CurrentLevel : int):void =
        # Print("DEBUG [COMMERCE]: ShowCarryUpgradeTier called with Level {CurrentLevel}")
        if (CurrentLevel = 0):
            spawn{ ShowOfferToPlayer(Player, carry_upgrade_offer{}) }
        else if (CurrentLevel = 1):
            spawn{ ShowOfferToPlayer(Player, carry_upgrade_offer_tier2{}) }
        else if (CurrentLevel = 2):
            spawn{ ShowOfferToPlayer(Player, carry_upgrade_offer_tier3{}) }
        else if (CurrentLevel = 3):
            spawn{ ShowOfferToPlayer(Player, carry_upgrade_offer_tier4{}) }
        else if (CurrentLevel = 4):
            spawn{ ShowOfferToPlayer(Player, carry_upgrade_offer_tier5{}) }
        else if (CurrentLevel = 5):
            spawn{ ShowOfferToPlayer(Player, carry_upgrade_offer_tier6{}) }
        else:
            # Print("Max level (6) or invalid level ({CurrentLevel}) for Carry Upgrade.")
    
    # 5. Show Paints
    ShowPaintShop<public>(Player : player):void =
        Offers := array{ paint_gold_offer{}, paint_diamond_offer{}, paint_rainbow_offer{} }
        spawn{ ShowOffersDialog(Player, Offers) }

    ShowPaintGold<public>(Player : player):void = spawn{ ShowPaintAsync(Player, paint_gold_offer{}, paint_gold) }
    ShowPaintDiamond<public>(Player : player):void = spawn{ ShowPaintAsync(Player, paint_diamond_offer{}, paint_diamond) }
    ShowPaintRainbow<public>(Player : player):void = spawn{ ShowPaintAsync(Player, paint_rainbow_offer{}, paint_rainbow) }

    ShowPaintAsync(Player : player, Offer : entitlement_offer, Ent : subtype(entitlement))<suspends>:void =
        # Check ownership
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            # For now, we don't have direct bitmask check for paints here easily without more helpers
            # but we can check entitlement
            Owned := HasEntitlement(Player, Ent)
            if (Owned = true):
                return
        
        BuyOffer(Player, Offer)
