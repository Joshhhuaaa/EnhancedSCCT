//=============================================================================
// V10_Bathhouse
//=============================================================================
class V10_Bathhouse extends EVariable;

var int Bomb_01_Defused;
var int Bomb_01_Timed_Out;
var int Bomb_02_Defused;
var int Bomb_02_Timed_Out;
var int Bomb_03_Defused;
var int Bomb_03_Timed_Out;
var int BombDefusalCompleted;
var int BonusObjectiveCompleted;
var int ComSummaryModeActive;
var int ISDF_Located;
var int LightShuttersPatternNumber;
var int MeetingPlaying;
var int MeetingReady;
var int OBJ_10_P_10;
var int OppObjCompleted;
var int PrivateBaths_Conversation01_Playing;
var int Reception_Conversation01_Playing;
var int SamKiller;
var int SecondaryObjCompleted;
var int SpyRoomConvEndedNormally;
var int UpdateLightShuttersPattern;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "Bomb_01_Defused =" @ Bomb_01_Defused $ "LINE_BREAK";
    strOutput = strOutput @ "Bomb_01_Timed_Out =" @ Bomb_01_Timed_Out $ "LINE_BREAK";
    strOutput = strOutput @ "Bomb_02_Defused =" @ Bomb_02_Defused $ "LINE_BREAK";
    strOutput = strOutput @ "Bomb_02_Timed_Out =" @ Bomb_02_Timed_Out $ "LINE_BREAK";
    strOutput = strOutput @ "Bomb_03_Defused =" @ Bomb_03_Defused $ "LINE_BREAK";
    strOutput = strOutput @ "Bomb_03_Timed_Out =" @ Bomb_03_Timed_Out $ "LINE_BREAK";
    strOutput = strOutput @ "BombDefusalCompleted =" @ BombDefusalCompleted $ "LINE_BREAK";
    strOutput = strOutput @ "BonusObjectiveCompleted =" @ BonusObjectiveCompleted $ "LINE_BREAK";
    strOutput = strOutput @ "ComSummaryModeActive =" @ ComSummaryModeActive $ "LINE_BREAK";
    strOutput = strOutput @ "ISDF_Located =" @ ISDF_Located $ "LINE_BREAK";
    strOutput = strOutput @ "LightShuttersPatternNumber =" @ LightShuttersPatternNumber $ "LINE_BREAK";
    strOutput = strOutput @ "MeetingPlaying =" @ MeetingPlaying $ "LINE_BREAK";
    strOutput = strOutput @ "MeetingReady =" @ MeetingReady $ "LINE_BREAK";
    strOutput = strOutput @ "OBJ_10_P_10 =" @ OBJ_10_P_10 $ "LINE_BREAK";
    strOutput = strOutput @ "OppObjCompleted =" @ OppObjCompleted $ "LINE_BREAK";
    strOutput = strOutput @ "PrivateBaths_Conversation01_Playing =" @ PrivateBaths_Conversation01_Playing $ "LINE_BREAK";
    strOutput = strOutput @ "Reception_Conversation01_Playing =" @ Reception_Conversation01_Playing $ "LINE_BREAK";
    strOutput = strOutput @ "SamKiller =" @ SamKiller $ "LINE_BREAK";
    strOutput = strOutput @ "SecondaryObjCompleted =" @ SecondaryObjCompleted $ "LINE_BREAK";
    strOutput = strOutput @ "SpyRoomConvEndedNormally =" @ SpyRoomConvEndedNormally $ "LINE_BREAK";
    strOutput = strOutput @ "UpdateLightShuttersPattern =" @ UpdateLightShuttersPattern $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    Bomb_01_Defused = 0;
    Bomb_01_Timed_Out = 0;
    Bomb_02_Defused = 0;
    Bomb_02_Timed_Out = 0;
    Bomb_03_Defused = 0;
    Bomb_03_Timed_Out = 0;
    BombDefusalCompleted = 0;
    BonusObjectiveCompleted = 0;
    ComSummaryModeActive = 0;
    ISDF_Located = 0;
    LightShuttersPatternNumber = 34;
    MeetingPlaying = 0;
    MeetingReady = 0;
    OBJ_10_P_10 = 0;
    OppObjCompleted = 0;
    PrivateBaths_Conversation01_Playing = 0;
    Reception_Conversation01_Playing = 0;
    SamKiller = 0;
    SecondaryObjCompleted = 0;
    SpyRoomConvEndedNormally = 0;
    UpdateLightShuttersPattern = 1;
}

