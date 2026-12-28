//=============================================================================
// V05_Displace01
//=============================================================================
class V05_Displace01 extends EVariable;

var int BathroomFlag;
var int DeactivationTimer;
var int ECWindowIntro;
var int ElevatorPower;
var int ExecAtWindow;
var int FanOff;
var int GuardPeeing;
var int KOd;
var int LaptopAccessed;
var int LaptopInHand;
var int LaptopLocation;
var int LobbyWindowCnv;
var int LockerConvo;
var int MainServerAccessed;
var int MilanCPUAccessed;
var int OfficeExecProgress;
var int OppOBJComplete;
var int OpsConvo;
var int PenthouseSecObjComplete;
var int PolGrabbed;
var int PolSit;
var int RadioDestroy;
var int Running;
var int SamNearLaserMicSeq;
var int SecObjComplete;
var int ServAlgoRetrieved;
var int Treadmill;
var int VentComm;
var int VIPProximity;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "BathroomFlag =" @ BathroomFlag $ "LINE_BREAK";
    strOutput = strOutput @ "DeactivationTimer =" @ DeactivationTimer $ "LINE_BREAK";
    strOutput = strOutput @ "ECWindowIntro =" @ ECWindowIntro $ "LINE_BREAK";
    strOutput = strOutput @ "ElevatorPower =" @ ElevatorPower $ "LINE_BREAK";
    strOutput = strOutput @ "ExecAtWindow =" @ ExecAtWindow $ "LINE_BREAK";
    strOutput = strOutput @ "FanOff =" @ FanOff $ "LINE_BREAK";
    strOutput = strOutput @ "GuardPeeing =" @ GuardPeeing $ "LINE_BREAK";
    strOutput = strOutput @ "KOd =" @ KOd $ "LINE_BREAK";
    strOutput = strOutput @ "LaptopAccessed =" @ LaptopAccessed $ "LINE_BREAK";
    strOutput = strOutput @ "LaptopInHand =" @ LaptopInHand $ "LINE_BREAK";
    strOutput = strOutput @ "LaptopLocation =" @ LaptopLocation $ "LINE_BREAK";
    strOutput = strOutput @ "LobbyWindowCnv =" @ LobbyWindowCnv $ "LINE_BREAK";
    strOutput = strOutput @ "LockerConvo =" @ LockerConvo $ "LINE_BREAK";
    strOutput = strOutput @ "MainServerAccessed =" @ MainServerAccessed $ "LINE_BREAK";
    strOutput = strOutput @ "MilanCPUAccessed =" @ MilanCPUAccessed $ "LINE_BREAK";
    strOutput = strOutput @ "OfficeExecProgress =" @ OfficeExecProgress $ "LINE_BREAK";
    strOutput = strOutput @ "OppOBJComplete =" @ OppOBJComplete $ "LINE_BREAK";
    strOutput = strOutput @ "OpsConvo =" @ OpsConvo $ "LINE_BREAK";
    strOutput = strOutput @ "PenthouseSecObjComplete =" @ PenthouseSecObjComplete $ "LINE_BREAK";
    strOutput = strOutput @ "PolGrabbed =" @ PolGrabbed $ "LINE_BREAK";
    strOutput = strOutput @ "PolSit =" @ PolSit $ "LINE_BREAK";
    strOutput = strOutput @ "RadioDestroy =" @ RadioDestroy $ "LINE_BREAK";
    strOutput = strOutput @ "Running =" @ Running $ "LINE_BREAK";
    strOutput = strOutput @ "SamNearLaserMicSeq =" @ SamNearLaserMicSeq $ "LINE_BREAK";
    strOutput = strOutput @ "SecObjComplete =" @ SecObjComplete $ "LINE_BREAK";
    strOutput = strOutput @ "ServAlgoRetrieved =" @ ServAlgoRetrieved $ "LINE_BREAK";
    strOutput = strOutput @ "Treadmill =" @ Treadmill $ "LINE_BREAK";
    strOutput = strOutput @ "VentComm =" @ VentComm $ "LINE_BREAK";
    strOutput = strOutput @ "VIPProximity =" @ VIPProximity $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    BathroomFlag = 0;
    DeactivationTimer = 0;
    ECWindowIntro = 0;
    ElevatorPower = 0;
    ExecAtWindow = 0;
    FanOff = 0;
    GuardPeeing = 0;
    KOd = 0;
    LaptopAccessed = 0;
    LaptopInHand = 0;
    LaptopLocation = 0;
    LobbyWindowCnv = 0;
    LockerConvo = 0;
    MainServerAccessed = 0;
    MilanCPUAccessed = 0;
    OfficeExecProgress = 0;
    OppOBJComplete = 0;
    OpsConvo = 0;
    PenthouseSecObjComplete = 0;
    PolGrabbed = 0;
    PolSit = 0;
    RadioDestroy = 0;
    Running = 0;
    SamNearLaserMicSeq = 0;
    SecObjComplete = 0;
    ServAlgoRetrieved = 0;
    Treadmill = 0;
    VentComm = 0;
    VIPProximity = 0;
}

