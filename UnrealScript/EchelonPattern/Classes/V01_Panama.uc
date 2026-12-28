//=============================================================================
// V01_Panama
//=============================================================================
class V01_Panama extends EVariable;

var int AccessArchivesDone;
var int AlarmBaseAlert;
var int AlarmLevel1;
var int AlarmLevel2;
var int AlarmLevel3;
var int EnteredArchiveRoom;
var int VpsRadioStat;
var int VPUsedForeRetinalScan;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "AccessArchivesDone =" @ AccessArchivesDone $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmBaseAlert =" @ AlarmBaseAlert $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmLevel1 =" @ AlarmLevel1 $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmLevel2 =" @ AlarmLevel2 $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmLevel3 =" @ AlarmLevel3 $ "LINE_BREAK";
    strOutput = strOutput @ "EnteredArchiveRoom =" @ EnteredArchiveRoom $ "LINE_BREAK";
    strOutput = strOutput @ "VpsRadioStat =" @ VpsRadioStat $ "LINE_BREAK";
    strOutput = strOutput @ "VPUsedForeRetinalScan =" @ VPUsedForeRetinalScan $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    AccessArchivesDone = 0;
    AlarmBaseAlert = 0;
    AlarmLevel1 = 0;
    AlarmLevel2 = 0;
    AlarmLevel3 = 0;
    EnteredArchiveRoom = 0;
    VpsRadioStat = 1;
    VPUsedForeRetinalScan = 0;
}

