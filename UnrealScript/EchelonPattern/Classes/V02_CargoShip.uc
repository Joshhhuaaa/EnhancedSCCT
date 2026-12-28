//=============================================================================
// V02_CargoShip
//=============================================================================
class V02_CargoShip extends EVariable;

var int AlarmBaseAlertLevel;
var int AlarmLevel1;
var int AlarmLevel2;
var int AlarmLevel3;
var int BillObjDone;
var int BodyGuardDead;
var int CaptainIsDead;
var int CaptainPosition;
var int FindLacerdaObjDone;
var int FisherPosition;
var int HoldDownDead;
var int HoldUpDead;
var int KillLacerdaObjDone;
var int LacerdaIsInOrOut;
var int LedgerObjDone;
var int MessHallSpeechDone;
var int TeleportSoldiersEnterPumpRoom;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "AlarmBaseAlertLevel =" @ AlarmBaseAlertLevel $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmLevel1 =" @ AlarmLevel1 $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmLevel2 =" @ AlarmLevel2 $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmLevel3 =" @ AlarmLevel3 $ "LINE_BREAK";
    strOutput = strOutput @ "BillObjDone =" @ BillObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "BodyGuardDead =" @ BodyGuardDead $ "LINE_BREAK";
    strOutput = strOutput @ "CaptainIsDead =" @ CaptainIsDead $ "LINE_BREAK";
    strOutput = strOutput @ "CaptainPosition =" @ CaptainPosition $ "LINE_BREAK";
    strOutput = strOutput @ "FindLacerdaObjDone =" @ FindLacerdaObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "FisherPosition =" @ FisherPosition $ "LINE_BREAK";
    strOutput = strOutput @ "HoldDownDead =" @ HoldDownDead $ "LINE_BREAK";
    strOutput = strOutput @ "HoldUpDead =" @ HoldUpDead $ "LINE_BREAK";
    strOutput = strOutput @ "KillLacerdaObjDone =" @ KillLacerdaObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "LacerdaIsInOrOut =" @ LacerdaIsInOrOut $ "LINE_BREAK";
    strOutput = strOutput @ "LedgerObjDone =" @ LedgerObjDone $ "LINE_BREAK";
    strOutput = strOutput @ "MessHallSpeechDone =" @ MessHallSpeechDone $ "LINE_BREAK";
    strOutput = strOutput @ "TeleportSoldiersEnterPumpRoom =" @ TeleportSoldiersEnterPumpRoom $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    AlarmBaseAlertLevel = 0;
    AlarmLevel1 = 0;
    AlarmLevel2 = 0;
    AlarmLevel3 = 0;
    BillObjDone = 0;
    BodyGuardDead = 0;
    CaptainIsDead = 0;
    CaptainPosition = 0;
    FindLacerdaObjDone = 0;
    FisherPosition = 0;
    HoldDownDead = 0;
    HoldUpDead = 0;
    KillLacerdaObjDone = 0;
    LacerdaIsInOrOut = 0;
    LedgerObjDone = 0;
    MessHallSpeechDone = 0;
    TeleportSoldiersEnterPumpRoom = 0;
}

