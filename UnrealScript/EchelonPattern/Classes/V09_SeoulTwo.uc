//=============================================================================
// V09_SeoulTwo
//=============================================================================
class V09_SeoulTwo extends EVariable;

var int ammo_found;
var int bumped_objective;
var int Data_Recovered;
var int Esix_NK_out;
var int first_plane_played;
var int hsin_out;
var int IFV_comblock;
var int IFV1_destroyed;
var int IFV2_comblock;
var int IFV2_destroyed;
var int kim_out;
var int laptop_dead;
var int Laser_Complete;
var int Laser_Start;
var int manchu_out;
var int mcc_ahead_played;
var int MCC_Tapped;
var int mrkt1_nk_dead;
var int mrkt1_sk_dead;
var int NoGuard;
var int office_roof_start;
var int pilot_remark_played;
var int PilotA_dead;
var int PilotA_unsafe;
var int PilotAsafe;
var int PilotB_dead;
var int PilotB_unsafe;
var int PilotBsafe;
var int pilots_dead;
var int Pilots_Safe;
var int plane_convo_end;
var int plane_premature_played;
var int planereturn_played;
var int prison_interupt;
var int Radar_speech_played;
var int sam_advance;
var int sam_market_nospawn;
var int seung_yeung_out;
var int SKDoor;
var int soo_out;
var int SpawnNKok;
var int uav_done;
var int UAV_Obj_Played;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "ammo_found =" @ ammo_found $ "LINE_BREAK";
    strOutput = strOutput @ "bumped_objective =" @ bumped_objective $ "LINE_BREAK";
    strOutput = strOutput @ "Data_Recovered =" @ Data_Recovered $ "LINE_BREAK";
    strOutput = strOutput @ "Esix_NK_out =" @ Esix_NK_out $ "LINE_BREAK";
    strOutput = strOutput @ "first_plane_played =" @ first_plane_played $ "LINE_BREAK";
    strOutput = strOutput @ "hsin_out =" @ hsin_out $ "LINE_BREAK";
    strOutput = strOutput @ "IFV_comblock =" @ IFV_comblock $ "LINE_BREAK";
    strOutput = strOutput @ "IFV1_destroyed =" @ IFV1_destroyed $ "LINE_BREAK";
    strOutput = strOutput @ "IFV2_comblock =" @ IFV2_comblock $ "LINE_BREAK";
    strOutput = strOutput @ "IFV2_destroyed =" @ IFV2_destroyed $ "LINE_BREAK";
    strOutput = strOutput @ "kim_out =" @ kim_out $ "LINE_BREAK";
    strOutput = strOutput @ "laptop_dead =" @ laptop_dead $ "LINE_BREAK";
    strOutput = strOutput @ "Laser_Complete =" @ Laser_Complete $ "LINE_BREAK";
    strOutput = strOutput @ "Laser_Start =" @ Laser_Start $ "LINE_BREAK";
    strOutput = strOutput @ "manchu_out =" @ manchu_out $ "LINE_BREAK";
    strOutput = strOutput @ "mcc_ahead_played =" @ mcc_ahead_played $ "LINE_BREAK";
    strOutput = strOutput @ "MCC_Tapped =" @ MCC_Tapped $ "LINE_BREAK";
    strOutput = strOutput @ "mrkt1_nk_dead =" @ mrkt1_nk_dead $ "LINE_BREAK";
    strOutput = strOutput @ "mrkt1_sk_dead =" @ mrkt1_sk_dead $ "LINE_BREAK";
    strOutput = strOutput @ "NoGuard =" @ NoGuard $ "LINE_BREAK";
    strOutput = strOutput @ "office_roof_start =" @ office_roof_start $ "LINE_BREAK";
    strOutput = strOutput @ "pilot_remark_played =" @ pilot_remark_played $ "LINE_BREAK";
    strOutput = strOutput @ "PilotA_dead =" @ PilotA_dead $ "LINE_BREAK";
    strOutput = strOutput @ "PilotA_unsafe =" @ PilotA_unsafe $ "LINE_BREAK";
    strOutput = strOutput @ "PilotAsafe =" @ PilotAsafe $ "LINE_BREAK";
    strOutput = strOutput @ "PilotB_dead =" @ PilotB_dead $ "LINE_BREAK";
    strOutput = strOutput @ "PilotB_unsafe =" @ PilotB_unsafe $ "LINE_BREAK";
    strOutput = strOutput @ "PilotBsafe =" @ PilotBsafe $ "LINE_BREAK";
    strOutput = strOutput @ "pilots_dead =" @ pilots_dead $ "LINE_BREAK";
    strOutput = strOutput @ "Pilots_Safe =" @ Pilots_Safe $ "LINE_BREAK";
    strOutput = strOutput @ "plane_convo_end =" @ plane_convo_end $ "LINE_BREAK";
    strOutput = strOutput @ "plane_premature_played =" @ plane_premature_played $ "LINE_BREAK";
    strOutput = strOutput @ "planereturn_played =" @ planereturn_played $ "LINE_BREAK";
    strOutput = strOutput @ "prison_interupt =" @ prison_interupt $ "LINE_BREAK";
    strOutput = strOutput @ "Radar_speech_played =" @ Radar_speech_played $ "LINE_BREAK";
    strOutput = strOutput @ "sam_advance =" @ sam_advance $ "LINE_BREAK";
    strOutput = strOutput @ "sam_market_nospawn =" @ sam_market_nospawn $ "LINE_BREAK";
    strOutput = strOutput @ "seung_yeung_out =" @ seung_yeung_out $ "LINE_BREAK";
    strOutput = strOutput @ "SKDoor =" @ SKDoor $ "LINE_BREAK";
    strOutput = strOutput @ "soo_out =" @ soo_out $ "LINE_BREAK";
    strOutput = strOutput @ "SpawnNKok =" @ SpawnNKok $ "LINE_BREAK";
    strOutput = strOutput @ "uav_done =" @ uav_done $ "LINE_BREAK";
    strOutput = strOutput @ "UAV_Obj_Played =" @ UAV_Obj_Played $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    ammo_found = 0;
    bumped_objective = 0;
    Data_Recovered = 0;
    Esix_NK_out = 0;
    first_plane_played = 0;
    hsin_out = 0;
    IFV_comblock = 0;
    IFV1_destroyed = 0;
    IFV2_comblock = 0;
    IFV2_destroyed = 0;
    kim_out = 0;
    laptop_dead = 0;
    Laser_Complete = 0;
    Laser_Start = 0;
    manchu_out = 0;
    mcc_ahead_played = 0;
    MCC_Tapped = 0;
    mrkt1_nk_dead = 0;
    mrkt1_sk_dead = 0;
    NoGuard = 0;
    office_roof_start = 0;
    pilot_remark_played = 0;
    PilotA_dead = 0;
    PilotA_unsafe = 0;
    PilotAsafe = 0;
    PilotB_dead = 0;
    PilotB_unsafe = 0;
    PilotBsafe = 0;
    pilots_dead = 0;
    Pilots_Safe = 0;
    plane_convo_end = 0;
    plane_premature_played = 0;
    planereturn_played = 0;
    prison_interupt = 0;
    Radar_speech_played = 0;
    sam_advance = 0;
    sam_market_nospawn = 0;
    seung_yeung_out = 0;
    SKDoor = 0;
    soo_out = 0;
    SpawnNKok = 0;
    uav_done = 0;
    UAV_Obj_Played = 0;
}

