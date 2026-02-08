using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { Texturs }

# Complete Carry Shop UI - Exact UMG Translation
carry_shop_ui<public> := class:
    
    # References
    var Player : ?player = false
    var Manager : ?carry_manager_component = false
    var MyCanvas : ?canvas = false
    
    # Widget References (initialized with styles from UMG)
    var Plus1Carry : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var CarryLevelBefore : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var CarryLevelAfter : text_block = text_block:
        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 0.010330, G := 0.010330, B := 0.010330}
        DefaultShadowOpacity := 1.0

    var Plus1CarryGoldPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.000000, G := 0.656250, B := 0.000000}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0

    var Plus1CarryVBPrice : text_block = text_block:
        DefaultTextColor := color{R := 0.031781, G := 0.769002, B := 0.776042}
        DefaultTextOpacity := 1.0
        DefaultShadowOffset := option{vector2{X := 0.0, Y := 0.0}}
        DefaultShadowColor := color{R := 1.0, G := 1.0, B := 1.0}
        DefaultShadowOpacity := 1.0
        
    # Buttons
    var Plus1CarryGoldBuyButton : button_quiet = button_quiet{}
    var Plus1CarryVBBuyButton : button_quiet = button_quiet{}
    var ExitButton : button_quiet = button_quiet{}
    
    # Messages
    Msg_Plus1Carry<localizes> : message = "+1 Carry" # Inferred text
    Msg_VB<localizes>(Amount : int):message = "{Amount} VBucks"
    
    Init<public>(P : player, M : carry_manager_component):void =
        set Player = option{P}
        set Manager = option{M}
        
        Plus1CarryGoldBuyButton.OnClick().Subscribe(OnBuyGoldClick)
        Plus1CarryVBBuyButton.OnClick().Subscribe(OnBuyVBClick)
        ExitButton.OnClick().Subscribe(OnExitClick)
        
    Show<public>():void =
        if (P := Player?, PlayerUI := GetPlayerUI[P]):
            Refresh()
            MainOverlay := GetOverlayglobal()
            
            MyCanvasWidget := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors{Minimum := vector2{X:=0.5, Y:=0.5}, Maximum := vector2{X:=0.5, Y:=0.5}}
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
            
    Refresh<public>():void =
        if (P := Player?, M := Manager?, MM := GetGlobalMapManager()?, C := MM.ActiveControllers[P]):
            CurrentLevel := C.GetCarryCapacityLevel()
            
            # Use StringToMessage from ui_utils
            Plus1Carry.SetText(Msg_Plus1Carry)
            CarryLevelBefore.SetText(StringToMessage("{CurrentLevel}"))
            CarryLevelAfter.SetText(StringToMessage("{CurrentLevel + 1}"))

            if (Cost := M.GetUpgradeCost[CurrentLevel]):
                Plus1CarryGoldPrice.SetText(StringToMessage(FormatLargeNumber(1.0 * Cost, 1, "", "")))
            else:
                Plus1CarryGoldPrice.SetText(StringToMessage("MAX"))
                 
            # VBucks Logic (Synced with offers.verse)
            var CostVB : int = 0
            if (CurrentLevel = 0): 
                set CostVB = 150
            else if (CurrentLevel = 1): 
                set CostVB = 170 # Fixed: Was 175
            else if (CurrentLevel = 2): 
                set CostVB = 200
            else if (CurrentLevel = 3): 
                set CostVB = 240 # Fixed: Was 235
            else if (CurrentLevel = 4): 
                set CostVB = 290 # Fixed: Was 280
            else if (CurrentLevel = 5): 
                set CostVB = 350
            else: 
                set CostVB = 0 # Max

            if (CostVB > 0):
                Plus1CarryVBPrice.SetText(Msg_VB(CostVB))
                Plus1CarryVBBuyButton.SetEnabled(true)
            else:
                Plus1CarryVBPrice.SetText(StringToMessage("MAX"))
                Plus1CarryVBBuyButton.SetEnabled(false)
            
    OnBuyGoldClick(Msg : widget_message):void =
        if (M := Manager?):
            M.AttemptUpgrade(Msg.Player)
            
    OnBuyVBClick(Msg : widget_message):void =
        if (MM := GetGlobalMapManager()?, C := MM.ActiveControllers[Msg.Player]):
             CurrentLevel := C.GetCarryCapacityLevel()
             # Print("DEBUG [CARRY UI]: Buy VB Clicked. Detected Level: {CurrentLevel}")
             if (CM := GlobalCommerceManager[GetSession()]):
                 CM.ShowCarryUpgradeTier(Msg.Player, CurrentLevel)
        
    OnExitClick(Msg : widget_message):void =
        if (M := Manager?):
            M.RemoveUI(Msg.Player)
        
    GetOverlayglobal():overlay =
        overlay: # OverlayGlobal
            Slots := array:
                overlay_slot: # OverlaySlot_1
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := overlay: # 2ndOverlay
                        Slots := array:
                            overlay_slot: # OverlaySlot_4
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := stack_box: # StackBox_341
                                    Orientation := orientation.Horizontal
                                    Slots := array:
                                        stack_box_slot: # StackBoxSlot_0
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := overlay: # MainShopOverlay
                                                Slots := array:
                                                    overlay_slot: # OverlaySlot_0
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Widget := texture_block: 
                                                            DefaultImage := Texturs.CarryShopBG
                                                            DefaultDesiredSize := vector2{X := 946.0, Y := 480.0}
                                                            DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
                                                    overlay_slot: # OverlaySlot_2
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Center
                                                        Padding := margin{ Top := 50.0, Right := 0.0, Bottom := 0.0, Left := 0.0 }
                                                        Widget := overlay: # +1CarryOverlay
                                                            Slots := array:
                                                                overlay_slot: # OverlaySlot_0
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Widget := texture_block:
                                                                        DefaultImage := Texturs.CarryBG
                                                                        DefaultDesiredSize := vector2{X := 870.0, Y := 150.0}
                                                                        DefaultTint := color{R := 1.0, G := 1.0, B := 1.0}
                                                                overlay_slot: # OverlaySlot_4
                                                                    HorizontalAlignment := horizontal_alignment.Left
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Padding := margin{ Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 150.0 }
                                                                    Widget := Plus1Carry
                                                                overlay_slot: # OverlaySlot_8
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Padding := margin{ Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 80.0 }
                                                                    Widget := overlay: # +1CarryLevelPreviewOverlay
                                                                        Slots := array:
                                                                            overlay_slot: # OverlaySlot_5
                                                                                HorizontalAlignment := horizontal_alignment.Center
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Widget := color_block:
                                                                                    DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                                                    DefaultOpacity := 0.0
                                                                                    DefaultDesiredSize := vector2{X := 190.0, Y := 32.0}
                                                                            overlay_slot: # OverlaySlot_1
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Widget := CarryLevelBefore
                                                                            overlay_slot: # OverlaySlot_3
                                                                                HorizontalAlignment := horizontal_alignment.Right
                                                                                VerticalAlignment := vertical_alignment.Center
                                                                                Widget := CarryLevelAfter
                                                                            
                                                                overlay_slot: # OverlaySlot_10
                                                                    HorizontalAlignment := horizontal_alignment.Right
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Padding := margin{ Top := 0.0, Right := 22.0, Bottom := 0.0, Left := 0.0 }
                                                                    Widget := stack_box: # +1CarryPriceStackBox
                                                                        Orientation := orientation.Vertical
                                                                        Slots := array:
                                                                            stack_box_slot: # StackBoxSlot_0
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Top
                                                                                Widget := overlay: # +1CarryGoldPriceOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: # OverlaySlot_4
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := color_block:
                                                                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                                                                DefaultOpacity := 1.0
                                                                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                                                                        overlay_slot: # OverlaySlot_6
                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := Plus1CarryGoldPrice
                                                                                        overlay_slot: # OverlaySlot_1
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := Plus1CarryGoldBuyButton

                                                                                        
                                                                            stack_box_slot: # StackBoxSlot_1
                                                                                HorizontalAlignment := horizontal_alignment.Left
                                                                                VerticalAlignment := vertical_alignment.Top
                                                                                Widget := overlay: # +1CarryVBPriceOverlay
                                                                                    Slots := array:
                                                                                        overlay_slot: # OverlaySlot_0
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := color_block:
                                                                                                DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}
                                                                                                DefaultOpacity := 1.0
                                                                                                DefaultDesiredSize := vector2{X := 180.0, Y := 50.0}
                                                                                        overlay_slot: # OverlaySlot_2                                                                                            HorizontalAlignment := horizontal_alignment.Center
                                                                                            VerticalAlignment := vertical_alignment.Center
                                                                                            Widget := Plus1CarryVBPrice
                                                                                        overlay_slot: # OverlaySlot_1
                                                                                            HorizontalAlignment := horizontal_alignment.Fill
                                                                                            VerticalAlignment := vertical_alignment.Fill
                                                                                            Widget := Plus1CarryVBBuyButton

                                        stack_box_slot: # StackBoxSlot_1
                                            HorizontalAlignment := horizontal_alignment.Left
                                            VerticalAlignment := vertical_alignment.Top
                                            Widget := overlay: # ExitOverlay
                                                Slots := array:
                                                    overlay_slot: # OverlaySlot_0
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Widget := color_block:
                                                            DefaultColor := color{R := 1.0, G := 0.005, B := 0.005}
                                                            DefaultOpacity := 1.0
                                                            DefaultDesiredSize := vector2{X := 100.0, Y := 480.0}
                                                    overlay_slot: # OverlaySlot_1
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Widget := ExitButton
