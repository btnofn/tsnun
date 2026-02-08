using { /Verse.org/Simulation }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/SceneGraph }

# Configuration Structs
speed_level_def_sg<public> := struct<concrete>:
    @editable Name : string = "Speed Level"
    @editable Price : int = 100
    @editable SpeedMultiplier : float = 1.0

# Modulator Entry for Scene Graph Manager
# Note: We likely still need references to Modulators unless we spawn them?
# We will keep the Array of Devices reference pattern for now to minimize risk, 
# assuming User links them to the GameManager Prefab (if it allows device references)
# OR we find them via Tags (better for pure Scene Graph but complex).
# Given "Migration", let's keep it simple: The Component will have the array.
speed_modulator_entry_sg<public> := struct<concrete>:
    @editable
    TargetMultiplier : float = 1.0

    @editable
    ModulatorDevice : movement_modulator_device = movement_modulator_device{}

# Speed Manager Component
speed_manager_component<public> := class<final_super>(component):

    # Configuration
    @editable
    SpeedLevels : []speed_level_def_sg = array{
        speed_level_def_sg{ Name := "Level 1 (Start)", Price := 0, SpeedMultiplier := 0.50 },
        speed_level_def_sg{ Name := "Level 2", Price := 100, SpeedMultiplier := 0.55 },
        speed_level_def_sg{ Name := "Level 3", Price := 115, SpeedMultiplier := 0.60 },
        speed_level_def_sg{ Name := "Level 4", Price := 132, SpeedMultiplier := 0.65 },
        speed_level_def_sg{ Name := "Level 5", Price := 152, SpeedMultiplier := 0.70 },
        speed_level_def_sg{ Name := "Level 6", Price := 175, SpeedMultiplier := 0.75 },
        speed_level_def_sg{ Name := "Level 7", Price := 201, SpeedMultiplier := 0.80 },
        speed_level_def_sg{ Name := "Level 8", Price := 231, SpeedMultiplier := 0.85 },
        speed_level_def_sg{ Name := "Level 9", Price := 266, SpeedMultiplier := 0.90 },
        speed_level_def_sg{ Name := "Level 10", Price := 306, SpeedMultiplier := 0.95 },
        speed_level_def_sg{ Name := "Level 11", Price := 352, SpeedMultiplier := 1.00 },
        speed_level_def_sg{ Name := "Level 12", Price := 405, SpeedMultiplier := 1.05 },
        speed_level_def_sg{ Name := "Level 13", Price := 465, SpeedMultiplier := 1.10 },
        speed_level_def_sg{ Name := "Level 14", Price := 535, SpeedMultiplier := 1.15 },
        speed_level_def_sg{ Name := "Level 15", Price := 615, SpeedMultiplier := 1.20 },
        speed_level_def_sg{ Name := "Level 16", Price := 708, SpeedMultiplier := 1.25 },
        speed_level_def_sg{ Name := "Level 17", Price := 814, SpeedMultiplier := 1.30 },
        speed_level_def_sg{ Name := "Level 18", Price := 936, SpeedMultiplier := 1.35 },
        speed_level_def_sg{ Name := "Level 19", Price := 1076, SpeedMultiplier := 1.40 },
        speed_level_def_sg{ Name := "Level 20", Price := 1238, SpeedMultiplier := 1.45 },
        speed_level_def_sg{ Name := "Level 21", Price := 1423, SpeedMultiplier := 1.50 },
        speed_level_def_sg{ Name := "Level 22", Price := 1637, SpeedMultiplier := 1.55 },
        speed_level_def_sg{ Name := "Level 23", Price := 1882, SpeedMultiplier := 1.60 },
        speed_level_def_sg{ Name := "Level 24", Price := 2164, SpeedMultiplier := 1.65 },
        speed_level_def_sg{ Name := "Level 25", Price := 2489, SpeedMultiplier := 1.70 },
        speed_level_def_sg{ Name := "Level 26", Price := 2863, SpeedMultiplier := 1.75 },
        speed_level_def_sg{ Name := "Level 27", Price := 3292, SpeedMultiplier := 1.80 },
        speed_level_def_sg{ Name := "Level 28", Price := 3786, SpeedMultiplier := 1.85 },
        speed_level_def_sg{ Name := "Level 29", Price := 4354, SpeedMultiplier := 1.90 },
        speed_level_def_sg{ Name := "Level 30", Price := 5007, SpeedMultiplier := 1.95 },
        speed_level_def_sg{ Name := "Level 31", Price := 5758, SpeedMultiplier := 2.00 },
        speed_level_def_sg{ Name := "Level 32", Price := 6621, SpeedMultiplier := 2.05 },
        speed_level_def_sg{ Name := "Level 33", Price := 7614, SpeedMultiplier := 2.10 },
        speed_level_def_sg{ Name := "Level 34", Price := 8757, SpeedMultiplier := 2.15 },
        speed_level_def_sg{ Name := "Level 35", Price := 10070, SpeedMultiplier := 2.20 },
        speed_level_def_sg{ Name := "Level 36", Price := 11580, SpeedMultiplier := 2.25 },
        speed_level_def_sg{ Name := "Level 37", Price := 13318, SpeedMultiplier := 2.30 },
        speed_level_def_sg{ Name := "Level 38", Price := 15315, SpeedMultiplier := 2.35 },
        speed_level_def_sg{ Name := "Level 39", Price := 17612, SpeedMultiplier := 2.40 },
        speed_level_def_sg{ Name := "Level 40", Price := 20254, SpeedMultiplier := 2.45 },
        speed_level_def_sg{ Name := "Level 41", Price := 23292, SpeedMultiplier := 2.50 },
        speed_level_def_sg{ Name := "Level 42", Price := 26786, SpeedMultiplier := 2.55 },
        speed_level_def_sg{ Name := "Level 43", Price := 30804, SpeedMultiplier := 2.60 },
        speed_level_def_sg{ Name := "Level 44", Price := 35425, SpeedMultiplier := 2.65 },
        speed_level_def_sg{ Name := "Level 45", Price := 40739, SpeedMultiplier := 2.70 },
        speed_level_def_sg{ Name := "Level 46", Price := 46850, SpeedMultiplier := 2.75 },
        speed_level_def_sg{ Name := "Level 47", Price := 53877, SpeedMultiplier := 2.80 },
        speed_level_def_sg{ Name := "Level 48", Price := 61958, SpeedMultiplier := 2.85 },
        speed_level_def_sg{ Name := "Level 49", Price := 71252, SpeedMultiplier := 2.90 },
        speed_level_def_sg{ Name := "Level 50", Price := 81940, SpeedMultiplier := 2.95 },
        speed_level_def_sg{ Name := "Level 51", Price := 94231, SpeedMultiplier := 3.00 },
        speed_level_def_sg{ Name := "Level 52", Price := 108366, SpeedMultiplier := 3.05 },
        speed_level_def_sg{ Name := "Level 53", Price := 124621, SpeedMultiplier := 3.10 },
        speed_level_def_sg{ Name := "Level 54", Price := 143314, SpeedMultiplier := 3.15 },
        speed_level_def_sg{ Name := "Level 55", Price := 164811, SpeedMultiplier := 3.20 },
        speed_level_def_sg{ Name := "Level 56", Price := 189532, SpeedMultiplier := 3.25 },
        speed_level_def_sg{ Name := "Level 57", Price := 217962, SpeedMultiplier := 3.30 },
        speed_level_def_sg{ Name := "Level 58", Price := 250657, SpeedMultiplier := 3.35 },
        speed_level_def_sg{ Name := "Level 59", Price := 288255, SpeedMultiplier := 3.40 },
        speed_level_def_sg{ Name := "Level 60", Price := 331493, SpeedMultiplier := 3.45 },
        speed_level_def_sg{ Name := "Level 61", Price := 381217, SpeedMultiplier := 3.50 },
        speed_level_def_sg{ Name := "Level 62", Price := 438400, SpeedMultiplier := 3.55 },
        speed_level_def_sg{ Name := "Level 63", Price := 504160, SpeedMultiplier := 3.60 },
        speed_level_def_sg{ Name := "Level 64", Price := 579784, SpeedMultiplier := 3.65 },
        speed_level_def_sg{ Name := "Level 65", Price := 666751, SpeedMultiplier := 3.70 },
        speed_level_def_sg{ Name := "Level 66", Price := 766764, SpeedMultiplier := 3.75 },
        speed_level_def_sg{ Name := "Level 67", Price := 881779, SpeedMultiplier := 3.80 },
        speed_level_def_sg{ Name := "Level 68", Price := 1014046, SpeedMultiplier := 3.85 },
        speed_level_def_sg{ Name := "Level 69", Price := 1166152, SpeedMultiplier := 3.90 },
        speed_level_def_sg{ Name := "Level 70", Price := 1341075, SpeedMultiplier := 3.95 },
        speed_level_def_sg{ Name := "Level 71", Price := 1542237, SpeedMultiplier := 4.00 },
        speed_level_def_sg{ Name := "Level 72", Price := 1773572, SpeedMultiplier := 4.05 },
        speed_level_def_sg{ Name := "Level 73", Price := 2039608, SpeedMultiplier := 4.10 },
        speed_level_def_sg{ Name := "Level 74", Price := 2345549, SpeedMultiplier := 4.15 },
        speed_level_def_sg{ Name := "Level 75", Price := 2697381, SpeedMultiplier := 4.20 },
        speed_level_def_sg{ Name := "Level 76", Price := 3101989, SpeedMultiplier := 4.25 },
        speed_level_def_sg{ Name := "Level 77", Price := 3567287, SpeedMultiplier := 4.30 },
        speed_level_def_sg{ Name := "Level 78", Price := 4102380, SpeedMultiplier := 4.35 },
        speed_level_def_sg{ Name := "Level 79", Price := 4717737, SpeedMultiplier := 4.40 },
        speed_level_def_sg{ Name := "Level 80", Price := 5425397, SpeedMultiplier := 4.45 },
        speed_level_def_sg{ Name := "Level 81", Price := 6239207, SpeedMultiplier := 4.50 },
        speed_level_def_sg{ Name := "Level 82", Price := 7175088, SpeedMultiplier := 4.55 },
        speed_level_def_sg{ Name := "Level 83", Price := 8251351, SpeedMultiplier := 4.60 },
        speed_level_def_sg{ Name := "Level 84", Price := 9489054, SpeedMultiplier := 4.65 },
        speed_level_def_sg{ Name := "Level 85", Price := 10912412, SpeedMultiplier := 4.70 },
        speed_level_def_sg{ Name := "Level 86", Price := 12549274, SpeedMultiplier := 4.75 },
        speed_level_def_sg{ Name := "Level 87", Price := 14431665, SpeedMultiplier := 4.80 },
        speed_level_def_sg{ Name := "Level 88", Price := 16596414, SpeedMultiplier := 4.85 },
        speed_level_def_sg{ Name := "Level 89", Price := 19085877, SpeedMultiplier := 4.90 },
        speed_level_def_sg{ Name := "Level 90", Price := 21948758, SpeedMultiplier := 4.95 },
        speed_level_def_sg{ Name := "Level 91", Price := 25241072, SpeedMultiplier := 5.00 },
        speed_level_def_sg{ Name := "Level 92", Price := 29027233, SpeedMultiplier := 5.05 },
        speed_level_def_sg{ Name := "Level 93", Price := 33381317, SpeedMultiplier := 5.10 },
        speed_level_def_sg{ Name := "Level 94", Price := 38388515, SpeedMultiplier := 5.15 },
        speed_level_def_sg{ Name := "Level 95", Price := 44146792, SpeedMultiplier := 5.20 },
        speed_level_def_sg{ Name := "Level 96", Price := 50768811, SpeedMultiplier := 5.25 },
        speed_level_def_sg{ Name := "Level 97", Price := 58384133, SpeedMultiplier := 5.30 },
        speed_level_def_sg{ Name := "Level 98", Price := 67141753, SpeedMultiplier := 5.35 },
        speed_level_def_sg{ Name := "Level 99", Price := 77213016, SpeedMultiplier := 5.40 },
        speed_level_def_sg{ Name := "Level 100", Price := 88794968, SpeedMultiplier := 5.45 },
        speed_level_def_sg{ Name := "Level 101", Price := 102114213, SpeedMultiplier := 5.50 },
        speed_level_def_sg{ Name := "Level 102", Price := 117431345, SpeedMultiplier := 5.55 },
        speed_level_def_sg{ Name := "Level 103", Price := 135046047, SpeedMultiplier := 5.60 },
        speed_level_def_sg{ Name := "Level 104", Price := 155302954, SpeedMultiplier := 5.65 },
        speed_level_def_sg{ Name := "Level 105", Price := 178598397, SpeedMultiplier := 5.70 },
        speed_level_def_sg{ Name := "Level 106", Price := 205388156, SpeedMultiplier := 5.75 },
        speed_level_def_sg{ Name := "Level 107", Price := 236196380, SpeedMultiplier := 5.80 },
        speed_level_def_sg{ Name := "Level 108", Price := 271625837, SpeedMultiplier := 5.85 },
        speed_level_def_sg{ Name := "Level 109", Price := 312369712, SpeedMultiplier := 5.90 },
        speed_level_def_sg{ Name := "Level 110", Price := 359225169, SpeedMultiplier := 5.95 },
        speed_level_def_sg{ Name := "Level 111", Price := 413108945, SpeedMultiplier := 6.00 },
        speed_level_def_sg{ Name := "Level 112", Price := 475075286, SpeedMultiplier := 6.05 },
        speed_level_def_sg{ Name := "Level 113", Price := 546336579, SpeedMultiplier := 6.10 },
        speed_level_def_sg{ Name := "Level 114", Price := 628287066, SpeedMultiplier := 6.15 },
        speed_level_def_sg{ Name := "Level 115", Price := 722530126, SpeedMultiplier := 6.20 },
        speed_level_def_sg{ Name := "Level 116", Price := 830909645, SpeedMultiplier := 6.25 },
        speed_level_def_sg{ Name := "Level 117", Price := 955546092, SpeedMultiplier := 6.30 },
        speed_level_def_sg{ Name := "Level 118", Price := 1098878006, SpeedMultiplier := 6.35 },
        speed_level_def_sg{ Name := "Level 119", Price := 1263709707, SpeedMultiplier := 6.40 },
        speed_level_def_sg{ Name := "Level 120", Price := 1453266163, SpeedMultiplier := 6.45 },
        speed_level_def_sg{ Name := "Level 121", Price := 1671256087, SpeedMultiplier := 6.50 },
        speed_level_def_sg{ Name := "Level 122", Price := 1921944500, SpeedMultiplier := 6.55 },
        speed_level_def_sg{ Name := "Level 123", Price := 2210236175, SpeedMultiplier := 6.60 },
        speed_level_def_sg{ Name := "Level 124", Price := 2541771602, SpeedMultiplier := 6.65 },
        speed_level_def_sg{ Name := "Level 125", Price := 2923037342, SpeedMultiplier := 6.70 },
        speed_level_def_sg{ Name := "Level 126", Price := 3361492943, SpeedMultiplier := 6.75 },
        speed_level_def_sg{ Name := "Level 127", Price := 3865716884, SpeedMultiplier := 6.80 },
        speed_level_def_sg{ Name := "Level 128", Price := 4445574417, SpeedMultiplier := 6.85 },
        speed_level_def_sg{ Name := "Level 129", Price := 5112410580, SpeedMultiplier := 6.90 },
        speed_level_def_sg{ Name := "Level 130", Price := 5879272167, SpeedMultiplier := 6.95 },
        speed_level_def_sg{ Name := "Level 131", Price := 6761162992, SpeedMultiplier := 7.00 },
        speed_level_def_sg{ Name := "Level 132", Price := 7775337440, SpeedMultiplier := 7.05 },
        speed_level_def_sg{ Name := "Level 133", Price := 8941638056, SpeedMultiplier := 7.10 },
        speed_level_def_sg{ Name := "Level 134", Price := 10282883765, SpeedMultiplier := 7.15 },
        speed_level_def_sg{ Name := "Level 135", Price := 11825316330, SpeedMultiplier := 7.20 },
        speed_level_def_sg{ Name := "Level 136", Price := 13599113779, SpeedMultiplier := 7.25 },
        speed_level_def_sg{ Name := "Level 137", Price := 15638980846, SpeedMultiplier := 7.30 },
        speed_level_def_sg{ Name := "Level 138", Price := 17984827973, SpeedMultiplier := 7.35 },
        speed_level_def_sg{ Name := "Level 139", Price := 20682552169, SpeedMultiplier := 7.40 },
        speed_level_def_sg{ Name := "Level 140", Price := 23784934994, SpeedMultiplier := 7.45 },
        speed_level_def_sg{ Name := "Level 141", Price := 27352675243, SpeedMultiplier := 7.50 },
        speed_level_def_sg{ Name := "Level 142", Price := 31455576530, SpeedMultiplier := 7.55 },
        speed_level_def_sg{ Name := "Level 143", Price := 36173913009, SpeedMultiplier := 7.60 },
        speed_level_def_sg{ Name := "Level 144", Price := 41599999960, SpeedMultiplier := 7.65 },
        speed_level_def_sg{ Name := "Level 145", Price := 47839999954, SpeedMultiplier := 7.70 },
        speed_level_def_sg{ Name := "Level 146", Price := 55015999948, SpeedMultiplier := 7.75 },
        speed_level_def_sg{ Name := "Level 147", Price := 63268399940, SpeedMultiplier := 7.80 },
        speed_level_def_sg{ Name := "Level 148", Price := 72758659931, SpeedMultiplier := 7.85 },
        speed_level_def_sg{ Name := "Level 149", Price := 83672458920, SpeedMultiplier := 7.90 },
        speed_level_def_sg{ Name := "Level 150", Price := 96223327758, SpeedMultiplier := 7.95 },
        speed_level_def_sg{ Name := "Level 151", Price := 110656826922, SpeedMultiplier := 8.00 },
        speed_level_def_sg{ Name := "Level 152", Price := 127255350960, SpeedMultiplier := 8.05 },
        speed_level_def_sg{ Name := "Level 153", Price := 146343653604, SpeedMultiplier := 8.10 },
        speed_level_def_sg{ Name := "Level 154", Price := 168295201645, SpeedMultiplier := 8.15 },
        speed_level_def_sg{ Name := "Level 155", Price := 193539481892, SpeedMultiplier := 8.20 },
        speed_level_def_sg{ Name := "Level 156", Price := 222570404176, SpeedMultiplier := 8.25 },
        speed_level_def_sg{ Name := "Level 157", Price := 255955964802, SpeedMultiplier := 8.30 },
        speed_level_def_sg{ Name := "Level 158", Price := 294349359522, SpeedMultiplier := 8.35 },
        speed_level_def_sg{ Name := "Level 159", Price := 338501763451, SpeedMultiplier := 8.40 },
        speed_level_def_sg{ Name := "Level 160", Price := 389277027968, SpeedMultiplier := 8.45 },
        speed_level_def_sg{ Name := "Level 161", Price := 447668582163, SpeedMultiplier := 8.50 },
        speed_level_def_sg{ Name := "Level 162", Price := 514818869488, SpeedMultiplier := 8.55 },
        speed_level_def_sg{ Name := "Level 163", Price := 592041699911, SpeedMultiplier := 8.60 },
        speed_level_def_sg{ Name := "Level 164", Price := 680847954898, SpeedMultiplier := 8.65 },
        speed_level_def_sg{ Name := "Level 165", Price := 782975148132, SpeedMultiplier := 8.70 },
        speed_level_def_sg{ Name := "Level 166", Price := 900421420352, SpeedMultiplier := 8.75 },
        speed_level_def_sg{ Name := "Level 167", Price := 1035484633405, SpeedMultiplier := 8.80 },
        speed_level_def_sg{ Name := "Level 168", Price := 1190807328416, SpeedMultiplier := 8.85 },
        speed_level_def_sg{ Name := "Level 169", Price := 1369428427678, SpeedMultiplier := 8.90 },
        speed_level_def_sg{ Name := "Level 170", Price := 1574842691830, SpeedMultiplier := 8.95 },
        speed_level_def_sg{ Name := "Level 171", Price := 1811069095604, SpeedMultiplier := 9.00 },
        speed_level_def_sg{ Name := "Level 172", Price := 2082729459945, SpeedMultiplier := 9.05 },
        speed_level_def_sg{ Name := "Level 173", Price := 2395138878937, SpeedMultiplier := 9.10 },
        speed_level_def_sg{ Name := "Level 174", Price := 2754409710777, SpeedMultiplier := 9.15 },
        speed_level_def_sg{ Name := "Level 175", Price := 3167571167394, SpeedMultiplier := 9.20 },
        speed_level_def_sg{ Name := "Level 176", Price := 3642706842503, SpeedMultiplier := 9.25 },
        speed_level_def_sg{ Name := "Level 177", Price := 4189112868878, SpeedMultiplier := 9.30 },
        speed_level_def_sg{ Name := "Level 178", Price := 4817479799210, SpeedMultiplier := 9.35 },
        speed_level_def_sg{ Name := "Level 179", Price := 5540101769092, SpeedMultiplier := 9.40 },
        speed_level_def_sg{ Name := "Level 180", Price := 6371117034455, SpeedMultiplier := 9.45 },
        speed_level_def_sg{ Name := "Level 181", Price := 7326784589624, SpeedMultiplier := 9.50 },
        speed_level_def_sg{ Name := "Level 182", Price := 8425802278067, SpeedMultiplier := 9.55 },
        speed_level_def_sg{ Name := "Level 183", Price := 9689672619777, SpeedMultiplier := 9.60 },
        speed_level_def_sg{ Name := "Level 184", Price := 11143123512744, SpeedMultiplier := 9.65 },
        speed_level_def_sg{ Name := "Level 185", Price := 12814592039656, SpeedMultiplier := 9.70 },
        speed_level_def_sg{ Name := "Level 186", Price := 14736780845604, SpeedMultiplier := 9.75 },
        speed_level_def_sg{ Name := "Level 187", Price := 16947297972445, SpeedMultiplier := 9.80 },
        speed_level_def_sg{ Name := "Level 188", Price := 19489392668311, SpeedMultiplier := 9.85 },
        speed_level_def_sg{ Name := "Level 189", Price := 22412801568558, SpeedMultiplier := 9.90 },
        speed_level_def_sg{ Name := "Level 190", Price := 25774721803842, SpeedMultiplier := 9.95 },
        speed_level_def_sg{ Name := "Level 191", Price := 29640930074418, SpeedMultiplier := 10.00 },
        speed_level_def_sg{ Name := "Level 192", Price := 34087069585581, SpeedMultiplier := 10.05 },
        speed_level_def_sg{ Name := "Level 193", Price := 39200130023418, SpeedMultiplier := 10.10 },
        speed_level_def_sg{ Name := "Level 194", Price := 45080149526930, SpeedMultiplier := 10.15 },
        speed_level_def_sg{ Name := "Level 195", Price := 51842171955970, SpeedMultiplier := 10.20 },
        speed_level_def_sg{ Name := "Level 196", Price := 59618497749366, SpeedMultiplier := 10.25 },
        speed_level_def_sg{ Name := "Level 197", Price := 68561272411770, SpeedMultiplier := 10.30 },
        speed_level_def_sg{ Name := "Level 198", Price := 78845463273536, SpeedMultiplier := 10.35 },
        speed_level_def_sg{ Name := "Level 199", Price := 90672282764566, SpeedMultiplier := 10.40 },
        speed_level_def_sg{ Name := "Level 200", Price := 104273125179251, SpeedMultiplier := 10.45 }
    }

    @editable
    Modulators : []speed_modulator_entry_sg = array{
    speed_modulator_entry_sg{TargetMultiplier := 1.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 1.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 2.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 2.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 3.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 3.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 4.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 4.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 5.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 5.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 6.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 6.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 7.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 7.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 8.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 8.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 9.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 9.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 10.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 10.5, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 11.0, ModulatorDevice := movement_modulator_device{}},
    speed_modulator_entry_sg{TargetMultiplier := 11.5, ModulatorDevice := movement_modulator_device{}}
    }

    # State
    var ActiveShopWidgets : [player]speed_shop_ui = map{}

    OnBeginSimulation<override>():void =
        if (set GlobalSpeedManager[GetSession()] = Self) {}
        # Print("Speed Manager Component Initialized.")

    OnSimulate<override>()<suspends>:void =
        if (set GlobalSpeedManager[GetSession()] = Self) {}
        # Print("Speed Manager Component Simulated.")

    # Helper to calculate Speed for any level
    GetSpeedMultiplier<public>(LevelIdx : int)<transacts>:float =
        return 0.5 + (LevelIdx * 0.05)

    # Helper to calculate Cost for any level
    # Formula: Base 100 * 1.15^(Level-1)
    GetUpgradeCost<public>(LevelIdx : int):int =
        # Try Array First
        if (Def := SpeedLevels[LevelIdx]):
            return Def.Price
        
        # Fallback Formula (approximate curve)
        # We use a simple iterative approach since Pow is float and casting might be messy
        if (LevelIdx = 0):
            return 0 # Level 1 (Start) is Free/Default
        
        var Cost : float = 100.0
        for (I := 1..LevelIdx-1):
            set Cost = Cost * 1.15
        
        var IntCost : int = 100
        if (RC := Round[Cost]):
            set IntCost = RC
            return IntCost
        return IntCost

    # Core Logic: Apply Speed
    ApplySpeed<public>(Player : player, LevelIdx : int):void =
        # Use Formula for robust scaling up to 200+
        TargetMult := GetSpeedMultiplier(LevelIdx)
        
        var BestMod : ?movement_modulator_device = false
        var MinDiff : float = 100000.0
        
        for (Entry : Modulators):
            Diff := Abs(Entry.TargetMultiplier - TargetMult)
            if (Diff < MinDiff):
                set MinDiff = Diff
                set BestMod = option{Entry.ModulatorDevice}
        
        if (ActualMod := BestMod?):
            ActualMod.Activate(Player)
            # # Print("Applied Speed Level {LevelIdx} (Target x{TargetMult}).")

    ResetSpeed<public>(Player : player):void =
        # Find 1.0 modulator
        var BestMod : ?movement_modulator_device = false
        var MinDiff : float = 100000.0
        
        for (Entry : Modulators):
            Diff := Abs(Entry.TargetMultiplier - 1.0)
            if (Diff < MinDiff):
                set MinDiff = Diff
                set BestMod = option{Entry.ModulatorDevice}
        
        if (ActualMod := BestMod?):
            ActualMod.Activate(Player)

    # UI Logic
    ShowSpeedShopUI<public>(Player : player):void =
        RemoveUI(Player)
        
        ShopUI := speed_shop_ui{}
        
        ShopUI.Init(Player, Self) 
        ShopUI.Show()
        
        if (set ActiveShopWidgets[Player] = ShopUI) {}

    RemoveUI(Player : player):void =
        if (UI := ActiveShopWidgets[Player]):
            UI.Hide()
            var NewMap : [player]speed_shop_ui = map{}
            for (Key -> Val : ActiveShopWidgets, Key <> Player):
                if (set NewMap[Key] = Val) {}
            set ActiveShopWidgets = NewMap

    # --- VBucks Integration ---
    StartMonitoring<public>(Player:player):void =
        spawn{ MonitorPurchases(Player) }

    MonitorPurchases(Player:player)<suspends>:void =
        loop:
            Sleep(0.5)
            if (CM := GlobalCommerceManager[GetSession()]):
                # Check Speed 1
                Count1 := CM.GetEntitlementCount(Player, speed_boost_1)
                if (Count1 > 0):
                    Result1 := CM.ConsumeItem(Player, speed_boost_1, ?Count:=1)
                    if (Result1 = true):
                        AttemptUpgradeFree(Player, 1)

                # Check Speed 5
                Count5 := CM.GetEntitlementCount(Player, speed_boost_5)
                if (Count5 > 0):
                    Result5 := CM.ConsumeItem(Player, speed_boost_5, ?Count:=1)
                    if (Result5 = true):
                         AttemptUpgradeFree(Player, 5)

                # Check Speed 10
                Count10 := CM.GetEntitlementCount(Player, speed_boost_10)
                if (Count10 > 0):
                    Result10 := CM.ConsumeItem(Player, speed_boost_10, ?Count:=1)
                    if (Result10 = true):
                        AttemptUpgradeFree(Player, 10)

    AttemptUpgradeFree(Player : player, Jump : int):void =
        if (MM := GetGlobalMapManager()?, PC := MM.GetPersistence(Player)?):
            CurrentLevel := PC.GetSpeedLevel()
            NewLevel := CurrentLevel + Jump
            
            # Print("DEBUG [SPEED PURCHASE]: Free Upgrade +{Jump}. {CurrentLevel} -> {NewLevel}")
            
            PC.SetSpeedLevel(NewLevel)
            ApplySpeed(Player, NewLevel)
            
            if (ShopUI := ActiveShopWidgets[Player]):
                ShopUI.Refresh()
                # Print("DEBUG [SPEED PURCHAsSE]: UI Refreshed.")
            else:
                 # Print("DEBUG [SPEED PURCHASE]: UI Not Found for Refresh.")
