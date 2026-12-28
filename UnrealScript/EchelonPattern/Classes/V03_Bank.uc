//=============================================================================
// V03_Bank
//=============================================================================
class V03_Bank extends EVariable;

var int AccessGranted;
var int BaseAlert;
var int BonusFound;
var int CamVaultSaw;
var int GardenguardMoved;
var int GuyJumpedDown;
var int KeypadWorks;
var int LasersVaultTripped;
var int PrimariesDone;
var int RamonSearched;
var int SecondaryDone;
var int SpinklerIsOn;
var int SRCdUnderway;
var int ThreeCPUgoalgiven;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "AccessGranted =" @ AccessGranted $ "LINE_BREAK";
    strOutput = strOutput @ "BaseAlert =" @ BaseAlert $ "LINE_BREAK";
    strOutput = strOutput @ "BonusFound =" @ BonusFound $ "LINE_BREAK";
    strOutput = strOutput @ "CamVaultSaw =" @ CamVaultSaw $ "LINE_BREAK";
    strOutput = strOutput @ "GardenguardMoved =" @ GardenguardMoved $ "LINE_BREAK";
    strOutput = strOutput @ "GuyJumpedDown =" @ GuyJumpedDown $ "LINE_BREAK";
    strOutput = strOutput @ "KeypadWorks =" @ KeypadWorks $ "LINE_BREAK";
    strOutput = strOutput @ "LasersVaultTripped =" @ LasersVaultTripped $ "LINE_BREAK";
    strOutput = strOutput @ "PrimariesDone =" @ PrimariesDone $ "LINE_BREAK";
    strOutput = strOutput @ "RamonSearched =" @ RamonSearched $ "LINE_BREAK";
    strOutput = strOutput @ "SecondaryDone =" @ SecondaryDone $ "LINE_BREAK";
    strOutput = strOutput @ "SpinklerIsOn =" @ SpinklerIsOn $ "LINE_BREAK";
    strOutput = strOutput @ "SRCdUnderway =" @ SRCdUnderway $ "LINE_BREAK";
    strOutput = strOutput @ "ThreeCPUgoalgiven =" @ ThreeCPUgoalgiven $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    AccessGranted = 0;
    BaseAlert = 0;
    BonusFound = 0;
    CamVaultSaw = 0;
    GardenguardMoved = 0;
    GuyJumpedDown = 0;
    KeypadWorks = 0;
    LasersVaultTripped = 0;
    PrimariesDone = 0;
    RamonSearched = 0;
    SecondaryDone = 0;
    SpinklerIsOn = 0;
    SRCdUnderway = 0;
    ThreeCPUgoalgiven = 0;
}

