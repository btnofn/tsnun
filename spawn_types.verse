using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/Random }

# Enum for selecting the type of object to spawn
spawn_type_enum<public> := enum:
    # Lava Zone Type
    Lava_Default

# Factory function to create entity from Enum
GetEntityFromSpawnType<public>(Type : spawn_type_enum) : entity =
    case(Type):
        spawn_type_enum.Lava_Default => entity{}
