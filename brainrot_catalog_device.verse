using { /Verse.org/Simulation }
using { /Fortnite.com/Devices }
using { /Verse.org/Random }

# Central Database for Brainrots
# Place this once in the map and reference it in Zones
# Central Database for Brainrots
# Place this once in the map and reference it in Zones
var GlobalBrainrotCatalog : weak_map(session, brainrot_catalog_component) = map{}

brainrot_catalog_device<public> := class(creative_device):

    @editable
    Catalog : []brainrot_type = array{}

    OnBegin<override>()<suspends>:void =
        #if (set GlobalBrainrotCatalog[GetSession()] = Self) {}
        Print("BrainrotCatalog: Initialized with {Catalog.Length} entries.")

    GetRandomBrainrot<public>() : ?brainrot_type =
        # Simple weighted random or uniform for now
        if (Catalog.Length > 0):
            # TODO: Implement Weighted Random
            Index := GetRandomInt(0, Catalog.Length - 1)
            if (Item := Catalog[Index]):
                return option{Item}
        return false

    GetBrainrotByID<public>(ID : string) : ?brainrot_type =
        for (Item : Catalog):
             if (Item.ID = ID):
                return option{Item}
        return false

    GetRandomBrainrotFromFilter<public>(AllowedIDs : []string) : ?brainrot_type =
        # 1. Build list of allowed entries
        var Pool : []brainrot_type = array{}
        if (AllowedIDs.Length = 0):
            set Pool = Catalog # If filter empty, allow all? Or none? User discretion. 
            # Usually empty array implies "All" in config, or "None". Let's assume All for now.
        else:
            for (Item : Catalog):
                for (Allowed : AllowedIDs):
                    if (Item.ID = Allowed):
                        set Pool += array{Item}
        
        # 2. Pick Random
        if (Pool.Length > 0):
            Index := GetRandomInt(0, Pool.Length - 1)
            if (Item := Pool[Index]):
                return option{Item}
        
        return false
