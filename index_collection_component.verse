
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/UI }
using { /Verse.org/Assets }
using { /Verse.org/SceneGraph }
using { /Verse.org/Colors }
using { /Fortnite.com/Characters }

# Component responsible for the Collection Book Logic with High-Fidelity UI
index_collection_component<public> := class<final_super>(component):

    @editable LockedImage : texture = Texturs.DefaultTexture0

    # Rarity Backgrounds (for Item Cards)
    @editable RarityBgCommon : texture = Texturs.CommonRarityBG
    @editable RarityBgRare : texture = Texturs.RareRarityBG
    @editable RarityBgEpic : texture = Texturs.EpicRarityBG
    @editable RarityBgLegendary : texture = Texturs.LegendaryRarityBG
    @editable RarityBgMythic : texture = Texturs.MythicRarityBG
    @editable RarityBgGod : texture = Texturs.GodRarityBG
    @editable RarityBgSecret : texture = Texturs.SecretRarityBG

    # Mutation Backgrounds (Sidebar)
    @editable MutationBgNormal : texture = Texturs.CommonRarityBG # Placeholder for Normal
    @editable MutationBgGold : texture = Texturs.GoldMutationBG
    @editable MutationBgDiamond : texture = Texturs.DiamondMutationBG
    @editable MutationBgLava : texture = Texturs.LavaMutationBG
    @editable MutationBgGalaxy : texture = Texturs.GalaxyMutationBG
    @editable MutationBgRainbow : texture = Texturs.RainbowMutationBG
    @editable MutationBgToxic : texture = Texturs.ToxicMutationBG

    # Main UI Backgrounds
    @editable IndexTopBG : texture = Texturs.IndexTopBG
    @editable MiddleMainBG : texture = Texturs.MiddleMainBG

    # Runtime State per Player
    var ActiveUIMap : [player]canvas = map{}
    var CurrentPageMap : [player]int = map{}
    var CurrentMutationMap : [player]int = map{} # 0=Normal, 1=Gold...
    
    # Dynamic Update Refs
    var ActiveGridHostMap : [player]canvas = map{}
    var ActiveGridWidgetMap : [player]widget = map{}

    ItemsPerPage : int = 12
    ItemsPerRow : int = 4

    OnBeginSimulation<override>():void =
        # Print("Index Collection Component Started")
        
        # 1. Look for Interactable Component
        MyEnt := Self.Entity
        if (IM := MyEnt.GetComponent[interactable_message_component]):
            IM.SucceededEvent.Subscribe(OnInteracted)
        else:
            # Inject if missing
            NewIM := interactable_message_component{Entity := MyEnt}
            MyEnt.AddComponents(array{NewIM})
            NewIM.SucceededEvent.Subscribe(OnInteracted)
            NewIM.SetInteractMessage("View Collection")

    OnInteracted(Agent : agent):void =
        ShowUI(Agent)

    ShowUI<public>(Agent : agent):void =
        if (Player := player[Agent]):
            # Defaults
            if (not CurrentPageMap[Player]):
                if (set CurrentPageMap[Player] = 0) {}
            if (not CurrentMutationMap[Player]):
                if (set CurrentMutationMap[Player] = 0) {}
            
            RefreshUI(Player)

    RefreshUI(Player : player):void =
        # Check if we already have the Base UI open
        if (PlayerUI := GetPlayerUI[Player], HostCanvas := ActiveGridHostMap[Player]):
             # Smooth Update: Just update the grid content
             UpdateGridContent(Player)
        else:
            # Full Rebuild (First Open)
            if (PlayerUI := GetPlayerUI[Player]):
                NewCanvas := BuildMainOverlay(Player)
                if (set ActiveUIMap[Player] = NewCanvas) {}
                PlayerUI.AddWidget(NewCanvas, player_ui_slot{InputMode := ui_input_mode.All})
                
                # Initial Grid Population
                UpdateGridContent(Player)

    # Helper to make Mutation Button Overlay
    MakeMutationOverlay(Player:player, Idx:int, BG:texture):overlay =
        Btn := button_quiet{}
        Btn.OnClick().Subscribe(mutation_handler{Component:=Self, Player:=Player, MutIndex:=Idx}.Handle)

        var MutName : string = "Mutation"
        case(Idx):
            0 => set MutName = "NORMAL"
            1 => set MutName = "GOLD"
            2 => set MutName = "DIAMOND"
            3 => set MutName = "LAVA"
            4 => set MutName = "GALAXY"
            5 => set MutName = "RAINBOW"
            4 => set MutName = "GALAXY"
            5 => set MutName = "RAINBOW"
            6 => set MutName = "TOXIC"
            _ => set MutName = "UNKNOWN"

        return overlay:
            Slots := array:
                overlay_slot{Widget:=texture_block{DefaultImage:=BG, DefaultTint:=color{R:=1.0,G:=1.0,B:=1.0}, DefaultDesiredSize:=vector2{X:=260.0,Y:=75.0}}, HorizontalAlignment:=horizontal_alignment.Fill, VerticalAlignment:=vertical_alignment.Fill}
                overlay_slot{Widget:=Btn, HorizontalAlignment:=horizontal_alignment.Fill, VerticalAlignment:=vertical_alignment.Fill}
                overlay_slot:
                    Widget:=text_block{DefaultText:=StringToMessage(MutName), DefaultTextColor:=color{R:=1.0,G:=1.0,B:=1.0}}
                    HorizontalAlignment:=horizontal_alignment.Center
                    VerticalAlignment:=vertical_alignment.Center

    # --- High-Fidelity UI Construction based on User Template ---
    BuildMainOverlay(Player : player):canvas =
        
        # 2. Widgets Construction
        # --- Grid Content REFACTOR ---
        # Instead of building the grid here, we build a HOST CANVAS that we can update later.
        
        GridHostCanvas := canvas{}
        if (set ActiveGridHostMap[Player] = GridHostCanvas) {}

        # --- Navigation Buttons ---
        
        # Calculate Max Pages (Needed for Button Logic)
        FilteredItems := GetSortedBrainrots() 
        TotalItems := FilteredItems.Length
        var TotalPages : int = 1
        if (ItemsPerPage > 0, Calculated := Ceil[(TotalItems * 1.0) / (ItemsPerPage * 1.0)]):
            set TotalPages = Calculated
        
        # --- Navigation Buttons ---
        
        # Up Button (Prev Page)
        BtnUp := button_quiet{}
        BtnUp.OnClick().Subscribe(page_handler{Component:=Self, Player:=Player, Delta:=-1, MaxPages:=TotalPages}.Handle)
        
        # Down Button (Next Page)
        BtnDown := button_quiet{}
        BtnDown.OnClick().Subscribe(page_handler{Component:=Self, Player:=Player, Delta:=1, MaxPages:=TotalPages}.Handle)
        
        # Exit Button
        BtnExit := button_quiet{}
        BtnExit.OnClick().Subscribe(exit_handler{Component:=Self, Player:=Player}.Handle)


        # --- MAIN OVERLAY ASSEMBLY (Pixel-Perfect from Snippet) ---
        MainOverlay := overlay: # MainOverlay
            Slots := array:
                overlay_slot: # OverlaySlot_1
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin:
                        Top := 0.0
                        Right := 0.0
                        Bottom := 0.0
                        Left := 0.0
                    Widget := overlay: # Overlay2nd
                        Slots := array:
                            overlay_slot: # OverlaySlot_2
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Padding := margin:
                                    Top := 0.0
                                    Right := 0.0
                                    Bottom := 0.0
                                    Left := 0.0
                                Widget := stack_box: # MainStackBox
                                    Orientation := orientation.Horizontal
                                    Slots := array:
                                        stack_box_slot: # StackBoxSlot_0
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Padding := margin:
                                                Top := 0.0
                                                Right := 0.0
                                                Bottom := 0.0
                                                Left := 0.0
                                            Widget := overlay: # SideBarMutationsOverlay
                                                Slots := array:
                                                    overlay_slot: # OverlaySlot_0
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := color_block{DefaultColor := color{R := 1.0, G := 1.0, B := 1.0}, DefaultOpacity := 0.0, DefaultDesiredSize := vector2{X := 270.0, Y := 600.0}} # SideBarMutationsSize
                                                    overlay_slot: # OverlaySlot_1
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Center
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := stack_box: # SideBarMutationsStackBox
                                                            Orientation := orientation.Vertical
                                                            Slots := array:
                                                                # Mutation 0 (Normal)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 0, MutationBgNormal)}
                                                                # Mutation 1 (Gold)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 1, MutationBgGold)}
                                                                # Mutation 2 (Diamond)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 2, MutationBgDiamond)}
                                                                # Mutation 3 (Lava)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 3, MutationBgLava)}
                                                                # Mutation 4 (Galaxy)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 4, MutationBgGalaxy)}
                                                                # Mutation 5 (Rainbow)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 5, MutationBgRainbow)}
                                                                # Mutation 6 (Toxic)
                                                                stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{Top:=10.0,Right:=10.0,Bottom:=10.0,Left:=10.0}, Widget:=MakeMutationOverlay(Player, 6, MutationBgToxic)}

                                        # --- MAIN CONTENT AREA ---
                                        stack_box_slot: # StackBoxSlot_1
                                            HorizontalAlignment := horizontal_alignment.Left
                                            VerticalAlignment := vertical_alignment.Top
                                            Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                            Widget := stack_box: # MiddleSizeBox
                                                Orientation := orientation.Vertical
                                                Slots := array:
                                                    
                                                    # Header Image (IndexTopBG)
                                                    stack_box_slot: # StackBoxSlot_4
                                                        HorizontalAlignment := horizontal_alignment.Left
                                                        VerticalAlignment := vertical_alignment.Top
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := overlay: # TopOverlay
                                                            Slots := array:
                                                                overlay_slot: # OverlaySlot_0
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                                    Widget := texture_block{DefaultImage:=IndexTopBG, DefaultTint:=color{R:=1.0,G:=1.0,B:=1.0}, DefaultDesiredSize:=vector2{X:=800.0,Y:=100.0}} # Image_443
                                                    
                                                    # Main Grid Background & Content
                                                    stack_box_slot: # StackBoxSlot_0
                                                        HorizontalAlignment := horizontal_alignment.Left
                                                        VerticalAlignment := vertical_alignment.Top
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := overlay: # MiddleMainOverlay
                                                            Slots := array:
                                                                # Background
                                                                overlay_slot: # OverlaySlot_0
                                                                    HorizontalAlignment := horizontal_alignment.Center
                                                                    VerticalAlignment := vertical_alignment.Center
                                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                                    Widget := texture_block{DefaultImage:=MiddleMainBG, DefaultTint:=color{R:=0.0,G:=0.0,B:=0.0}, DefaultDesiredSize:=vector2{X:=800.0,Y:=600.0}} # MiddleMainBG
                                                                
                                                                # Grid CONTENT (Injected Here)
                                                                overlay_slot: # OverlaySlot_1
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                                    Widget := GridHostCanvas # Dynamic Host

                                                    # Bottom Spacer
                                                    stack_box_slot: # StackBoxSlot_1
                                                        HorizontalAlignment := horizontal_alignment.Left
                                                        VerticalAlignment := vertical_alignment.Top
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := overlay: # BottomOverlay
                                                            Slots := array:
                                                                overlay_slot: # OverlaySlot_0
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                                    Widget := color_block{DefaultColor:=color{R:=1.0,G:=1.0,B:=1.0}, DefaultOpacity:=0.0, DefaultDesiredSize:=vector2{X:=500.0,Y:=100.0}} # BottomSize

                                        # --- PAGE NAVIGATION (Up/Down) ---
                                        stack_box_slot: # StackBoxSlot_5
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                            Widget := stack_box: # StackBox_148
                                                Orientation := orientation.Vertical
                                                Slots := array:
                                                    # Up Button (ExitButtonBG_2)
                                                    stack_box_slot: # StackBoxSlot_2
                                                        HorizontalAlignment := horizontal_alignment.Left
                                                        VerticalAlignment := vertical_alignment.Top
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := overlay: # UpOverlay
                                                            Slots := array:
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Widget := color_block{DefaultColor:=color{R:=1.0,G:=0.0,B:=0.0}, DefaultOpacity:=1.0, DefaultDesiredSize:=vector2{X:=32.0,Y:=300.0}}
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Widget := BtnUp # UEFN_Button_Quiet_C_2

                                                    # Down Button (ExitButtonBG_1)
                                                    stack_box_slot: # StackBoxSlot_0
                                                        HorizontalAlignment := horizontal_alignment.Left
                                                        VerticalAlignment := vertical_alignment.Top
                                                        Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                                        Widget := overlay: # LowOverlay
                                                            Slots := array:
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Widget := color_block{DefaultColor:=color{R:=1.0,G:=1.0,B:=1.0}, DefaultOpacity:=1.0, DefaultDesiredSize:=vector2{X:=32.0,Y:=300.0}}
                                                                overlay_slot:
                                                                    HorizontalAlignment := horizontal_alignment.Fill
                                                                    VerticalAlignment := vertical_alignment.Fill
                                                                    Widget := BtnDown # UEFN_Button_Quiet_C_1

                                        # --- EXIT BUTTON ---
                                        stack_box_slot: # StackBoxSlot_2
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                            Widget := overlay: # ExitStackBox
                                                Slots := array:
                                                    overlay_slot:
                                                        HorizontalAlignment := horizontal_alignment.Center
                                                        VerticalAlignment := vertical_alignment.Center
                                                        Widget := color_block{DefaultColor:=color{R:=1.0,G:=0.0,B:=0.0}, DefaultOpacity:=1.0, DefaultDesiredSize:=vector2{X:=110.0,Y:=600.0}}
                                                    overlay_slot:
                                                        HorizontalAlignment := horizontal_alignment.Fill
                                                        VerticalAlignment := vertical_alignment.Fill
                                                        Widget := BtnExit # UEFN_Button_Quiet_C

        # Return Centered Canvas
        return canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum:=vector2{X:=0.5,Y:=0.5}, Maximum:=vector2{X:=0.5,Y:=0.5}}
                    Alignment := vector2{X:=0.5,Y:=0.5}
                    Widget := MainOverlay

    UpdateGridContent(Player : player):void =
        if (HostCanvas := ActiveGridHostMap[Player]):
            # 1. Cleanup Old
            if (OldWidget := ActiveGridWidgetMap[Player]):
                HostCanvas.RemoveWidget(OldWidget)
                
            # 2. Build New Grid
            CurrentMut := CurrentMutationMap[Player] or 0
            var Page : int = CurrentPageMap[Player] or 0
            
            FilteredItems := GetSortedBrainrots()
            TotalItems := FilteredItems.Length
            
            # Max Pages
            var TotalPages : int = 1
            if (ItemsPerPage > 0, Calculated := Ceil[(TotalItems * 1.0) / (ItemsPerPage * 1.0)]):
                set TotalPages = Calculated
            if (TotalPages < 1):
                set TotalPages = 1
            
            # Clamp Page
            if (Page >= TotalPages):
                set Page = 0
                if (set CurrentPageMap[Player] = 0) {}

            StartIndex := Page * ItemsPerPage
            EndIndex := StartIndex + ItemsPerPage
            
            var PageItems : []brainrot_type = array{}
            for (I := StartIndex..EndIndex-1):
                if (Item := FilteredItems[I]):
                    set PageItems += array{Item}
            
            # Construct Rows
            var GridRows : []widget = array{}
            var CurrentRowSlots : []stack_box_slot = array{}
            var InRowCount : int = 0
            
            for (Item : PageItems):
                CardWidget := CreateItemCard(Player, Item, CurrentMut)
                set CurrentRowSlots += array{stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{}, Widget:=CardWidget}}
                set InRowCount += 1
                if (InRowCount >= ItemsPerRow):
                    NewRowWidget := stack_box{Orientation := orientation.Horizontal, Slots := CurrentRowSlots}
                    set GridRows += array{NewRowWidget}
                    set CurrentRowSlots = array{}
                    set InRowCount = 0
            
            if (InRowCount > 0):
                NewRowWidget := stack_box{Orientation := orientation.Horizontal, Slots := CurrentRowSlots}
                set GridRows += array{NewRowWidget}
            
            # Convert to Vertical Stack
            var VerticalSlots : []stack_box_slot = array{}
            for (RowWidget : GridRows):
                set VerticalSlots += array{stack_box_slot{HorizontalAlignment:=horizontal_alignment.Left, VerticalAlignment:=vertical_alignment.Top, Padding:=margin{}, Widget:=RowWidget}}

            NewGridStackBox := stack_box{Orientation := orientation.Vertical, Slots := VerticalSlots}
            
            # 3. Add to Host
            HostCanvas.AddWidget(canvas_slot{Widget:=NewGridStackBox})
            if (set ActiveGridWidgetMap[Player] = NewGridStackBox) {}

    CreateItemCard(Player : player, Item : brainrot_type, MutIndex : int):widget =
        # Check Persistence
        IsUnlocked := IsItemUnlocked(Player, Item.ID, MutIndex)
        
        var DispImg : texture = LockedImage
        var DispName : string = "???"
        var RarityTxt : string = GetRarityString(Item.Rarity)
        var RarityColor : color = color{R:=1.0,G:=1.0,B:=1.0}

        # Select RarityBG
        var BGTexture : texture = RarityBgCommon
        case(Item.Rarity):
            brainrot_rarity.Common =>
                set BGTexture = RarityBgCommon
                set RarityColor = NamedColors.White
            brainrot_rarity.Rare => 
                set BGTexture = RarityBgRare
                set RarityColor = NamedColors.Blue
            brainrot_rarity.Epic => 
                set BGTexture = RarityBgEpic
                set RarityColor = NamedColors.Purple
            brainrot_rarity.Legendary => 
                set BGTexture = RarityBgLegendary
                set RarityColor = NamedColors.Orange
            brainrot_rarity.Mythic => 
                set BGTexture = RarityBgMythic
                set RarityColor = NamedColors.Yellow
            brainrot_rarity.God => 
                set BGTexture = RarityBgGod
                set RarityColor = NamedColors.Red
            brainrot_rarity.Secret => 
                set BGTexture = RarityBgSecret
                set RarityColor = NamedColors.Teal
            brainrot_rarity.OG => 
                set BGTexture = RarityBgGod # Fallback to God BG
                set RarityColor = NamedColors.Cyan

        if (IsUnlocked?):
            set DispName = Item.Name
            # Select Image based on Mutation
            case(MutIndex):
                0 => set DispImg = Item.Icon
                1 => set DispImg = Item.ImageGold
                2 => set DispImg = Item.ImageDiamond
                3 => set DispImg = Item.ImageLava
                4 => set DispImg = Item.ImageGalaxy
                5 => set DispImg = Item.ImageRainbow
                6 => set DispImg = Item.ImageToxic
                _ => set DispImg = Item.Icon
        else:
            set DispImg = Item.LockedImage

        # --- ItemCardOverlay (Pixel Perfect) ---
        return overlay: # ItemCardOverlay
            Slots := array:
                # 1. Rarity BG (RarityBG_0)
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Bottom
                    Padding := margin{Top := 5.0, Right := 5.0, Bottom := 5.0, Left := 5.0} # Template specifies 5.0 padding
                    Widget := texture_block{DefaultImage:=BGTexture, DefaultTint:=color{R:=1.0,G:=1.0,B:=1.0}, DefaultDesiredSize:=vector2{X:=195.0,Y:=195.0}} # Tint set to White to respect texture color
                    # Note: Template 'DefaultTint' for RarityBG_0 was {R:=0, G:=1, B:=0.08}. We apply it if strict, but maybe better white?
                    # The user snippet had specific tint for CommonRarityBG. Assuming it varies by rarity.
                    # We will use White tint (1,1,1) so the Texture works as intended, unless specified otherwise.
                    # user snippet: DefaultTint := color{R := 0.000000, G := 1.000000, B := 0.080890} for Common.
                
                # 2. Item Image (ItemImageOverlay -> ItemImage)
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                    Widget := overlay: # ItemImageOverlay
                        Slots := array:
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Padding := margin{Top := 0.0, Right := 0.0, Bottom := 0.0, Left := 0.0}
                                Widget := texture_block{DefaultImage:=DispImg, DefaultDesiredSize:=vector2{X:=130.0,Y:=130.0}} # Template was color_block, we use Texture
                
                # 3. Item Name (ItemNameText)
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := 5.0, Right := 0.0, Bottom := 0.0, Left := 5.0}
                    Widget := text_block{DefaultText:=StringToMessage("{DispName}"), DefaultTextColor:=color{R:=1.0,G:=1.0,B:=1.0}, DefaultTextSize:=22.0}
                
                # 4. Rarity Text (ItemRarityText)
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Bottom
                    Padding := margin{Top := 0.0, Right := 5.0, Bottom := 5.0, Left := 0.0}
                    Widget := text_block{DefaultText:=StringToMessage("{RarityTxt}"), DefaultTextColor:=RarityColor, DefaultTextSize:=22.0}

    # --- Logic Helpers ---

    GetSortedBrainrots() : []brainrot_type =
        if (Cat := GlobalBrainrotCatalog[GetSession()]):
            AllItems := Cat.Catalog
            # Buckets for manual sorting (Verse doesn't have custom sort easily accessible)
            var Common : []brainrot_type = array{}
            var Rare : []brainrot_type = array{}
            var Epic : []brainrot_type = array{}
            var Legendary : []brainrot_type = array{}
            var Mythic : []brainrot_type = array{}
            var God : []brainrot_type = array{}
            var Secret : []brainrot_type = array{}
            var OG : []brainrot_type = array{}

            for (Item : AllItems):
                case(Item.Rarity):
                    brainrot_rarity.Common => set Common += array{Item}
                    brainrot_rarity.Rare => set Rare += array{Item}
                    brainrot_rarity.Epic => set Epic += array{Item}
                    brainrot_rarity.Legendary => set Legendary += array{Item}
                    brainrot_rarity.Mythic => set Mythic += array{Item}
                    brainrot_rarity.God => set God += array{Item}
                    brainrot_rarity.Secret => set Secret += array{Item}
                    brainrot_rarity.OG => set OG += array{Item}

            # Concatenate in order
            return Common + Rare + Epic + Legendary + Mythic + God + Secret + OG
        return array{}

    IsItemUnlocked(Player : player, ID : string, MutIdx : int) : logic =
        if (FC := Player.GetFortCharacter[], Ent := FC.GetEntity[]):
            if (PC := Ent.GetComponent[persistence_component]):
                return PC.IsBrainrotMutationUnlocked(ID, MutIdx)
        return false

    GetRarityString(R : brainrot_rarity):string=
        case(R):
            brainrot_rarity.Common => "COMMON"
            brainrot_rarity.Rare => "RARE"
            brainrot_rarity.Epic => "EPIC"
            brainrot_rarity.Legendary => "LEGENDARY"
            brainrot_rarity.Mythic => "MYTHIC"
            brainrot_rarity.God => "GOD"
            brainrot_rarity.Secret => "SECRET"
            brainrot_rarity.OG => "OG"

# --- Handlers ---
mutation_handler := class:
    Component : index_collection_component
    Player : player
    MutIndex : int
    
    Handle(W:widget_message):void =
        if (set Component.CurrentMutationMap[Player] = MutIndex) {}
        if (set Component.CurrentPageMap[Player] = 0) {}
        Component.RefreshUI(Player)

page_handler := class:
    Component : index_collection_component
    Player : player
    Delta : int
    MaxPages : int
    
    Handle(W:widget_message):void =
        Cur := Component.CurrentPageMap[Player] or 0
        New := Cur + Delta
        if (New >= 0 and New < MaxPages):
            if (set Component.CurrentPageMap[Player] = New) {}
            Component.RefreshUI(Player)

exit_handler := class:
    Component : index_collection_component
    Player : player
    
    Handle(W:widget_message):void =
        if (UI := GetPlayerUI[Player], C := Component.ActiveUIMap[Player]):
            UI.RemoveWidget(C)
            # Logic for cleanup
