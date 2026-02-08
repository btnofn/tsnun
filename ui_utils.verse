using { /Verse.org/Simulation }
using { /Verse.org/Verse }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Helper to convert string to message
StringToMessage<public><localizes>(S:string):message = "{S}"

# Module-level utility function for number abbreviation
FormatLargeNumber<public>(Input:float, Decimals:int, Prefix:string, Suffix:string)<transacts> : string = 
    var NumEnder : string = ""
    var MainSuffix : string = ""
    var NewInput : float = 0.0

    if(Input >= 10000.0 and Input < 1000000.0):
        set NumEnder = "K"
        set NewInput = (Input / 1000.0)
    else if(Input >= 1000000.0 and Input < 1000000000.0):
        set NumEnder = "M"
        set NewInput = (Input / 1000000.0)
    else if(Input >= 1000000000.0 and Input < 1000000000000.0):
        set NumEnder = "B"
        set NewInput = (Input / 1000000000.0)
    else if(Input >= 1000000000000.0):
        set NumEnder = "T"
        set NewInput = (Input / 1000000000000.0)
    else:
        set NewInput = Input

    # Special Case: Zero
    if (NewInput < 1.0 and NumEnder = ""):
        return "0{Suffix}"

    set MainSuffix = Suffix

    # Convert to string and format
    var String : []char = ToString(NewInput)
    
    MaybeDotIndex := FindChar(String, '.')
    if (DotIndex := MaybeDotIndex?):
        # Determine strict end index based on requested Decimals
        var EndIndex : int = DotIndex
        if (Decimals > 0):
            set EndIndex = Min(DotIndex + Decimals, String.Length - 1)
        else:
            set EndIndex = Max(0, DotIndex - 1)
             
        # Create truncated string
        Truncated := SliceString(String, 0, EndIndex)
        
        # CLEANUP: Remove trailing '0' or '.' if necessary
        # e.g. "10.0" -> "10", "1.50" -> "1.5"
        var CleanString : string = Truncated
        
        # If we asked for decimals but got ".0", strip it?
        # User wants "1.5M" but "10" (not 10.0).
        # Check if ends with .0, .00 etc is hard in Verse without regex.
        # Simple heuristic: If Decimals=0, we define EndIndex before dot, so it is int.
        # If Decimals > 0, we might have 1.5. 
        # Check strict ends:
        # Helper for ends with check manually since EndsWith() doesn't exist
        Len := CleanString.Length
        if (Len > 2, CleanSub := SliceString(CleanString, Len - 2, Len - 1), CleanSub = ".0"):
            set CleanString = SliceString(String, 0, DotIndex - 1)
        else if (Len > 3, CleanSub := SliceString(CleanString, Len - 3, Len - 1), CleanSub = ".00"):
            set CleanString = SliceString(String, 0, DotIndex - 1)

        return "{Prefix}{CleanString}{NumEnder}{MainSuffix}"
    
    return "{Prefix}{ToString(NewInput)}{NumEnder}{MainSuffix}"

# Helper to find char index
FindChar(S:[]char, C:char)<transacts>:?int =
    for (I:=0..S.Length-1):
        if (S[I] = C):
            return option{I}
    return false

# Helper to slice string (inclusive end)
SliceString(S:[]char, Start:int, EndInclusive:int)<transacts>:string =
    var Res : []char = array{}
    if (Start >= 0 and EndInclusive < S.Length):
        for (I:=Start..EndInclusive):
            if (Char := S[I]):
                set Res += array{Char}
    return Res
