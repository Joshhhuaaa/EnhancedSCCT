//=============================================================================
// V00_Training_COOP
//=============================================================================
class V00_Training_COOP extends EVariable;

var int detectlaser;
var int doublechecklaser;
var int HangOver_Failed;
var int standon;
var int TomoeNageLasers_Failed;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "detectlaser =" @ detectlaser $ "LINE_BREAK";
    strOutput = strOutput @ "doublechecklaser =" @ doublechecklaser $ "LINE_BREAK";
    strOutput = strOutput @ "HangOver_Failed =" @ HangOver_Failed $ "LINE_BREAK";
    strOutput = strOutput @ "standon =" @ standon $ "LINE_BREAK";
    strOutput = strOutput @ "TomoeNageLasers_Failed =" @ TomoeNageLasers_Failed $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    detectlaser = 0;
    doublechecklaser = 0;
    HangOver_Failed = 0;
    standon = 0;
    TomoeNageLasers_Failed = 0;
}

