using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Concurrency }
using { /Fortnite.com/Devices }

# Track Definition Struct
music_track<public> := struct<concrete>:
    @editable
    TrackName : string = "Name"

    @editable
    TrackPlayer : audio_player_device = audio_player_device{}

    @editable
    Duration : float = 120.0 # Duration in seconds

var GlobalMusicManager<public> : weak_map(session, music_manager_component) = map{}

music_manager_component<public> := class<final_super>(component):

    # Visual Configuration
    @editable
    Tracks : []music_track = array{}
    
    @editable
    MusicSwitch : switch_device = switch_device{}

    # State Tracking (Per-Player)
    var ActiveLoops : [player]?cancelable = map{}

    OnBeginSimulation<override>():void =
        if (set GlobalMusicManager[GetSession()] = Self) {}
        # Print("DEBUG [MusicManager]: Component Initialized.")
        
        # Subscribe to Switch Events
        MusicSwitch.TurnedOnEvent.Subscribe(OnMusicToggleOn)
        MusicSwitch.TurnedOffEvent.Subscribe(OnMusicToggleOff)

    OnSimulate<override>():void =
        if (set GlobalMusicManager[GetSession()] = Self) {}
        # Print("DEBUG [MusicManager]: Component Initialized.")
        
        # Subscribe to Switch Events
        MusicSwitch.TurnedOnEvent.Subscribe(OnMusicToggleOn)
        MusicSwitch.TurnedOffEvent.Subscribe(OnMusicToggleOff)

    GetActiveLoops<public>() : [player]?cancelable = ActiveLoops

    OnMusicToggleOn(Agent : agent):void =
        if (P := player[Agent]):
            # Print("DEBUG [MusicManager]: Music Turned ON for player.")
            StartPlayerMusic(P)

    OnMusicToggleOff(Agent : agent):void =
        if (P := player[Agent]):
            # Print("DEBUG [MusicManager]: Music Turned OFF for player.")
            StopPlayerMusic(P)

    StartPlayerMusic<public>(P : player):void =
        # Cleanup old loop if any
        StopPlayerMusic(P)
        
        # Start New Loop
        Task := spawn{ PlayMusicPlaylist(P) }
        # Explicit cast to cancelable
        if (set ActiveLoops[P] = option{cancelable[Task]}) {}

    StopPlayerMusic<public>(P : player):void =
        # 1. Cancel the async loop
        if (MaybeTask := ActiveLoops[P], Task := MaybeTask?):
            Task.Cancel()
            if (set ActiveLoops[P] = false) {}
            
        # 2. Stop all potential tracks for THIS player
        # audio_player_device.Stop() affects everyone if not using specific spatial/instanced audio logic,
        # but here we follow the user's "per player" requirement via Verse control.
        # If players are sharing tracks, Stop() might stop it for everyone.
        # RECOMMENDATION to USER: Ensure Audio Players are set to "Can be heard by: Triggering Player" in Editor.
        for (Track : Tracks):
            Track.TrackPlayer.Stop(P)

    PlayMusicPlaylist(P : player)<suspends>:void =
        loop:
            for (Track : Tracks):
                # Print("DEBUG [MusicManager]: Playing track for player.")
                Track.TrackPlayer.Play(P)
                Sleep(Track.Duration)
                # After Sleep, the loop naturally proceeds to next track
