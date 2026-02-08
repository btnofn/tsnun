
using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { Texturs }

# Localized Messages
Msg_Retrieve<localizes>() : message = "RETRIEVE"
Msg_Sell<localizes>(Str : string) : message = "SELL FOR ${Str}"
Msg_Exit<localizes>() : message = "EXIT"
Msg_Upgrade<localizes>(Lvl : int, Str : string) : message = "UPGRADE TO LVL {Lvl} :\n${Str}"

# Public API - Called by Components
ShowBrainrotManagementUI<public>(Player : player, Slot : brainrot_slot_component):void =
    # Clean up old session if exists
    RemoveBrainrotManagementUI(Player)
    
    if (GM := GetGlobalGameManager()?, MM := GetGlobalMapManager()?):
        # Create new session
        NewSession := management_session{ OwningPlayer := Player, TargetSlot := Slot }
        NewSession.BuildAndShow()
        
        if (set GM.ActiveManagementSessions[Player] = NewSession) {}

RemoveBrainrotManagementUI<public>(Player : player):void =
    if (GM := GetGlobalGameManager()?):
        if (Session := GM.ActiveManagementSessions[Player]):
            Session.Dispose()

# High-Fidelity UI Design from UMG Translation
mainoverlay_ui := class:
    # Textures sourced from Texturs module
    ManageBG_Block : texture_block = texture_block: 
        DefaultImage := Texturs.ManageBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 700.0, Y := 750.0}
    
    LevelUpBG_Block : texture_block = texture_block: 
        DefaultImage := Texturs.ManageSellBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 600.0, Y := 125.0}
    
    LevelUpButton : button_quiet = button_quiet{}
    
    RetrieveBG_Block : texture_block = texture_block: 
        DefaultImage := Texturs.ManageRetrieveBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 600.0, Y := 125.0}
    
    RetrieveButton : button_quiet = button_quiet{}
    
    SellBG_Block : texture_block = texture_block: 
        DefaultImage := Texturs.ManageSellBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 600.0, Y := 125.0}
    
    SellButton : button_quiet = button_quiet{}
    
    ExitBG_Block : texture_block = texture_block: 
        DefaultImage := Texturs.ManageExitBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 350.0, Y := 76.0}
    
    ExitButton : button_quiet = button_quiet{}

    # Text Blocks for Labels
    LevelUpText : text_block = text_block{ DefaultTextColor := NamedColors.White, DefaultTextSize := 32.0, DefaultJustification := text_justification.Center  }
    RetrieveText : text_block = text_block{ DefaultTextColor := NamedColors.White, DefaultTextSize := 32.0, DefaultJustification := text_justification.Center  }
    SellText : text_block = text_block{ DefaultTextColor := NamedColors.White, DefaultTextSize := 32.0, DefaultJustification := text_justification.Center  }
    ExitText : text_block = text_block{ DefaultTextColor := NamedColors.White, DefaultTextSize := 32.0, DefaultJustification := text_justification.Center }

    GetMainoverlay():overlay=
        overlay: # MainOverlay
            Slots := array:
                overlay_slot: # OverlaySlot_0
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := overlay: # SecondOverlay
                        Slots := array:
                            overlay_slot: # OverlaySlot_0
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay: # MainUIOverlay
                                    Slots := array:
                                        overlay_slot: # OverlaySlot_0
                                            HorizontalAlignment := horizontal_alignment.Left
                                            VerticalAlignment := vertical_alignment.Top
                                            Widget := ManageBG_Block
                                        overlay_slot: # OverlaySlot_1
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Bottom
                                            Padding := margin{Bottom := 35.0}
                                            Widget := overlay: # ManagementOverlay
                                                Slots := array:
                                                    overlay_slot: # OverlaySlot_2
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Center
                                                        Widget := stack_box: # MiddleStackBox
                                                            Orientation := orientation.Vertical
                                                            Slots := array:
                                                                stack_box_slot: # StackBoxSlot_0
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Widget := stack_box: # ManageButtonsStackBox
                                                                        Orientation := orientation.Vertical
                                                                        Slots := array:
                                                                            stack_box_slot: # StackBoxSlot_0
                                                                                HorizontalAlignment := horizontal_alignment.Center
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Padding := margin{Top := 15.0, Right := 15.0, Bottom := 15.0, Left := 15.0}
                                                                                Widget := overlay: # LevelUpOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: 
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := LevelUpBG_Block
                                                                                        overlay_slot: # Label Slot
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := LevelUpText
                                                                                        overlay_slot: 
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := LevelUpButton
                                                                                        
                                                                            stack_box_slot: # StackBoxSlot_2
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Top
                                                                                Padding := margin{Top := 15.0, Right := 15.0, Bottom := 15.0, Left := 15.0}
                                                                                Widget := overlay: # RetrieveUpOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: 
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := RetrieveBG_Block
                                                                                        overlay_slot: # Label Slot
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := RetrieveText
                                                                                        overlay_slot: 
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := RetrieveButton
                                                                                        
                                                                            stack_box_slot: # StackBoxSlot_3
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Top
                                                                                Padding := margin{Top := 15.0, Right := 15.0, Bottom := 15.0, Left := 15.0}
                                                                                Widget := overlay: # SellOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: 
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := SellBG_Block
                                                                                        overlay_slot: # Label Slot
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := SellText
                                                                                        overlay_slot: 
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := SellButton

                                                                                        
                                                                            
                                                                stack_box_slot: # StackBoxSlot_1
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Padding := margin{Top := 5.0, Right := 5.0, Bottom := 5.0, Left := 5.0}
                                                                    Widget := overlay: # ExitOverlay
                                                                        Slots := array:
                                                                            overlay_slot: 
                                                                                HorizontalAlignment := horizontal_alignment.Fill
                                                                                VerticalAlignment := vertical_alignment.Fill
                                                                                Widget := ExitBG_Block
                                                                            overlay_slot: # Label Slot
                                                                                HorizontalAlignment := horizontal_alignment.Center
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Widget := ExitText
                                                                            overlay_slot: 
                                                                                HorizontalAlignment := horizontal_alignment.Fill
                                                                                VerticalAlignment := vertical_alignment.Fill
                                                                                Widget := ExitButton


