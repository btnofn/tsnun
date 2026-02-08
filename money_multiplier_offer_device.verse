using { /Verse.org/Simulation }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }

# Triggers the X2 Money Offer when a player enters the volume.
money_multiplier_offer_device<public> := class(creative_device):

    @editable
    TriggerVolumes : []volume_device = array{}

    OnBegin<override>():void =
        for (Volume : TriggerVolumes):
            Volume.AgentEntersEvent.Subscribe(OnAgentEntered)

    OnAgentEntered(Agent : agent):void =
        # Print("Agent Entered a TriggerVolume")
        if (P := player[Agent]):
            spawn{ CheckAndShowOffer(P) }
            # Print("Spawned 'CheckAndShowOffer' for Agent Entered TriggerVolume")
            
    CheckAndShowOffer(P : player)<suspends>:void =
        # Wait for CommerceManager (Retry Loop)
        loop:
            if (CM := GlobalCommerceManager[GetSession()]):
                HasIt := CM.HasMultiplierX2(P)
                if (HasIt?):
                    # Already owned.
                    # Print("Player already has X2 Multiplier.")
                    break
                else:
                    # 2. Show Offer
                    CM.ShowMultiplierX2(P)
                    # Print("Triggered X2 Offer for Player.")
                    break
            else:
                # Print("Waiting for GlobalCommerceManager...")
                Sleep(1.0)
