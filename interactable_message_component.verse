using { /Verse.org }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Fortnite.com/Game }

# Helper: String -> Message conversion
S2M<localizes>(value:string)<transacts>: message = "{value}"

interactable_message_component<public> := class<final_super>(basic_interactable_component):

    # Default fallback
    DefaultMessage<localizes> : message = "Interact"
    var MaybeMessage<public> : ?message = false


    # Exposed to UEFN Editor
    @editable
    Message<public> : string = "Interact"
    
    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        # Initialize message from Editor value
        if(Message <> "Interact"):
            SetInteractMessage(Message)

    # Allow runtime updates
    SetInteractMessage<public>(M:string):void =
        Mess := S2M(M)
        set MaybeMessage = option{Mess}
    
    # Override the displayed message
    InteractMessage<override>(Agent:agent)<decides><reads> : message =
        if(Mess := MaybeMessage?):
            return Mess
        else:
            return DefaultMessage