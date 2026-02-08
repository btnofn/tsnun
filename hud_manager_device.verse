using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Fortnite.com/UI }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Helpers for localization
# Module-level constant avoids "Divergent calls" in data member initialization
DefaultZero<localizes>:message = "0"
Localize<localizes>(S:string):message = "{S}"

# 2. Manager Device
hud_manager<public> := class:

    # State
    var PlayerWidgets : [player]WBP.WB_MainUI = map{}

    # OnBegin removed (Managed by GameManager)
    
    # Called by GameManager
    Init(Player : player):void =
        CreateHUD(Player)

    # Brute Force Refresh Logic
    CreateHUD<public>(Player : player):void =
        if (PlayerUI := GetPlayerUI[Player]):
            # 1. Remove Existing
            if (ExistingWidget := PlayerWidgets[Player]):
                PlayerUI.RemoveWidget(ExistingWidget)
                # Print("HUD: Removed existing widget for player")
            
            # 2. Create New
            NewWidget := WBP.WB_MainUI{}
            
            # 3. Add to UI
            PlayerUI.AddWidget(NewWidget, player_ui_slot{InputMode := ui_input_mode.None})
            
            # 4. Store
            if (set PlayerWidgets[Player] = NewWidget) {}
            # Print("HUD: Created WB_MainUI for player")
            
            # 5. Initial Update (Reset to 0)
            UpdateGold(Player, 0)
            UpdateSpeed(Player, 0)
            UpdateRebirths(Player, 0)

    # Update Methods
    UpdateGold<public>(Player : player, Amount : int):void =
        if (Widget := PlayerWidgets[Player]):
            Formatted := FormatLargeNumber(Amount * 1.0, 1, "$", "")
            set Widget.MoneyValue = Localize(Formatted)
            # Print("DEBUG [HUD]: Gold Updated to {Amount}")
        else:
            # Print("Didnt get Widget for player")
            
    UpdateSpeed<public>(Player : player, Level : int):void =
        if (Widget := PlayerWidgets[Player]):
            Formatted := FormatLargeNumber(Level * 1.0, 0, "", "")
            set Widget.SpeedValue = Localize(Formatted)
            # Print("DEBUG [HUD]: Speed Updated to {Level}")
            
    UpdateRebirths<public>(Player : player, Count : int):void =
        if (Widget := PlayerWidgets[Player]):
            Formatted := FormatLargeNumber(Count * 1.0, 0, "", "")
            set Widget.RebirthValue = Localize(Formatted)
            # Print("DEBUG [HUD]: Rebirth Updated to {Count}")

    UpdateCarry<public>(Player : player, Count : int):void =
        if (Widget := PlayerWidgets[Player]):
            Formatted := FormatLargeNumber(Count * 1.0, 0, "", "")
            set Widget.CarryValue = Localize(Formatted)
            # Print("DEBUG [HUD]: Carry Updated to {Count}")

    UpdateVIP<public>(Player : player, Status : logic):void =
        if (Widget := PlayerWidgets[Player]):
            Before := if (Widget.VIPLogic?) then "TRUE" else "FALSE"
            After := if (Widget.VIPLogic?) then "TRUE" else "FALSE"
            set Widget.VIPLogic = Status
            # Print("DEBUG [HUD]: VIP Status Transition: {Before} -> {After} (Expected: {if (Status?) then "TRUE" else "FALSE"})")
        else:
            # Print("DEBUG [HUD]: ⚠️ ERROR: UpdateVIP failed - No Widget for player.")

    UpdateEventHUD<public>(Player : player, Text : string, Icon : texture):void =
        if (Widget := PlayerWidgets[Player]):
            set Widget.EventText = Localize(Text)
            set Widget.EventIcon = Icon 

    UpdateEventText<public>(Player : player, Text : string):void =
        if (Widget := PlayerWidgets[Player]):
            set Widget.EventText = Localize(Text)

    # --- Error Toast System ---
    ShowError<public>(Player : player, MessageText : string):void =
        if (PlayerUI := GetPlayerUI[Player]):
            # Create Transient Widget
            Widget := WBP.WBP_ErrorUI{}
            set Widget.ErrorMessage = Localize(MessageText)
            
            # Add with High Z-Order (10) to be on top
            PlayerUI.AddWidget(Widget, player_ui_slot{InputMode := ui_input_mode.None, ZOrder := 10})
            
            # Start Animation Lifecycle
            spawn{ AnimateError(Player, PlayerUI, Widget) }
            # Print("DEBUG [HUD]: ShowError '{MessageText}'")

    AnimateError(Player : player, PUI : player_ui, Widget : WBP.WBP_ErrorUI)<suspends>:void =
        # 1. Trigger Show Animation
        set Widget.AnimationFloat = 1.0
        
        # 2. Hold for 1 second
        Sleep(1.0)
        
        # 3. Trigger Hide Animation (Reset)
        set Widget.AnimationFloat = 0.0
        
        # 4. Short wait for blend out/logic
        Sleep(0.1) # Increased slightly from 0.01 to ensure visibility of change if interpolated
        
        # 5. Cleanup
        PUI.RemoveWidget(Widget)
