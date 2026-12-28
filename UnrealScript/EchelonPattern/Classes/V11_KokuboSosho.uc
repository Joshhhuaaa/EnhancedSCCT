//=============================================================================
// V11_KokuboSosho
//=============================================================================
class V11_KokuboSosho extends EVariable;

var int BaseAlertActive;
var int BeenCaptured;
var int BonusGot;
var int FailFlag;
var int GarageOpened;
var int GSDFaccessed;
var int InfoOnLTL;
var int ISDFserversOUT;
var int LoobyConversationPlayed;
var int MeetingStarted;
var int NonLethal;
var int OfficersMet;
var int OtomoSpeech;
var int WarRoomIsDone;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "BaseAlertActive =" @ BaseAlertActive $ "LINE_BREAK";
    strOutput = strOutput @ "BeenCaptured =" @ BeenCaptured $ "LINE_BREAK";
    strOutput = strOutput @ "BonusGot =" @ BonusGot $ "LINE_BREAK";
    strOutput = strOutput @ "FailFlag =" @ FailFlag $ "LINE_BREAK";
    strOutput = strOutput @ "GarageOpened =" @ GarageOpened $ "LINE_BREAK";
    strOutput = strOutput @ "GSDFaccessed =" @ GSDFaccessed $ "LINE_BREAK";
    strOutput = strOutput @ "InfoOnLTL =" @ InfoOnLTL $ "LINE_BREAK";
    strOutput = strOutput @ "ISDFserversOUT =" @ ISDFserversOUT $ "LINE_BREAK";
    strOutput = strOutput @ "LoobyConversationPlayed =" @ LoobyConversationPlayed $ "LINE_BREAK";
    strOutput = strOutput @ "MeetingStarted =" @ MeetingStarted $ "LINE_BREAK";
    strOutput = strOutput @ "NonLethal =" @ NonLethal $ "LINE_BREAK";
    strOutput = strOutput @ "OfficersMet =" @ OfficersMet $ "LINE_BREAK";
    strOutput = strOutput @ "OtomoSpeech =" @ OtomoSpeech $ "LINE_BREAK";
    strOutput = strOutput @ "WarRoomIsDone =" @ WarRoomIsDone $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    BaseAlertActive = 0;
    BeenCaptured = 0;
    BonusGot = 0;
    FailFlag = 0;
    GarageOpened = 0;
    GSDFaccessed = 0;
    InfoOnLTL = 0;
    ISDFserversOUT = 0;
    LoobyConversationPlayed = 0;
    MeetingStarted = 0;
    NonLethal = 1;
    OfficersMet = 0;
    OtomoSpeech = 0;
    WarRoomIsDone = 0;
}