# Transient Session Class (Holds Context)
management_session := class:
    OwningPlayer : player
    TargetSlot : brainrot_slot_component
    
    # UI Elements (Keep reference to dispose properly if needed)
    var Canvas : ?canvas = false
    
    BuildAndShow():void =
        if (PlayerUI := GetPlayerUI[OwningPlayer]):
            NewCanvas := CreateCanvas()
            PlayerUI.AddWidget(NewCanvas, player_ui_slot{InputMode := ui_input_mode.All})
            set Canvas = option{NewCanvas}
             
    Dispose():void =
        if (PlayerUI := GetPlayerUI[OwningPlayer], MyCanvas := Canvas?):
            PlayerUI.RemoveWidget(MyCanvas)
            set Canvas = false

    CreateCanvas():canvas =
        UI := mainoverlay_ui{}
        
        # Initialize Labels
        UI.RetrieveText.SetText(Msg_Retrieve())
        UI.ExitText.SetText(Msg_Exit())
        
        # Formatted Sell Price
        SellPrice := TargetSlot.GetSellPrice() * 1.0
        FormattedSell := FormatLargeNumber(SellPrice, 1, "", "")
        UI.SellText.SetText(Msg_Sell(FormattedSell))
        
        # Dynamic Upgrade Info
        NextLvl := TargetSlot.BrainrotLevel + 1
        UpgradeCost := TargetSlot.GetUpgradeCost()
        FormattedUpgrade := FormatLargeNumber(UpgradeCost, 1, "", "")
        UI.LevelUpText.SetText(Msg_Upgrade(NextLvl, FormattedUpgrade))

        # Handlers
        UI.LevelUpButton.OnClick().Subscribe(OnUpgradeClicked)
        UI.RetrieveButton.OnClick().Subscribe(OnRetrieveClicked)
        UI.SellButton.OnClick().Subscribe(OnSellClicked)
        UI.ExitButton.OnClick().Subscribe(OnCancelClicked)
        
        return canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X:=0.5, Y:=0.5}, Maximum := vector2{X:=0.5, Y:=0.5}}
                    Alignment := vector2{X:=0.5, Y:=0.5}
                    Widget := UI.GetMainoverlay()

    OnUpgradeClicked(Msg : widget_message):void =
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[OwningPlayer]):
            TargetSlot.UpgradeBrainrot(Controller)
            # Re-show or update UI might be needed, but usually we just close or wait for logic refresh.
            # For now, close as per previous version.
            RemoveBrainrotManagementUI(OwningPlayer)
        
    OnRetrieveClicked(Msg : widget_message):void =
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[OwningPlayer]):
            TargetSlot.RetrieveBrainrot(Controller)
            RemoveBrainrotManagementUI(OwningPlayer)

    OnSellClicked(Msg : widget_message):void =
        if (MM := GetGlobalMapManager()?, Controller := MM.ActiveControllers[OwningPlayer]):
            TargetSlot.SellBrainrot(Controller)
            RemoveBrainrotManagementUI(OwningPlayer)
             
    OnCancelClicked(Msg : widget_message):void =
        RemoveBrainrotManagementUI(OwningPlayer)
