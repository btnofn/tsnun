using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/SceneGraph }

# Rebirth Manager Component
rebirth_manager_component<public> := class<final_super>(component):

    @editable
    MultiplierPerRebirth : float = 0.25

    @editable
    BaseMultiplier : float = 1.0 

    # UI Texturs (Optional - if UI needs them, maybe UI class should load them or have them passed)
    # Keeping them here for now
    @editable T_ShopBG : texture = Texturs.RebirthShopBG
    @editable T_BeforeBG : texture = Texturs.BeforeRebirthBG
    @editable T_AfterBG : texture = Texturs.AfterRebirthBG
    @editable T_Arrow : texture = Texturs.ArrowPointingRightIcon
    @editable T_GoldBtn : texture = Texturs.RebirthButtonBG
    @editable T_PremiumBtn : texture = Texturs.PremiumOfferButtonBG 

    # State
    var ActiveRebirthUIs : [player]overlay_rebirth_shop_ui = map{}

    OnBeginSimulation<override>():void =
        if (set GlobalRebirthManager[GetSession()] = Self) {}
        # Print("Rebirth Manager Component Initialized.")

    OnSimulate<override>()<suspends>:void =
        if (set GlobalRebirthManager[GetSession()] = Self) {}
        # Print("Rebirth Manager Component Simulated.")

    StartMonitoring<public>(Player:player):void =
        spawn{ MonitorPurchases(Player) }

    MonitorPurchases(Player:player)<suspends>:void =
        loop:
            Sleep(0.5)
            if (CM := GlobalCommerceManager[GetSession()]):
                CMHRT := CM.HasRebirthToken(Player)
                if (CMHRT = true):
                    CMCRT := CM.ConsumeItem(Player, rebirth_token, ?Count:=1)
                    if (CMCRT = true):
                        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
                            OldRebirths := PC.GetRebirths()
                            # Print("DEBUG [REBIRTH SKIP]: Token Consumed. Current Rebirths: {OldRebirths}")
                            
                            PC.PerformRebirth()
                            
                            NewRebirths := PC.GetRebirths()
                            # Print("DEBUG [REBIRTH SKIP]: PerformRebirth Complete. New Rebirths: {NewRebirths}")
                            
                            if (SM := GlobalSpeedManager[GetSession()]):
                                SM.ResetSpeed(Player)
                            ShowRebirthShopUI(Player)

    GetIncomeMultiplier<public>(Player : player):float =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            Rebirths := PC.GetRebirths()
            return BaseMultiplier + (Rebirths * MultiplierPerRebirth * 1.0)
        return 1.0

    GetRequiredSpeedForRebirth<public>(CurrentRebirths : int):int =
        RawCost := 40 + (CurrentRebirths * 10)
        if (RawCost > 200):
            return 200
        return RawCost

    ShowRebirthShopUI<public>(Player : player):void =
        # Print("DEBUG [REBIRTH]: ShowRebirthShopUI called for player.")
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            # Print("DEBUG [REBIRTH]: MapManager and Persistence Found.")
            CurrentSpeed := PC.GetSpeedLevel()
            CurrentRebirth := PC.GetRebirths()
            RequiredSpeed := GetRequiredSpeedForRebirth(CurrentRebirth)
            
            CurrentMult := BaseMultiplier + (CurrentRebirth * MultiplierPerRebirth * 1.0)
            NextMult := BaseMultiplier + ((CurrentRebirth + 1) * MultiplierPerRebirth * 1.0)
            
            # Check for existing UI to Refresh
            if (ExistingUI := ActiveRebirthUIs[Player]):
                # Print("DEBUG [REBIRTH]: Refreshing Existing UI.")
                ExistingUI.UpdateUI(CurrentSpeed, RequiredSpeed, CurrentRebirth, CurrentRebirth + 1, CurrentMult, NextMult)
            else:
                CreateRebirthUI(Player, PC, RequiredSpeed, CurrentSpeed, CurrentRebirth, CurrentMult, NextMult)
        else:
            # Print("ERROR [REBIRTH]: MapManager or Persistence NOT FOUND for Player.")
    
    CreateRebirthUI(Player : player, PC : persistence_component, Required : int, Current : int, NextRebirthIndex : int, CurrentMult : float, NextMult : float):void =
        # Print("DEBUG [REBIRTH]: Creating New UI...")
        if (PlayerUI := GetPlayerUI[Player]):
            # RemoveUI(Player) # Safety
            
            NewShopUI := overlay_rebirth_shop_ui{}
            NewShopUI.Init(Player, Self)
            NewShopUI.SetTextures(T_ShopBG, T_BeforeBG, T_AfterBG, T_Arrow, T_GoldBtn, T_PremiumBtn)
            NewShopUI.UpdateUI(Current, Required, NextRebirthIndex, NextRebirthIndex + 1, CurrentMult, NextMult)
            
            NewShopUI.RebirthGoldBuyButton.OnClick().Subscribe(OnConfirmRebirth)
            NewShopUI.RebirthVBBuyButton.OnClick().Subscribe(OnPremiumRebirth)
            NewShopUI.ExitButton.OnClick().Subscribe(OnCancelRebirth)

            NewShopUI.Show()
            
            if (set ActiveRebirthUIs[Player] = NewShopUI) {}
             
    OnConfirmRebirth(Msg : widget_message):void =
        Player := Msg.Player
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            CurrentSpeed := PC.GetSpeedLevel()
            CurrentRebirths := PC.GetRebirths()
            Required := GetRequiredSpeedForRebirth(CurrentRebirths)
            
            if (CurrentSpeed >= Required):
                PC.PerformRebirth()
                
                # Apply Physical Reset
                if (SM := GlobalSpeedManager[GetSession()]):
                    SM.ResetSpeed(Player)
                
                ShowRebirthShopUI(Player)
            else:
                if (GM := GlobalGameManager[GetSession()]):
                    GM.HUDManager.ShowError(Player, "SPEED TOO LOW")

    OnPremiumRebirth(Msg : widget_message):void =
        Player := Msg.Player
        spawn{ HandlePremiumRebirth(Player) }

    HandlePremiumRebirth(Player : player)<suspends>:void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?, CM := GlobalCommerceManager[GetSession()]):
            HasToken := CM.HasRebirthToken(Player)
            
            if (HasToken = true):
                PC.PerformRebirth()
                
                # Apply Physical Reset
                if (SM := GlobalSpeedManager[GetSession()]):
                    SM.ResetSpeed(Player)
                
                ShowRebirthShopUI(Player)
            else:
                CM.ShowRebirthToken(Player)
                
    OnCancelRebirth(Msg : widget_message):void =
        RemoveUI(Msg.Player)

    RemoveUI(Player : player):void =
        if (UI := ActiveRebirthUIs[Player]):
            UI.Hide()
            
            var NewMap : [player]overlay_rebirth_shop_ui = map{}
            for (Key -> Val : ActiveRebirthUIs, Key <> Player):
                if (set NewMap[Key] = Val) {}
            set ActiveRebirthUIs = NewMap
