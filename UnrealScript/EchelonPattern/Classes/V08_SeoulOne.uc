//=============================================================================
// V08_SeoulOne
//=============================================================================
class V08_SeoulOne extends EVariable;

var int B10_completed;
var int Bong_IN;
var int C4_door_opened;
var int C4_explode;
var int C4_std_conv_completed;
var int C4_std_conv_started;
var int Dead_People;
var int Debug_C4;
var int Elev_door_first_opening;
var int Elev_door_opened;
var int Elevator_is_safe;
var int Elite_Interro_ON_air;
var int Elite_near_bomb;
var int Feng_IN;
var int Gs_ammo;
var int Gs_medkit;
var int Ignore_FreakOut;
var int Ignore_whole_fight;
var int Ignorer2eRet;
var int Interro_Li;
var int Interro_Soo;
var int Jump_back_pos;
var int Kwan_IN;
var int Kwang_IN;
var int Manchu_IN;
var int MCC1_closed;
var int NPC_03_dead;
var int NPC_FreakOut;
var int NPC_seq;
var int One_Dead;
var int P10_completed;
var int P30_completed;
var int S10_completed;
var int S10_failed;
var int Sam_IN;
var int Sam_IN_elevator;
var int Sam_in_MCC1;
var int Speaker_anticipate;
var int Speaker_Disabled;
var int SpeakerA_Disabled;
var int SpeakerB_Disabled;
var int SpeakerC_Disabled;
var int Sun_IN;
var int Sw_Techs_dead;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "B10_completed =" @ B10_completed $ "LINE_BREAK";
    strOutput = strOutput @ "Bong_IN =" @ Bong_IN $ "LINE_BREAK";
    strOutput = strOutput @ "C4_door_opened =" @ C4_door_opened $ "LINE_BREAK";
    strOutput = strOutput @ "C4_explode =" @ C4_explode $ "LINE_BREAK";
    strOutput = strOutput @ "C4_std_conv_completed =" @ C4_std_conv_completed $ "LINE_BREAK";
    strOutput = strOutput @ "C4_std_conv_started =" @ C4_std_conv_started $ "LINE_BREAK";
    strOutput = strOutput @ "Dead_People =" @ Dead_People $ "LINE_BREAK";
    strOutput = strOutput @ "Debug_C4 =" @ Debug_C4 $ "LINE_BREAK";
    strOutput = strOutput @ "Elev_door_first_opening =" @ Elev_door_first_opening $ "LINE_BREAK";
    strOutput = strOutput @ "Elev_door_opened =" @ Elev_door_opened $ "LINE_BREAK";
    strOutput = strOutput @ "Elevator_is_safe =" @ Elevator_is_safe $ "LINE_BREAK";
    strOutput = strOutput @ "Elite_Interro_ON_air =" @ Elite_Interro_ON_air $ "LINE_BREAK";
    strOutput = strOutput @ "Elite_near_bomb =" @ Elite_near_bomb $ "LINE_BREAK";
    strOutput = strOutput @ "Feng_IN =" @ Feng_IN $ "LINE_BREAK";
    strOutput = strOutput @ "Gs_ammo =" @ Gs_ammo $ "LINE_BREAK";
    strOutput = strOutput @ "Gs_medkit =" @ Gs_medkit $ "LINE_BREAK";
    strOutput = strOutput @ "Ignore_FreakOut =" @ Ignore_FreakOut $ "LINE_BREAK";
    strOutput = strOutput @ "Ignore_whole_fight =" @ Ignore_whole_fight $ "LINE_BREAK";
    strOutput = strOutput @ "Ignorer2eRet =" @ Ignorer2eRet $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_Li =" @ Interro_Li $ "LINE_BREAK";
    strOutput = strOutput @ "Interro_Soo =" @ Interro_Soo $ "LINE_BREAK";
    strOutput = strOutput @ "Jump_back_pos =" @ Jump_back_pos $ "LINE_BREAK";
    strOutput = strOutput @ "Kwan_IN =" @ Kwan_IN $ "LINE_BREAK";
    strOutput = strOutput @ "Kwang_IN =" @ Kwang_IN $ "LINE_BREAK";
    strOutput = strOutput @ "Manchu_IN =" @ Manchu_IN $ "LINE_BREAK";
    strOutput = strOutput @ "MCC1_closed =" @ MCC1_closed $ "LINE_BREAK";
    strOutput = strOutput @ "NPC_03_dead =" @ NPC_03_dead $ "LINE_BREAK";
    strOutput = strOutput @ "NPC_FreakOut =" @ NPC_FreakOut $ "LINE_BREAK";
    strOutput = strOutput @ "NPC_seq =" @ NPC_seq $ "LINE_BREAK";
    strOutput = strOutput @ "One_Dead =" @ One_Dead $ "LINE_BREAK";
    strOutput = strOutput @ "P10_completed =" @ P10_completed $ "LINE_BREAK";
    strOutput = strOutput @ "P30_completed =" @ P30_completed $ "LINE_BREAK";
    strOutput = strOutput @ "S10_completed =" @ S10_completed $ "LINE_BREAK";
    strOutput = strOutput @ "S10_failed =" @ S10_failed $ "LINE_BREAK";
    strOutput = strOutput @ "Sam_IN =" @ Sam_IN $ "LINE_BREAK";
    strOutput = strOutput @ "Sam_IN_elevator =" @ Sam_IN_elevator $ "LINE_BREAK";
    strOutput = strOutput @ "Sam_in_MCC1 =" @ Sam_in_MCC1 $ "LINE_BREAK";
    strOutput = strOutput @ "Speaker_anticipate =" @ Speaker_anticipate $ "LINE_BREAK";
    strOutput = strOutput @ "Speaker_Disabled =" @ Speaker_Disabled $ "LINE_BREAK";
    strOutput = strOutput @ "SpeakerA_Disabled =" @ SpeakerA_Disabled $ "LINE_BREAK";
    strOutput = strOutput @ "SpeakerB_Disabled =" @ SpeakerB_Disabled $ "LINE_BREAK";
    strOutput = strOutput @ "SpeakerC_Disabled =" @ SpeakerC_Disabled $ "LINE_BREAK";
    strOutput = strOutput @ "Sun_IN =" @ Sun_IN $ "LINE_BREAK";
    strOutput = strOutput @ "Sw_Techs_dead =" @ Sw_Techs_dead $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    B10_completed = 0;
    Bong_IN = 0;
    C4_door_opened = 0;
    C4_explode = 0;
    C4_std_conv_completed = 0;
    C4_std_conv_started = 0;
    Dead_People = 0;
    Debug_C4 = 0;
    Elev_door_first_opening = 0;
    Elev_door_opened = 0;
    Elevator_is_safe = 0;
    Elite_Interro_ON_air = 0;
    Elite_near_bomb = 0;
    Feng_IN = 0;
    Gs_ammo = 0;
    Gs_medkit = 0;
    Ignore_FreakOut = 1;
    Ignore_whole_fight = 0;
    Ignorer2eRet = 1;
    Interro_Li = 0;
    Interro_Soo = 0;
    Jump_back_pos = 0;
    Kwan_IN = 1;
    Kwang_IN = 0;
    Manchu_IN = 0;
    MCC1_closed = 0;
    NPC_03_dead = 0;
    NPC_FreakOut = 0;
    NPC_seq = 0;
    One_Dead = 0;
    P10_completed = 0;
    P30_completed = 0;
    S10_completed = 0;
    S10_failed = 0;
    Sam_IN = 0;
    Sam_IN_elevator = 0;
    Sam_in_MCC1 = 0;
    Speaker_anticipate = 1;
    Speaker_Disabled = 0;
    SpeakerA_Disabled = 0;
    SpeakerB_Disabled = 0;
    SpeakerC_Disabled = 0;
    Sun_IN = 1;
    Sw_Techs_dead = 0;
}

