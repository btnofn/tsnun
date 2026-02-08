using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/SceneGraph }

# Carry Manager Component
carry_manager_component<public> := class<final_super>(component):

    # Config Costs
    @editable
    CarryUpgradeCosts : []int = array{1000000, 10000000, 100000000, 1000000000, 10000000000, 100000000000}

    # State
    var ActiveUI : [player]carry_shop_ui = map{}

    OnBeginSimulation<override>():void =
        if (set GlobalCarryManager[GetSession()] = Self) {}
        # Print("Carry Manager Component Initialized.")

    OnSimulate<override>()<suspends>:void =
        if (set GlobalCarryManager[GetSession()] = Self) {}

    ShowCarryShopUI<public>(Player : player):void =
        RemoveUI(Player)
        
        NewUI := carry_shop_ui{}
        NewUI.Init(Player, Self)
        NewUI.Show()
        
        if (set ActiveUI[Player] = NewUI) {}
        # Print("Carry Shop UI Requested.")
        
    RemoveUI<public>(Player : player):void =
        if (Existing := ActiveUI[Player]):
            Existing.Hide()
            var NewMap : [player]carry_shop_ui = map{}
            for (K->V : ActiveUI, K <> Player):
                if (set NewMap[K] = V) {}
            set ActiveUI = NewMap

    GetUpgradeCost<public>(CurrentLevel : int)<decides><transacts>:int =
        CarryUpgradeCosts[CurrentLevel]

    # Gold Purchase
    AttemptUpgrade(Player : player):void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            CurrentLevel := PC.GetCarryCapacityLevel()
            if (Cost := CarryUpgradeCosts[CurrentLevel]):
                TxResults := PC.RemoveGold(Cost)
                if (TxResults = true):
                    UpgradeCapacity(Player)
                else:
                    if (GM := GlobalGameManager[GetSession()]):
                        GM.HUDManager.ShowError(Player, "NOT ENOUGH GOLD")

    UpgradeCapacity(Player : player):void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            OldLevel := PC.GetCarryCapacityLevel()
            PC.SetCarryCapacityLevel(OldLevel + 1)
            # Refresh UI
            if (UI := ActiveUI[Player]):
                UI.Refresh()

            if (GM := GlobalGameManager[GetSession()], Agent := agent[Player]):
                GM.PlayUpgradeSound(Agent)

    # VBucks Monitoring
    StartMonitoring<public>(Player:player):void =
        spawn{ MonitorPurchases(Player) }

    MonitorPurchases(Player:player)<suspends>:void =
        loop:
            Sleep(0.5)
            if (CM := GlobalCommerceManager[GetSession()]):
                # Tier 1
                Count1 := CM.GetEntitlementCount(Player, carry_upgrade_1)
                if (Count1 > 0):
                    Result1 := CM.ConsumeItem(Player, carry_upgrade_1, ?Count:=1)
                    if (Result1 = true):
                        UpgradeCapacity(Player)
                
                # Tier 2
                Count2 := CM.GetEntitlementCount(Player, carry_upgrade_2)
                if (Count2 > 0):
                    Result2 := CM.ConsumeItem(Player, carry_upgrade_2, ?Count:=1)
                    if (Result2 = true):
                        UpgradeCapacity(Player)

                # Tier 3
                Count3 := CM.GetEntitlementCount(Player, carry_upgrade_3)
                if (Count3 > 0):
                    Result3 := CM.ConsumeItem(Player, carry_upgrade_3, ?Count:=1)
                    if (Result3 = true):
                        UpgradeCapacity(Player)
                
                # Tier 4
                Count4 := CM.GetEntitlementCount(Player, carry_upgrade_4)
                if (Count4 > 0):
                     Result4 := CM.ConsumeItem(Player, carry_upgrade_4, ?Count:=1)
                     if (Result4 = true):
                        UpgradeCapacity(Player)
                
                # Tier 5
                Count5 := CM.GetEntitlementCount(Player, carry_upgrade_5)
                if (Count5 > 0):
                     Result5 := CM.ConsumeItem(Player, carry_upgrade_5, ?Count:=1)
                     if (Result5 = true):
                        UpgradeCapacity(Player)
                
                # Tier 6
                Count6 := CM.GetEntitlementCount(Player, carry_upgrade_6)
                if (Count6 > 0):
                     Result6 := CM.ConsumeItem(Player, carry_upgrade_6, ?Count:=1)
                     if (Result6 = true):
                        UpgradeCapacity(Player)
