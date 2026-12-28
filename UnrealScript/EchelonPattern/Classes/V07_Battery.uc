//=============================================================================
// V07_Battery
//=============================================================================
class V07_Battery extends EVariable;

var int AbortCodesObtained;
var int BaseOnRedAlert;
var int BIOSObjectiveComplete;
var int DoorCodeInterogation;
var int FoundFirstLog;
var int FoundLastLog;
var int FoundSecondLog;
var int FoundThirdLog;
var int InsertionCommFinished;
var int LauncherPanelOpen;
var int MissileAHacked;
var int MissileBHacked;
var int MissileObjectiveComplete;
var int PassedThroughTimerCheckpoint;
var int SamEscaped;
var int SamHeardCriticalSpeech;
var int SamInsideVolume;
var int TimerHasBegun;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "AbortCodesObtained =" @ AbortCodesObtained $ "LINE_BREAK";
    strOutput = strOutput @ "BaseOnRedAlert =" @ BaseOnRedAlert $ "LINE_BREAK";
    strOutput = strOutput @ "BIOSObjectiveComplete =" @ BIOSObjectiveComplete $ "LINE_BREAK";
    strOutput = strOutput @ "DoorCodeInterogation =" @ DoorCodeInterogation $ "LINE_BREAK";
    strOutput = strOutput @ "FoundFirstLog =" @ FoundFirstLog $ "LINE_BREAK";
    strOutput = strOutput @ "FoundLastLog =" @ FoundLastLog $ "LINE_BREAK";
    strOutput = strOutput @ "FoundSecondLog =" @ FoundSecondLog $ "LINE_BREAK";
    strOutput = strOutput @ "FoundThirdLog =" @ FoundThirdLog $ "LINE_BREAK";
    strOutput = strOutput @ "InsertionCommFinished =" @ InsertionCommFinished $ "LINE_BREAK";
    strOutput = strOutput @ "LauncherPanelOpen =" @ LauncherPanelOpen $ "LINE_BREAK";
    strOutput = strOutput @ "MissileAHacked =" @ MissileAHacked $ "LINE_BREAK";
    strOutput = strOutput @ "MissileBHacked =" @ MissileBHacked $ "LINE_BREAK";
    strOutput = strOutput @ "MissileObjectiveComplete =" @ MissileObjectiveComplete $ "LINE_BREAK";
    strOutput = strOutput @ "PassedThroughTimerCheckpoint =" @ PassedThroughTimerCheckpoint $ "LINE_BREAK";
    strOutput = strOutput @ "SamEscaped =" @ SamEscaped $ "LINE_BREAK";
    strOutput = strOutput @ "SamHeardCriticalSpeech =" @ SamHeardCriticalSpeech $ "LINE_BREAK";
    strOutput = strOutput @ "SamInsideVolume =" @ SamInsideVolume $ "LINE_BREAK";
    strOutput = strOutput @ "TimerHasBegun =" @ TimerHasBegun $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    AbortCodesObtained = 0;
    BaseOnRedAlert = 0;
    BIOSObjectiveComplete = 0;
    DoorCodeInterogation = 0;
    FoundFirstLog = 0;
    FoundLastLog = 0;
    FoundSecondLog = 0;
    FoundThirdLog = 0;
    InsertionCommFinished = 0;
    LauncherPanelOpen = 0;
    MissileAHacked = 0;
    MissileBHacked = 0;
    MissileObjectiveComplete = 0;
    PassedThroughTimerCheckpoint = 0;
    SamEscaped = 0;
    SamHeardCriticalSpeech = 0;
    SamInsideVolume = 0;
    TimerHasBegun = 0;
}

