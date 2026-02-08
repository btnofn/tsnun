using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { Texturs }


# Complete Speed Shop UI - Exact UMG Translation
speed_shop_ui<public> := class:

    # References
    var Player : ?player = false
    var Manager : ?speed_manager_component = false
    var MyCanvas : ?canvas = false

    # Widget References (initialized with styles)
    var SpeedLevelBefore : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var SpeedLevelAfter : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var Plus1SpeedGoldPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.000000, G := 0.656250, B := 0.000000}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    var Plus1SpeedVBPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.031781, G := 0.769002, B := 0.776042}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    var Plus5SpeedLevelBefore : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var Plus5SpeedLevelAfter : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var Plus5SpeedGoldPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.000000, G := 0.656250, B := 0.000000}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    var Plus5SpeedVBPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.031781, G := 0.769002, B := 0.776042}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    var Plus10SpeedLevelBefore : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var Plus10SpeedLevelAfter : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var Plus10SpeedGoldPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.000000, G := 0.656250, B := 0.000000}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    var Plus10SpeedVBPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.031781, G := 0.769002, B := 0.776042}
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    # Buttons
    var Plus1SpeedGoldButton : button_quiet = button_quiet{}
    var Plus1SpeedVBButton : button_quiet = button_quiet{}
    var Plus5SpeedGoldButton : button_quiet = button_quiet{}
    var Plus5SpeedVBButton : button_quiet = button_quiet{}
    var Plus10SpeedGoldButton : button_quiet = button_quiet{}
    var Plus10SpeedVBButton : button_quiet = button_quiet{}
    var ExitButton : button_quiet = button_quiet{}

    Init<public>(P : player, M : speed_manager_component):void =
        set Player = option{P}
        set Manager = option{M}
        
        # Subscribe button events
        Plus1SpeedGoldButton.OnClick().Subscribe(OnPlus1GoldClick)
        Plus1SpeedVBButton.OnClick().Subscribe(OnPlus1VBClick)
        Plus5SpeedGoldButton.OnClick().Subscribe(OnPlus5GoldClick)
        Plus5SpeedVBButton.OnClick().Subscribe(OnPlus5VBClick)
        Plus10SpeedGoldButton.OnClick().Subscribe(OnPlus10GoldClick)
        Plus10SpeedVBButton.OnClick().Subscribe(OnPlus10VBClick)
        ExitButton.OnClick().Subscribe(OnExitClick)
    
    Show<public>():void =
        if (P := Player?, PlayerUI := GetPlayerUI[P]):
            Refresh()
            MainOverlay := GetOverlayglobal()
            
            MyCanvasWidget := canvas:
                Slots := array:
                        canvas_slot:
                            Anchors := anchors{Minimum := vector2{X:=0.5, Y:=0.5}, Maximum := vector2{X:=0.5, Y:=0.5}}
                            Offsets := margin{Top:=0.0, Left:=0.0, Right:=0.0, Bottom:=0.0}
                            Alignment := vector2{X:=0.5, Y:=0.5}
                            SizeToContent := true
                            Widget := MainOverlay
                        
            PlayerUI.AddWidget(MyCanvasWidget, player_ui_slot{InputMode := ui_input_mode.All})
            set MyCanvas = option{MyCanvasWidget}
            ExitButton.SetText(StringToMessage("X"))
               
    Hide<public>():void =
        if (P := Player?, PlayerUI := GetPlayerUI[P], C := MyCanvas?):
            PlayerUI.RemoveWidget(C)
            set MyCanvas = false

    Msg_Plus1Speed<localizes>:message = "+1 Speed"
    Msg_Plus5Speed<localizes>:message = "+5 Speed"
    Msg_Plus10Speed<localizes>:message = "+10 Speed"

    Refresh<public>():void =
          if (P := Player?, M := Manager?, MM := GetGlobalMapManager()?, C := MM.ActiveControllers[P]):
               CurrentLevel := C.GetSpeedLevel()
               
               # Update +1 Speed Preview
               SpeedLevelBefore.SetText(Msg_SpeedLevel(CurrentLevel))
               SpeedLevelAfter.SetText(Msg_SpeedLevel(CurrentLevel + 1))
               Plus1Cost := CalculateLevelCost(M, CurrentLevel, 1)
               Plus1SpeedGoldPrice.SetText(StringToMessage(FormatPrice(Plus1Cost)))
               Plus1SpeedVBPrice.SetText(Msg_VB(50))
               
               # Update +5 Speed Preview
               Plus5SpeedLevelBefore.SetText(Msg_SpeedLevel(CurrentLevel))
               Plus5SpeedLevelAfter.SetText(Msg_SpeedLevel(CurrentLevel + 5))
               Plus5Cost := CalculateLevelCost(M, CurrentLevel, 5)
               Plus5SpeedGoldPrice.SetText(StringToMessage(FormatPrice(Plus5Cost)))
               Plus5SpeedVBPrice.SetText(Msg_VB(200))
               
               # Update +10 Speed Preview
               Plus10SpeedLevelBefore.SetText(Msg_SpeedLevel(CurrentLevel))
               Plus10SpeedLevelAfter.SetText(Msg_SpeedLevel(CurrentLevel + 10))
               Plus10Cost := CalculateLevelCost(M, CurrentLevel, 10)
               Plus10SpeedGoldPrice.SetText(StringToMessage(FormatPrice(Plus10Cost)))
               Plus10SpeedVBPrice.SetText(Msg_VB(350))
               
    CalculateLevelCost(M : speed_manager_component, CurrentIdx : int, Jump : int):int =
        TargetIdx := CurrentIdx + Jump
        var TotalPrice : int = 0
        
        for (I := CurrentIdx + 1..TargetIdx):
            set TotalPrice += M.GetUpgradeCost(I)
        return TotalPrice
        
    FormatPrice(Amount : int):string =
        return FormatLargeNumber(Amount * 1.0, 1, "", "")
        
    Msg_SpeedLevel<localizes>(Level : int):message = "{Level}"
    Msg_VB<localizes>(Amount : int):message = "{Amount} VBucks"

    # Button Handlers
    OnPlus1GoldClick(Msg : widget_message):void =
        PurchaseWithGold(1)
        
    OnPlus1VBClick(Msg : widget_message):void =
        PurchaseWithVBucks(1, 50)
        
    OnPlus5GoldClick(Msg : widget_message):void =
        PurchaseWithGold(5)
        
    OnPlus5VBClick(Msg : widget_message):void =
        PurchaseWithVBucks(5, 200)
        
    OnPlus10GoldClick(Msg : widget_message):void =
        PurchaseWithGold(10)
        
    OnPlus10VBClick(Msg : widget_message):void =
        PurchaseWithVBucks(10, 350)
        
    OnExitClick(Msg : widget_message):void =
        Hide()
        
    PurchaseWithGold(LevelJump : int):void =
        if (P := Player?, M := Manager?, MM := GetGlobalMapManager()?, C := MM.ActiveControllers[P]):
            CurrentLevel := C.GetSpeedLevel()
            Cost := CalculateLevelCost(M, CurrentLevel, LevelJump)
            CGG := C.GetGold()
            if (CGG >= Cost):
                C.RemoveGold(Cost)
                NewLevel := CurrentLevel + LevelJump
                C.SetSpeedLevel(NewLevel)
                M.ApplySpeed(P, NewLevel)
                Refresh()
                # Print("DEBUG [SpeedShop]: Purchased +{LevelJump} Speed for {Cost} Gold")
            else:
                # Print("DEBUG [SpeedShop]: Not enough Gold! Need {Cost}")
                if (GGM := GlobalGameManager[GetSession()]):
                     GGM.HUDManager.ShowError(P, "NOT ENOUGH GOLD")
                    
    PurchaseWithVBucks(LevelJump : int, VBCost : int):void =
        if (P := Player?, M := Manager?, CM := GlobalCommerceManager[GetSession()]):
            if (LevelJump = 1):
                CM.ShowSpeed1(P)
            else if (LevelJump = 5):
                CM.ShowSpeed5(P)
            else if (LevelJump = 10):
                CM.ShowSpeed10(P)
            
    GetOverlayglobal():overlay=
        overlay:
            Slots := array:
                overlay_slot:
                        HorizontalAlignment := horizontal_alignment.Fill
                        VerticalAlignment := vertical_alignment.Fill
                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                        Widget := overlay:
                            Slots := array:
                                overlay_slot:
                                    HorizontalAlignment := horizontal_alignment.Center
                                    VerticalAlignment := vertical_alignment.Center
                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                    Widget := stack_box:
                                            Orientation := orientation.Horizontal
                                            Slots := array:
                                                stack_box_slot:
                                                    HorizontalAlignment := horizontal_alignment.Center
                                                    VerticalAlignment := vertical_alignment.Center
                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                    Widget := overlay:
                                                        Slots := array:
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                                    Widget := texture_block:
                                                                        DefaultImage := Texturs.SpeedShopBG
                                                                        DefaultDesiredSize := vector2{X := 946.0, Y := 660.0}
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Bottom
                                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 40.0, Left := 0.0}
                                                                    Widget := CreateSpeedOffersStack()
                                                stack_box_slot:
                                                    HorizontalAlignment := horizontal_alignment.Left
                                                    VerticalAlignment := vertical_alignment.Top
                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                    Widget := CreateExitButton()
                                        
    CreateSpeedOffersStack():widget =
        stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                    Widget := CreatePlus1SpeedOverlay()
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                    Widget := CreatePlus5SpeedOverlay()
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                    Widget := CreatePlus10SpeedOverlay()
                    
    CreatePlus1SpeedOverlay():widget =
        # Removed re-initialization of member widgets
        
        overlay:
            Slots := array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := texture_block:
                        DefaultImage := Texturs.Speed1BG
                        DefaultDesiredSize := vector2{X := 870.0, Y := 150.0}
                        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 150.0}
                    Widget := text_block:
                        DefaultText := Msg_Plus1Speed
                        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
                        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
                        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
                        DefaultShadowOpacity := 1.0
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 80.0}
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := color_block:
                                    DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                    DefaultOpacity := 0.0
                                    DefaultDesiredSize := vector2{X := 260.0, Y := 32.0}
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Center
                                Widget := SpeedLevelBefore
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Center
                                Widget := SpeedLevelAfter
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 22.0, Bottom := 0.0, Left := 0.0}
                    Widget := stack_box:
                        Orientation := orientation.Vertical
                        Slots := array:
                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay:
                                    Slots := array:
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := color_block:
                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                DefaultOpacity := 1.0
                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := Plus1SpeedGoldPrice
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := Plus1SpeedGoldButton
                                            
                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay:
                                    Slots := array:
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := color_block:
                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                DefaultOpacity := 1.0
                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := Plus1SpeedVBPrice
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := Plus1SpeedVBButton
                                            
    CreatePlus5SpeedOverlay():widget =
        # Removed re-initialization of member widgets
        
        overlay:
            Slots := array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := texture_block:
                        DefaultImage := Texturs.Speed5BG
                        DefaultDesiredSize := vector2{X := 870.0, Y := 150.0}
                        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 150.0}
                    Widget := text_block:
                        DefaultText := Msg_Plus5Speed
                        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
                        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
                        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
                        DefaultShadowOpacity := 1.0
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 80.0}
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := color_block:
                                    DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                    DefaultOpacity := 0.0
                                    DefaultDesiredSize := vector2{X := 260.0, Y := 32.0}
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Center
                                Widget := Plus5SpeedLevelBefore
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Center
                                Widget := Plus5SpeedLevelAfter

                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 22.0, Bottom := 0.0, Left := 0.0}
                    Widget := stack_box:
                        Orientation := orientation.Vertical
                        Slots := array:
                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay:
                                    Slots := array:
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := color_block:
                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                DefaultOpacity := 1.0
                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := Plus5SpeedGoldPrice
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := Plus5SpeedGoldButton

                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay:
                                    Slots := array:
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := color_block:
                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                DefaultOpacity := 1.0
                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := Plus5SpeedVBPrice
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := Plus5SpeedVBButton
                                            
    CreatePlus10SpeedOverlay():widget =
        # Removed re-initialization of member widgets
        
        overlay:
            Slots := array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := texture_block:
                        DefaultImage := Texturs.Speed10BG
                        DefaultDesiredSize := vector2{X := 870.0, Y := 150.0}
                        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 150.0}
                    Widget := text_block:
                        DefaultText := Msg_Plus10Speed
                        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
                        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
                        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
                        DefaultShadowOpacity := 1.0
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 80.0}
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := color_block:
                                    DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                    DefaultOpacity := 0.0
                                    DefaultDesiredSize := vector2{X := 260.0, Y := 32.0}
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Center
                                Widget := Plus10SpeedLevelBefore
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Center
                                Widget := Plus10SpeedLevelAfter
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 22.0, Bottom := 0.0, Left := 0.0}
                    Widget := stack_box:
                        Orientation := orientation.Vertical
                        Slots := array:
                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay:
                                    Slots := array:
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := color_block:
                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                DefaultOpacity := 1.0
                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := Plus10SpeedGoldPrice
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := Plus10SpeedGoldButton
                                        
                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := overlay:
                                    Slots := array:
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := color_block:
                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                DefaultOpacity := 1.0
                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := Plus10SpeedVBPrice
                                        overlay_slot:
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Widget := Plus10SpeedVBButton
                                            
    CreateExitButton():widget =
        # ExitButton already initialized
        
        overlay:
            Slots := array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                    Widget := color_block:
                        DefaultColor := color{R := 1.0, G := 0.005, B := 0.005}
                        DefaultOpacity := 1.0
                        DefaultDesiredSize := vector2{X := 100.0, Y := 660.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                    Widget := ExitButton
