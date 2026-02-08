using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }
using { /Verse.org/Assets }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }

# ==============================================================================
# EVENT TYPES & DEFINITIONS
# ==============================================================================

event_timing_mode<public> := enum:
    Session # Resets on server start (Simple countdown)
    Live    # Sync'd to real-world time (GetSecondsSinceEpoch)

event_definition<public> := struct<concrete>:
    @editable Name : string = "Event"
    @editable ID : string = "event_id"
    @editable TimingMode : event_timing_mode = event_timing_mode.Session
    @editable Mutation : brainrot_mutation = brainrot_mutation.None
    @editable FrequencySeconds : float = 900.0 # Cycle duration
    @editable DurationSeconds : float = 300.0  # Time active
    @editable Priority : int = 1 # Higher = overrides lower
    @editable TargetBillboard : billboard_device = billboard_device{}
    @editable Trigger : ?trigger_device = false
    @editable Icon : texture = Texturs.GoldEventIcon
    @editable StartEpoch : float = 0.0 # Anchor for Live timing

var GlobalEventManager : weak_map(session, event_manager_component) = map{}

# ==============================================================================
# EVENT MANAGER COMPONENT
# ==============================================================================

event_manager_component<public> := class<final_super>(component):

    @editable
    Events : []event_definition = array{
        event_definition{Name := "GOLD BLAST",
        ID := "gold", TimingMode := event_timing_mode.Session,
        Mutation := brainrot_mutation.Gold,
        Icon := Texturs.GoldEventIcon,
        FrequencySeconds := 900.0,
        DurationSeconds := 300.0,
        Priority := 1},
        event_definition{Name := "DIAMOND RUSH",
        ID := "diamond", TimingMode := event_timing_mode.Session,
        Mutation := brainrot_mutation.Diamond,
        Icon := Texturs.DiamondEventIcon,
        FrequencySeconds := 2100.0,
        DurationSeconds := 300.0,
        Priority := 2},
        event_definition{Name := "RAINBOW SPIRIT",
        ID := "rainbow", TimingMode := event_timing_mode.Session,
        Mutation := brainrot_mutation.Rainbow,
        Icon := Texturs.RainbowEventIcon,
        FrequencySeconds := 3050.0,
        DurationSeconds := 480.0,
        Priority := 3},
        event_definition{Name := "GALAXY COLLAPSE",
        ID := "galaxy", TimingMode := event_timing_mode.Live,
        Mutation := brainrot_mutation.Galaxy,
        Icon := Texturs.GalaxyEventIcon,
        FrequencySeconds := 21600.0,
        DurationSeconds := 1800.0,
        Priority := 4,
        StartEpoch := 0.0},
        event_definition{Name := "TOXIC FLOOD",
        ID := "toxic", TimingMode := event_timing_mode.Live,
        Mutation := brainrot_mutation.Toxic,
        Icon := Texturs.ToxicEventIcon,
        FrequencySeconds := 86400.0,
        DurationSeconds := 1800.0,
        Priority := 5,
        StartEpoch := 68400.0}, # 19:00 UTC
        event_definition{Name := "LAVA ERUPTION",
        ID := "lava", TimingMode := event_timing_mode.Live,
        Mutation := brainrot_mutation.Lava,
        Icon := Texturs.LavaEventIcon,
        FrequencySeconds := 172800.0,
        DurationSeconds := 1800.0,
        Priority := 6,
        StartEpoch := 72000.0}  # 20:00 UTC
    }

    @editable
    FallbackIcon : ?texture = false # User can assign in editor

    # State
    var StartTimeMap : [string]float = map{}
    var ActiveEvent : ?event_definition = false
    var BillboardLastTextMap : [string]string = map{}
    
    @editable
    EventHUD : hud_message_device = hud_message_device{}

    OnBeginSimulation<override>():void =
        if (set GlobalEventManager[GetSession()] = Self):
            # Print("EventManager: ✅ Registered Global Singleton.")
            
            # Initialize Start Times (First triggers)
            for (Event : Events):
                if (set StartTimeMap[Event.ID] = Event.FrequencySeconds) {}
            
            # Run immediate update to sync with Epoch/Uptime before loop
            UpdateState()
            
            # Mathematical Verification for Admin Logs
            LogSchedule()

            spawn { EventLoop() }

    # Main Tick (1.0s)
    EventLoop()<suspends>:void =
        loop:
            Sleep(1.0)
            UpdateState()
            RefreshHUD()

    # Find Highest Priority Active or Nearest Event for HUD
    RefreshHUD():void =
        var BestEvent : ?event_definition = false
        var MaxPriority : int = -1
        
        # 1. Check Active Events (Highest Priority)
        for (Event : Events):
            if (Time := StartTimeMap[Event.ID], Time <= 0.0):
                if (Event.Priority > MaxPriority):
                    set MaxPriority = Event.Priority
                    set BestEvent = option{Event}
        
        # 2. If none active, find NEAREST Upcoming
        if (not BestEvent?):
            var MinTime : float = 999999.0
            for (Event : Events):
                if (Time := StartTimeMap[Event.ID], Time > 0.0):
                    if (Time < MinTime):
                        set MinTime = Time
                        set BestEvent = option{Event}
        
        # 3. Update HUD for all players
        if (Winner := BestEvent?, Playspace := Entity.GetPlayspaceForEntity[]):
            TimeVal := StartTimeMap[Winner.ID] or 0.0
            
            # FIX: Convert Negative Time (Active) to REMAINING Time
            # TimeVal counts down from 0 to -Duration when active.
            # So Left = Duration + TimeVal (e.g. 300 + (-10) = 290)
            
            DisplayTime := if (TimeVal <= 0.0) then (Winner.DurationSeconds + TimeVal) else TimeVal
            
            # Clamp to 0 visual
            SafeDisplayTime := if (DisplayTime < 0.0) then 0.0 else DisplayTime
            
            StatusStr := if (TimeVal <= 0.0) then "{Winner.Name} ACTIVE - {FormatTime(SafeDisplayTime)} LEFT" else "{Winner.Name} IN {FormatTime(SafeDisplayTime)}"
            
            # Icon logic
            I := Winner.Icon
            for (Player : Playspace.GetPlayers()):
                if (HUD := GetGlobalGameManager()?.HUDManager):
                    HUD.UpdateEventHUD(Player, StatusStr, I)

    UpdateState():void =
        ServerUptime := GetSimulationElapsedTime()
        CurrentEpoch := GetSecondsSinceEpoch()
        
        # 1. Update Potential Active Events
        var PotentialEvents : []event_definition = array{}
        
        for (Event : Events):
            PreviousTime := if (T := StartTimeMap[Event.ID]) then T else Event.FrequencySeconds
            var NewTime : float = 0.0

            if (Event.TimingMode = event_timing_mode.Session):
                # Existing Session Logic (Countdown)
                set NewTime = PreviousTime - 1.0
                if (NewTime <= -Event.DurationSeconds):
                    # Reset Session Cycle
                    set NewTime = Event.FrequencySeconds
                
                if (NewTime <= 0.0):
                    set PotentialEvents += array{Event}

            else:
                # Default to Live Logic (Handles Live mode and any out-of-sync Editor indices)
                # TimeSinceStart gives the distance from anchor
                TimeSinceStart := CurrentEpoch - Event.StartEpoch
                TimeInCycle := Modulo(TimeSinceStart, Event.FrequencySeconds)
                
                if (TimeInCycle < Event.DurationSeconds):
                    set PotentialEvents += array{Event}
                    set NewTime = - (Event.DurationSeconds - TimeInCycle)
                else:
                    set NewTime = Event.FrequencySeconds - TimeInCycle

            # Save state
            if (set StartTimeMap[Event.ID] = NewTime) {}

            # Trigger logic: fire when it crosses from positive to non-positive
            if (PreviousTime > 0.0 and NewTime <= 0.0):
                if (T := Event.Trigger?):
                    T.Trigger()
                
                # Global HUD Alert
                Msg := StringToMessage("⚡ {Event.Name} EVENT STARTED! ⚡")
                EventHUD.SetText(Msg)
                EventHUD.Show()
        
        # 2. Determine Highest Priority Active Event
        var HighestEvent : ?event_definition = false
        var MaxPriority : int = -1
        
        for (Potential : PotentialEvents):
            if (Potential.Priority > MaxPriority):
                set MaxPriority = Potential.Priority
                set HighestEvent = option{Potential}
        
        # 3. Apply Global State
        if (Winner := HighestEvent?):
            if (not ActiveEvent? or ActiveEvent?.ID <> Winner.ID):
                set ActiveEvent = option{Winner}
                # Print("EventManager: 🚀 EVENT ACTIVE: {Winner.Name}!")
        else:
            if (ActiveEvent?):
                set ActiveEvent = false
                # Print("EventManager: Event Cycle Idle.")

        # 4. Update All Event Billboards
        for (Event : Events):
            Device := Event.TargetBillboard
            if (CurrentTime := StartTimeMap[Event.ID]):
                # Check if this specific event is the one displayed as ACTIVE
                IsDisplayedActive := if (Winner := HighestEvent?, Winner.ID = Event.ID) then true else false
                
                var OutMsg : string = ""
                # FIX: Convert Negative Time (Active) to REMAINING Time
                DisplayTime := if (CurrentTime <= 0.0) then (Event.DurationSeconds + CurrentTime) else CurrentTime
                
                # Clamp
                SafeDisplayTime := if (DisplayTime < 0.0) then 0.0 else DisplayTime
                
                FormattedTime := FormatTime(SafeDisplayTime)

                if (IsDisplayedActive = true):
                    # Show time remaining even when active
                    set OutMsg = "{Event.Name}\n IS ACTIVE :\n{FormattedTime} LEFT!"
                else:
                    if (CurrentTime < 0.0):
                        # It's active but suppressed by higher priority event
                        set OutMsg = "{Event.Name}\nQUEUED"
                    else:
                        set OutMsg = "{Event.Name} IN:\n{FormattedTime}"
                
                # Update if changed
                if (LastText := BillboardLastTextMap[Event.ID]):
                    if (OutMsg <> LastText):
                        Device.SetText(StringToMessage(OutMsg))
                        if (set BillboardLastTextMap[Event.ID] = OutMsg) {}
                else:
                    # Initial set
                    Device.SetText(StringToMessage(OutMsg))
                    if (set BillboardLastTextMap[Event.ID] = OutMsg) {}
            else:
                # Print("EventManager: ⚠️ Billboard MISSING or Map Error for {Event.Name}")

    # Modulo Helper for floats  
    Modulo(A:float, B:float):float =
        if (Div := Floor[A / B]):
            return A - (Div * 1.0 * B)
        return A

    # API for LuckyBlockManager
    GetActiveMutation<public>() : brainrot_mutation =
        if (Event := ActiveEvent?):
            return Event.Mutation
        return brainrot_mutation.None

    # API for Billboards
    STMapVal<public>(EventID : string) : float =
        if (Time := StartTimeMap[EventID]):
            return Time
        return 0.0

    IsEventActive<public>(EventID : string)<transacts> : logic =
        if (Active := ActiveEvent?, Active.ID = EventID):
            return true
        return false

    ForceStartEvent<public>(EventID : string):void =
        # Print("EventManager: ⚠️ Force Start Requested for {EventID}")
        
        # 1. Find Event
        var FoundEvent : ?event_definition = false
        for (E : Events):
            if (E.ID = EventID):
                set FoundEvent = option{E}
        
        if (TargetEvent := FoundEvent?):
            # 2. Set Time to 0.0 (Start of Active Phase)
            if (set StartTimeMap[EventID] = 0.0) {}
            
            # 3. Update State immediately to trigger effects
            UpdateState()
            RefreshHUD()
            # Print("EventManager: ✅ Forced Event {EventID} Started.")
        else:
            # Print("EventManager: ❌ Force Start Failed - ID {EventID} not found.")

    # --- DEBUG & VERIFICATION ---
    
    LogSchedule():void =
        CurrentEpoch := GetSecondsSinceEpoch()
        # Print("EventManager: 🕒 CURRENT UTC EPOCH: {CurrentEpoch}")
        
        for (Event : Events):
            if (Event.TimingMode = event_timing_mode.Live):
                TimeSinceStart := CurrentEpoch - Event.StartEpoch
                TimeInCycle := Modulo(TimeSinceStart, Event.FrequencySeconds)
                
                if (TimeInCycle < Event.DurationSeconds):
                    Remaining := Event.DurationSeconds - TimeInCycle
                    # Print("EventManager: 🔥 {Event.Name} IS ACTIVE! ({FormatTime(Remaining)} left)")
                else:
                    Countdown := Event.FrequencySeconds - TimeInCycle
                    # Print("EventManager: 📅 {Event.Name} next start in {FormatTime(Countdown)}")
            else:
                # Default for Session or anything else
                if (Val := StartTimeMap[Event.ID]):
                    # Print("EventManager: ⏳ {Event.Name} next start in {FormatTime(Val)}")

    # Helper Format: Seconds -> Smart DD:HH:MM:SS
    FormatTime<public>(TotalSeconds : float) : string =
        var Remainder : int = 0
        if (R := Round[TotalSeconds]):
            set Remainder = R
        
        var Days : int = 0
        if (D := Floor[Remainder * 1.0 / 86400.0]):
            set Days = D
            set Remainder -= Days * 86400
            
        var Hours : int = 0
        if (H := Floor[Remainder * 1.0 / 3600.0]):
            set Hours = H
            set Remainder -= Hours * 3600
            
        var Minutes : int = 0
        if (M := Floor[Remainder * 1.0 / 60.0]):
            set Minutes = M
            set Remainder -= Minutes * 60
            
        Seconds := Remainder
        
        PaddedMin := if (Minutes < 10) then "0" else ""
        PaddedSec := if (Seconds < 10) then "0" else ""
        
        if (Days > 0):
            PaddedHour := if (Hours < 10) then "0" else ""
            return "{Days}d {PaddedHour}{Hours}:{PaddedMin}{Minutes}:{PaddedSec}{Seconds}"
        else if (Hours > 0):
            return "{Hours}:{PaddedMin}{Minutes}:{PaddedSec}{Seconds}"
        else:
            return "{Minutes}:{PaddedSec}{Seconds}"
