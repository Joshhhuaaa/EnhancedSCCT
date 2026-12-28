//=============================================================================
// V02_seoulthree
//=============================================================================
class V02_seoulthree extends EVariable;

var int dead_officer;
var int escape_jong_lamb_speech;
var int fakejdead_nomatter;
var int interro_jong;
var int interro_officer;
var int jong_boat_disabled;
var int Jong_can_escape;
var int jong_volume_go_deact;
var int plane_gone_by;
var int Protect_jong;
var int tanksdestroyed;
var int turret_disable;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "dead_officer =" @ dead_officer $ "LINE_BREAK";
    strOutput = strOutput @ "escape_jong_lamb_speech =" @ escape_jong_lamb_speech $ "LINE_BREAK";
    strOutput = strOutput @ "fakejdead_nomatter =" @ fakejdead_nomatter $ "LINE_BREAK";
    strOutput = strOutput @ "interro_jong =" @ interro_jong $ "LINE_BREAK";
    strOutput = strOutput @ "interro_officer =" @ interro_officer $ "LINE_BREAK";
    strOutput = strOutput @ "jong_boat_disabled =" @ jong_boat_disabled $ "LINE_BREAK";
    strOutput = strOutput @ "Jong_can_escape =" @ Jong_can_escape $ "LINE_BREAK";
    strOutput = strOutput @ "jong_volume_go_deact =" @ jong_volume_go_deact $ "LINE_BREAK";
    strOutput = strOutput @ "plane_gone_by =" @ plane_gone_by $ "LINE_BREAK";
    strOutput = strOutput @ "Protect_jong =" @ Protect_jong $ "LINE_BREAK";
    strOutput = strOutput @ "tanksdestroyed =" @ tanksdestroyed $ "LINE_BREAK";
    strOutput = strOutput @ "turret_disable =" @ turret_disable $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    dead_officer = 0;
    escape_jong_lamb_speech = 0;
    fakejdead_nomatter = 0;
    interro_jong = 0;
    interro_officer = 0;
    jong_boat_disabled = 0;
    Jong_can_escape = 0;
    jong_volume_go_deact = 0;
    plane_gone_by = 0;
    Protect_jong = 0;
    tanksdestroyed = 0;
    turret_disable = 0;
}

