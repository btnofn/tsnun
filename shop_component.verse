using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/SceneGraph }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }

# Shop Component (Scene Graph)
# Add this to a Prefab with a Mesh and Interactable Component.
shop_component<public> := class<final_super>(component):

    @editable
    ShopType : shop_type_enum = shop_type_enum.Speed

    OnBeginSimulation<override>():void =
        # Print("DEBUG: Shop Component Initialized.")
        # Find Interactable Component on this Entity
        if (Interactable := Entity.GetComponent[interactable_message_component]):
            # Print("DEBUG: Found Interactable for Shop. Subscribing...")
            Interactable.SucceededEvent.Subscribe(OnInteracted)
        else:
            # Print("CRITICAL: shop_component requires an interactable_message_component sibling!")

    OnInteracted(Agent : agent):void =
        # Print("DEBUG: Shop Interaction Detected!")
        if (Player := player[Agent]):
            OpenShop(Player)
        else:
            # Print("DEBUG: Agent is not a player.")

    OpenShop(Player : player):void =
        # Print("DEBUG: OpenShop called")
        case(ShopType):
            shop_type_enum.Speed =>
                if (Mgr := GlobalSpeedManager[GetSession()]):
                    Mgr.ShowSpeedShopUI(Player)
                else:
                    # Print("ERROR: GlobalSpeedManager NOT FOUND")
            shop_type_enum.Carry =>
                if (Mgr := GlobalCarryManager[GetSession()]):
                    Mgr.ShowCarryShopUI(Player)
                else:
                    # Print("ERROR: GlobalCarryManager NOT FOUND")
            shop_type_enum.Rebirth =>
                if (Mgr := GlobalRebirthManager[GetSession()]):
                    # Print("DEBUG: Calling ShowRebirthShopUI...")
                    Mgr.ShowRebirthShopUI(Player)
                else:
                    # Print("ERROR: GlobalRebirthManager NOT FOUND")
            _ =>
                # Print("Shop Type Not Implemented Yet")
