//=============================================================================
// V03_ChemBunker
//=============================================================================
class V03_ChemBunker extends EVariable;

var int GotMonkeyBlood;
var int MainLabGuard02ChangeComputer;
var int MiisileRoomConversationPlayed;
var int MonkeyConversationPlayed;
var int OBJ_BloodSerum_Done;
var int OBJ_RecoverProtocol_Done;
var int OBJ_VirusSample_Done;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "GotMonkeyBlood =" @ GotMonkeyBlood $ "LINE_BREAK";
    strOutput = strOutput @ "MainLabGuard02ChangeComputer =" @ MainLabGuard02ChangeComputer $ "LINE_BREAK";
    strOutput = strOutput @ "MiisileRoomConversationPlayed =" @ MiisileRoomConversationPlayed $ "LINE_BREAK";
    strOutput = strOutput @ "MonkeyConversationPlayed =" @ MonkeyConversationPlayed $ "LINE_BREAK";
    strOutput = strOutput @ "OBJ_BloodSerum_Done =" @ OBJ_BloodSerum_Done $ "LINE_BREAK";
    strOutput = strOutput @ "OBJ_RecoverProtocol_Done =" @ OBJ_RecoverProtocol_Done $ "LINE_BREAK";
    strOutput = strOutput @ "OBJ_VirusSample_Done =" @ OBJ_VirusSample_Done $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    GotMonkeyBlood = 0;
    MainLabGuard02ChangeComputer = 1;
    MiisileRoomConversationPlayed = 0;
    MonkeyConversationPlayed = 0;
    OBJ_BloodSerum_Done = 0;
    OBJ_RecoverProtocol_Done = 0;
    OBJ_VirusSample_Done = 0;
}

