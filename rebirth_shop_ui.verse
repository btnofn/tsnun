
using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { Texturs }

overlay_rebirth_shop_ui<public> := class:

    # Refs
    var Player : ?player = false
    var Manager : ?rebirth_manager_component = false
    var MyCanvas : ?canvas = false

    W_RebirthShopBG : texture_block = texture_block: # RebirthShopBG
        DefaultImage := Texturs.RebirthShopBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 1172.0,Y := 614.0}
    
    ABRebirthSize : color_block = color_block:
        DefaultColor := color{R := 1.000000, G := 1.000000, B := 1.000000}
        DefaultOpacity := 0.000000
        DefaultDesiredSize := vector2{X := 700.0,Y := 32.0}
    
    BeforeRebirthText : text_block = text_block: # BeforeRebirthText
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 2.5,Y := 1.9}}
        DefaultShadowColor := color{R := 0.024158, G := 0.006995, B := 0.000000}
        DefaultShadowOpacity := 1.000000
    
    AfterRebirthText : text_block = text_block: # AfterRebirthText
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 2.5,Y := 1.9}}
        DefaultShadowColor := color{R := 0.024158, G := 0.006995, B := 0.000000}
        DefaultShadowOpacity := 1.000000
    
    W_BeforeRebirthBG : texture_block = texture_block: # BeforeRebirthBG
        DefaultImage := Texturs.BeforeRebirthBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 452.0,Y := 100.0}

    BeforeRebirthGainText : text_block = text_block: # BeforeRebirthGainText
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 2.5,Y := 1.9}}
        DefaultShadowColor := color{R := 0.024158, G := 0.006995, B := 0.000000}
        DefaultShadowOpacity := 1.000000
    
    W_ArrowIcon : texture_block = texture_block: # ArrowIcon
        DefaultImage := Texturs.ArrowPointingRightIcon
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 60.0,Y := 60.0}
    
    W_AfterRebirthBG : texture_block = texture_block: # AfterRebirthBG
        DefaultImage := Texturs.AfterRebirthBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 452.0,Y := 100.0}
    
    AfterRebirthGainText : text_block = text_block: # AfterRebirthGainText
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 2.5,Y := 1.9}}
        DefaultShadowColor := color{R := 0.024158, G := 0.006995, B := 0.000000}
        DefaultShadowOpacity := 1.000000
    
    BlackBordersColorBlock : color_block = color_block:
        DefaultColor := color{R := 0.000000, G := 0.000000, B := 0.000000}
        DefaultOpacity := 1.000000
        DefaultDesiredSize := vector2{X := 960.0,Y := 80.0}
    
    BGColorBlock : color_block = color_block:
        DefaultColor := color{R := 0.000000, G := 0.012332, B := 0.041667}
        DefaultOpacity := 1.000000
        DefaultDesiredSize := vector2{X := 940.0,Y := 60.0}
    
    ProgressBar : color_block = color_block:
        DefaultColor := color{R := 0.000000, G := 0.745404, B := 0.830770}
        DefaultOpacity := 1.000000
        DefaultDesiredSize := vector2{X := 0.0,Y := 60.0} # Starts at 0, max 940
    
    InvisColorBlock : color_block = color_block:
        DefaultColor := color{R := 1.000000, G := 1.000000, B := 1.000000}
        DefaultOpacity := 0.040000
        DefaultDesiredSize := vector2{X := 0.0,Y := 0.0}

    ProgressBarText : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 1.0,Y := 1.0}}
        DefaultShadowColor := color{R := 0.0, G := 0.0, B := 0.0}
        DefaultShadowOpacity := 1.0
    
    W_RebirthGoldPriceSize : texture_block = texture_block: # RebirthGoldPriceSize
        DefaultImage := Texturs.RebirthButtonBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 402.0,Y := 114.0}
    
    RebirthGoldBuyButton<public> : button_quiet = button_quiet{}
    
    RebirthGoldText : text_block = text_block: # RebirthGoldText
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 5.159773,Y := 3.813901}}
        DefaultShadowColor := color{R := 0.018500, G := 0.000000, B := 0.036889}
        DefaultShadowOpacity := 1.000000
    
    W_RebirthVBPriceSize : texture_block = texture_block: # RebirthVBPriceSize
        DefaultImage := Texturs.PremiumOfferButtonBG
        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultDesiredSize := vector2{X := 402.0,Y := 114.0}
    
    RebirthVBBuyButton<public> : button_quiet = button_quiet{}
    
    RebirthVBText : text_block = text_block: # RebirthVBText
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 5.159773,Y := 3.813901}}
        DefaultShadowColor := color{R := 0.021219, G := 0.006512, B := 0.000000}
        DefaultShadowOpacity := 1.000000
    
    ExitButtonBG : color_block = color_block:
        DefaultColor := color{R := 0.500000, G := 0.000000, B := 0.000000}
        DefaultOpacity := 1.000000
        DefaultDesiredSize := vector2{X := 940.0,Y := 70.0}
    
    ExitButton<public> : button_quiet = button_quiet{}

    # Lifecycle Methods
    Init<public>(P : player, M : rebirth_manager_component):void =
        set Player = option{P}
        set Manager = option{M}
    
    Show<public>():void =
        if (P := Player?, PlayerUI := GetPlayerUI[P]):
            # Refresh will be called by Manager before Show for rebirth since it's dynamic
            MainWidget := GetOverlayglobal()
            
            MyCanvasWidget := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors{Minimum := vector2{X:=0.0, Y:=0.0}, Maximum := vector2{X:=1.0, Y:=1.0}}
                        Offsets := margin{Top:=0.0, Left:=0.0, Right:=0.0, Bottom:=0.0}
                        Widget := MainWidget
            
            PlayerUI.AddWidget(MyCanvasWidget, player_ui_slot{InputMode := ui_input_mode.All})
            set MyCanvas = option{MyCanvasWidget}

    Hide<public>():void =
        if (P := Player?, PlayerUI := GetPlayerUI[P], C := MyCanvas?):
            PlayerUI.RemoveWidget(C)
            set MyCanvas = false
            if (M := Manager?):
                M.RemoveUI(P)

    # Logic methods for dynamic updating
    Msg_Multiplier<localizes>(Val:string) : message = "X{Val}"
    Msg_Rebirth<localizes> : message = "REBIRTH"
    Msg_NotEnough<localizes> : message = "NOT ENOUGH"
    Msg_SkipRebirth<localizes> : message = "SKIP REBIRTH"
    Msg_BeforeRebirth<localizes>(Val:int) : message = "Rebirth {Val}"
    Msg_AfterRebirth<localizes>(Val:int) : message = "Rebirth {Val}"
    Msg_Progress<localizes>(Current:int, Required:int) : message = "{Current} / {Required}"

    SetTextures<public>(
        T_ShopBG : texture,
        T_BeforeBG : texture,
        T_AfterBG : texture,
        T_Arrow : texture,
        T_GoldBtn : texture,
        T_PremiumBtn : texture
    ):void =
        W_RebirthShopBG.SetImage(T_ShopBG)
        W_BeforeRebirthBG.SetImage(T_BeforeBG)
        W_AfterRebirthBG.SetImage(T_AfterBG)
        W_ArrowIcon.SetImage(T_Arrow)
        W_RebirthGoldPriceSize.SetImage(T_GoldBtn)
        W_RebirthVBPriceSize.SetImage(T_PremiumBtn)

    FormatMultiplier(Val:float):string =
        var Res : string = "1.00"
        if:
            Rounded : int = Floor[Val * 100.0 + 0.5]
            Whole : int = Floor[ (Rounded * 1.0) / 100.0 ]
        then:
            Fract : int = Rounded - (Whole * 100)
            if (Fract = 0):
                set Res = "{Whole}.00"
            else if (Fract < 10):
                set Res = "{Whole}.0{Fract}"
            else:
                set Res = "{Whole}.{Fract}"
        return Res

    UpdateUI<public>(CurrentSpeed : int, RequiredSpeed : int, CurrentRebirth : int, NextRebirth : int, CurrentMult : float, NextMult : float):void =
        
        # 1. Update Texts
        BeforeRebirthText.SetText(Msg_BeforeRebirth(CurrentRebirth))
        AfterRebirthText.SetText(Msg_AfterRebirth(NextRebirth))
        
        BeforeRebirthGainText.SetText(Msg_Multiplier(FormatMultiplier(CurrentMult)))
        AfterRebirthGainText.SetText(Msg_Multiplier(FormatMultiplier(NextMult)))

        # 2. Progress Bar
        var ProgressRatio : float = 0.0
        if (RequiredSpeed > 0):
             set ProgressRatio = (CurrentSpeed * 1.0) / (RequiredSpeed * 1.0)
        
        if (ProgressRatio > 1.0):
            set ProgressRatio = 1.0
            
        NewWidth := ProgressRatio * 940.0
        ProgressBar.SetDesiredSize(vector2{X:= NewWidth, Y:=32.0})
        ProgressBarText.SetText(Msg_Progress(CurrentSpeed, RequiredSpeed))
        
        # 3. Buttons State
        if (CurrentSpeed >= RequiredSpeed):
            RebirthGoldText.SetText(Msg_Rebirth)
            RebirthGoldBuyButton.SetEnabled(true)
        else:
            RebirthGoldText.SetText(Msg_NotEnough)
            RebirthGoldBuyButton.SetEnabled(false)

        # Premium always active
        RebirthVBText.SetText(Msg_SkipRebirth)
        RebirthVBBuyButton.SetEnabled(true)

    GetOverlayglobal<public>():overlay=
        overlay: # OverlayGlobal
            Slots := array:
                overlay_slot: # OverlaySlot_1
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Padding := margin:
                        Top := 0.0
                        Right := 0.0
                        Bottom := 0.0
                        Left := 0.0
                    Widget := overlay: # 2ndOverlay
                        Slots := array:
                            overlay_slot: # OverlaySlot_4
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Padding := margin:
                                    Top := 0.0
                                    Right := 0.0
                                    Bottom := 0.0
                                    Left := 0.0
                                Widget := stack_box: # StackBox_341
                                    Orientation := orientation.Vertical
                                    Slots := array:
                                        stack_box_slot: # StackBoxSlot_0
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Padding := margin:
                                                Top := 0.0
                                                Right := 0.0
                                                Bottom := 0.0
                                                Left := 0.0
                                            Widget := overlay: # MainShopOverlay
                                                Slots := array:
                                                    overlay_slot: # OverlaySlot_0
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Padding := margin:
                                                            Top := 0.0
                                                            Right := 0.0
                                                            Bottom := 0.0
                                                            Left := 0.0
                                                        Widget := W_RebirthShopBG
                                                    overlay_slot: # OverlaySlot_1
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Center
                                                        Padding := margin:
                                                            Top := 0.0
                                                            Right := 0.0
                                                            Bottom := 50.0
                                                            Left := 0.0
                                                        Widget := overlay: # BeforeAfterOverlay
                                                            Slots := array:
                                                                overlay_slot: # OverlaySlot_1
                                                                    HorizontalAlignment := horizontal_alignment.Left
                                                                    VerticalAlignment := vertical_alignment.Top
                                                                    Padding := margin:
                                                                        Top := 0.0
                                                                        Right := 0.0
                                                                        Bottom := 0.0
                                                                        Left := 0.0
                                                                    Widget := stack_box: # BeforeAfterStackBox
                                                                        Orientation := orientation.Vertical
                                                                        Slots := array:
                                                                            stack_box_slot: # StackBoxSlot_3
                                                                                HorizontalAlignment := horizontal_alignment.Center
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Padding := margin:
                                                                                    Top := 0.0
                                                                                    Right := 0.0
                                                                                    Bottom := 0.0
                                                                                    Left := 0.0
                                                                                Widget := overlay: # ABRebirthTextOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: # OverlaySlot_6
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := ABRebirthSize
                                                                                        overlay_slot: # OverlaySlot_3
                                                                                            HorizontalAlignment := horizontal_alignment.Left
                                                                                            VerticalAlignment := vertical_alignment.Top
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := overlay: # BeforeRebirthTextOverlay
                                                                                                Slots := array:
                                                                                                    overlay_slot: # OverlaySlot_0
                                                                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                                                                        VerticalAlignment := vertical_alignment.Fill
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 3.0
                                                                                                            Left := 20.0
                                                                                                        Widget := BeforeRebirthText
                                                                                                    
                                                                                        overlay_slot: # OverlaySlot_4
                                                                                            HorizontalAlignment := horizontal_alignment.Right
                                                                                            VerticalAlignment := vertical_alignment.Top
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := overlay: # AfterRebirthTextOverlay
                                                                                                Slots := array:
                                                                                                    overlay_slot: # OverlaySlot_1
                                                                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                                                                        VerticalAlignment := vertical_alignment.Fill
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 3.0
                                                                                                            Left := 20.0
                                                                                                        Widget := AfterRebirthText
                                                                                                    
                                                                                        
                                                                            stack_box_slot: # StackBoxSlot_0
                                                                                HorizontalAlignment := horizontal_alignment.Center
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Padding := margin:
                                                                                    Top := 0.0
                                                                                    Right := 0.0
                                                                                    Bottom := 0.0
                                                                                    Left := 0.0
                                                                                Widget := stack_box: # BAStackBox
                                                                                    Orientation := orientation.Horizontal
                                                                                    Slots := array:
                                                                                        stack_box_slot: # StackBoxSlot_0
                                                                                            HorizontalAlignment := horizontal_alignment.Left
                                                                                            VerticalAlignment := vertical_alignment.Top
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := overlay: # BeforeOverlay
                                                                                                Slots := array:
                                                                                                    overlay_slot: # OverlaySlot_0
                                                                                                        HorizontalAlignment := horizontal_alignment.Left
                                                                                                        VerticalAlignment := vertical_alignment.Top
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 0.0
                                                                                                            Left := 0.0
                                                                                                        Widget := W_BeforeRebirthBG
                                                                                                    overlay_slot: # OverlaySlot_1
                                                                                                        HorizontalAlignment := horizontal_alignment.Center
                                                                                                        VerticalAlignment := vertical_alignment.Center
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 3.0
                                                                                                            Left := 20.0
                                                                                                        Widget := BeforeRebirthGainText
                                                                                                    
                                                                                        stack_box_slot: # StackBoxSlot_1
                                                                                            HorizontalAlignment := horizontal_alignment.Left
                                                                                            VerticalAlignment := vertical_alignment.Top
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := overlay: # ArrowOverlay
                                                                                                Slots := array:
                                                                                                    overlay_slot: # OverlaySlot_0
                                                                                                        HorizontalAlignment := horizontal_alignment.Center
                                                                                                        VerticalAlignment := vertical_alignment.Center
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 0.0
                                                                                                            Left := 0.0
                                                                                                        Widget := W_ArrowIcon
                                                                                                    
                                                                                        stack_box_slot: # StackBoxSlot_3
                                                                                            HorizontalAlignment := horizontal_alignment.Left
                                                                                            VerticalAlignment := vertical_alignment.Top
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := overlay: # AfterOverlay
                                                                                                Slots := array:
                                                                                                    overlay_slot: # OverlaySlot_0
                                                                                                        HorizontalAlignment := horizontal_alignment.Left
                                                                                                        VerticalAlignment := vertical_alignment.Top
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 0.0
                                                                                                            Left := 0.0
                                                                                                        Widget := W_AfterRebirthBG
                                                                                                    overlay_slot: # OverlaySlot_1
                                                                                                        HorizontalAlignment := horizontal_alignment.Center
                                                                                                        VerticalAlignment := vertical_alignment.Center
                                                                                                        Padding := margin:
                                                                                                            Top := 0.0
                                                                                                            Right := 0.0
                                                                                                            Bottom := 3.0
                                                                                                            Left := 20.0
                                                                                                        Widget := AfterRebirthGainText
                                                                                                    
                                                                                        
                                                                            
                                                                
                                                    overlay_slot: # OverlaySlot_3
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Center
                                                        Padding := margin:
                                                            Top := 70.0
                                                            Right := 0.0
                                                            Bottom := 0.0
                                                            Left := 0.0
                                                        Widget := overlay: # ProgressBarOverlay
                                                            Slots := array:
                                                                overlay_slot: # OverlaySlot_0
                                                                    HorizontalAlignment := horizontal_alignment.Left
                                                                    VerticalAlignment := vertical_alignment.Top
                                                                    Padding := margin:
                                                                        Top := 0.0
                                                                        Right := 0.0
                                                                        Bottom := 0.0
                                                                        Left := 0.0
                                                                    Widget := BlackBordersColorBlock
                                                                overlay_slot: # OverlaySlot_2
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Padding := margin:
                                                                        Top := 0.0
                                                                        Right := 0.0
                                                                        Bottom := 0.0
                                                                        Left := 0.0
                                                                    Widget := overlay: # BGColor
                                                                        Slots := array:
                                                                            overlay_slot: # OverlaySlot_0
                                                                                HorizontalAlignment := horizontal_alignment.Center
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Padding := margin:
                                                                                    Top := 0.0
                                                                                    Right := 0.0
                                                                                    Bottom := 0.0
                                                                                    Left := 0.0
                                                                                Widget := BGColorBlock
                                                                            overlay_slot: # OverlaySlot_1
                                                                                HorizontalAlignment := horizontal_alignment.Fill
                                                                                VerticalAlignment := vertical_alignment.Fill
                                                                                Padding := margin:
                                                                                    Top := 0.0
                                                                                    Right := 0.0
                                                                                    Bottom := 0.0
                                                                                    Left := 0.0
                                                                                Widget := stack_box: # StackBox_148
                                                                                    Orientation := orientation.Horizontal
                                                                                    Slots := array:
                                                                                        stack_box_slot: # StackBoxSlot_0
                                                                                            HorizontalAlignment := horizontal_alignment.Left
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := ProgressBar
                                                                                        stack_box_slot: # StackBoxSlot_1
                                                                                            HorizontalAlignment := horizontal_alignment.Left
                                                                                            VerticalAlignment := vertical_alignment.Top
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := InvisColorBlock
                                                                                        
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Widget := ProgressBarText
                                                                
                                                    overlay_slot: # OverlaySlot_4
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Bottom
                                                        Padding := margin:
                                                            Top := 0.0
                                                            Right := 0.0
                                                            Bottom := 60.0
                                                            Left := 0.0
                                                        Widget := overlay: # BuyOverlay
                                                            Slots := array:
                                                                overlay_slot: # OverlaySlot_2
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Padding := margin:
                                                                        Top := 0.0
                                                                        Right := 0.0
                                                                        Bottom := 0.0
                                                                        Left := 0.0
                                                                    Widget := stack_box: # StackBox_242
                                                                        Orientation := orientation.Horizontal
                                                                        Slots := array:
                                                                            stack_box_slot: # StackBoxSlot_8
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Top
                                                                                Padding := margin:
                                                                                    Top := 0.0
                                                                                    Right := 0.0
                                                                                    Bottom := 0.0
                                                                                    Left := 0.0
                                                                                Widget := overlay: # RebirthGoldPriceOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: # OverlaySlot_4
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := W_RebirthGoldPriceSize
                                                                                        overlay_slot: # OverlaySlot_6
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 40.0
                                                                                            Widget := RebirthGoldText
                                                                                        overlay_slot: # OverlaySlot_1
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := RebirthGoldBuyButton

                                                                            stack_box_slot: # StackBoxSlot_9
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Top
                                                                                Padding := margin:
                                                                                    Top := 0.0
                                                                                    Right := 0.0
                                                                                    Bottom := 0.0
                                                                                    Left := 0.0
                                                                                Widget := overlay: # RebirthVBPriceOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: # OverlaySlot_0
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := W_RebirthVBPriceSize
                                                                                        overlay_slot: # OverlaySlot_3
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 40.0
                                                                                            Widget := RebirthVBText
                                                                                        overlay_slot: # OverlaySlot_1
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Padding := margin:
                                                                                                Top := 0.0
                                                                                                Right := 0.0
                                                                                                Bottom := 0.0
                                                                                                Left := 0.0
                                                                                            Widget := RebirthVBBuyButton

                                        stack_box_slot: # StackBoxSlot_1
                                            HorizontalAlignment := horizontal_alignment.Fill
                                            VerticalAlignment := vertical_alignment.Fill
                                            Padding := margin:
                                                Top := 0.0
                                                Right := 0.0
                                                Bottom := 0.0
                                                Left := 0.0
                                            Widget := overlay: # ExitOverlay
                                                Slots := array:
                                                    overlay_slot: # OverlaySlot_0
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Padding := margin:
                                                            Top := 0.0
                                                            Right := 0.0
                                                            Bottom := 0.0
                                                            Left := 0.0
                                                        Widget := ExitButtonBG
                                                    overlay_slot: # OverlaySlot_1
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Padding := margin:
                                                            Top := 0.0
                                                            Right := 0.0
                                                            Bottom := 0.0
                                                            Left := 0.0
                                                        Widget := ExitButton
