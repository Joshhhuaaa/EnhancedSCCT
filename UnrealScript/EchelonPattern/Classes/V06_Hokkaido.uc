//=============================================================================
// V06_Hokkaido
//=============================================================================
class V06_Hokkaido extends EVariable;

var int B_InterroMilan_Done;
var int B_LicencePlates_Done;
var int B_LicencePlates_Given;
var int B_RecordMM_Done;
var int CanExfiltrate;
var int CanInterrupt;
var int DetectedInPalace;
var int DropSpotA;
var int DropSpotB;
var int DropSpotC;
var int DropSpotD;
var int DropSpotE;
var int HelicopterTookOff;
var int InterruptNOW;
var int KilledCivilian;
var int KilledCivilianAgain;
var int LicencePlateCounter;
var int MemorableMomentFinished;
var int MilanChatInAction;
var int NedichAtHelipad;
var int NedichDied;
var int NedichInterroHelicopter;
var int O_HiddenMics_Done;
var int PrimaryOBJCompleted;
var int SamKnowsAboutShetland;
var int Sprinklers;
var int SprinklersGarden;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "B_InterroMilan_Done =" @ B_InterroMilan_Done $ "LINE_BREAK";
    strOutput = strOutput @ "B_LicencePlates_Done =" @ B_LicencePlates_Done $ "LINE_BREAK";
    strOutput = strOutput @ "B_LicencePlates_Given =" @ B_LicencePlates_Given $ "LINE_BREAK";
    strOutput = strOutput @ "B_RecordMM_Done =" @ B_RecordMM_Done $ "LINE_BREAK";
    strOutput = strOutput @ "CanExfiltrate =" @ CanExfiltrate $ "LINE_BREAK";
    strOutput = strOutput @ "CanInterrupt =" @ CanInterrupt $ "LINE_BREAK";
    strOutput = strOutput @ "DetectedInPalace =" @ DetectedInPalace $ "LINE_BREAK";
    strOutput = strOutput @ "DropSpotA =" @ DropSpotA $ "LINE_BREAK";
    strOutput = strOutput @ "DropSpotB =" @ DropSpotB $ "LINE_BREAK";
    strOutput = strOutput @ "DropSpotC =" @ DropSpotC $ "LINE_BREAK";
    strOutput = strOutput @ "DropSpotD =" @ DropSpotD $ "LINE_BREAK";
    strOutput = strOutput @ "DropSpotE =" @ DropSpotE $ "LINE_BREAK";
    strOutput = strOutput @ "HelicopterTookOff =" @ HelicopterTookOff $ "LINE_BREAK";
    strOutput = strOutput @ "InterruptNOW =" @ InterruptNOW $ "LINE_BREAK";
    strOutput = strOutput @ "KilledCivilian =" @ KilledCivilian $ "LINE_BREAK";
    strOutput = strOutput @ "KilledCivilianAgain =" @ KilledCivilianAgain $ "LINE_BREAK";
    strOutput = strOutput @ "LicencePlateCounter =" @ LicencePlateCounter $ "LINE_BREAK";
    strOutput = strOutput @ "MemorableMomentFinished =" @ MemorableMomentFinished $ "LINE_BREAK";
    strOutput = strOutput @ "MilanChatInAction =" @ MilanChatInAction $ "LINE_BREAK";
    strOutput = strOutput @ "NedichAtHelipad =" @ NedichAtHelipad $ "LINE_BREAK";
    strOutput = strOutput @ "NedichDied =" @ NedichDied $ "LINE_BREAK";
    strOutput = strOutput @ "NedichInterroHelicopter =" @ NedichInterroHelicopter $ "LINE_BREAK";
    strOutput = strOutput @ "O_HiddenMics_Done =" @ O_HiddenMics_Done $ "LINE_BREAK";
    strOutput = strOutput @ "PrimaryOBJCompleted =" @ PrimaryOBJCompleted $ "LINE_BREAK";
    strOutput = strOutput @ "SamKnowsAboutShetland =" @ SamKnowsAboutShetland $ "LINE_BREAK";
    strOutput = strOutput @ "Sprinklers =" @ Sprinklers $ "LINE_BREAK";
    strOutput = strOutput @ "SprinklersGarden =" @ SprinklersGarden $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    B_InterroMilan_Done = 0;
    B_LicencePlates_Done = 0;
    B_LicencePlates_Given = 0;
    B_RecordMM_Done = 0;
    CanExfiltrate = 0;
    CanInterrupt = 0;
    DetectedInPalace = 0;
    DropSpotA = 0;
    DropSpotB = 0;
    DropSpotC = 0;
    DropSpotD = 0;
    DropSpotE = 0;
    HelicopterTookOff = 0;
    InterruptNOW = 0;
    KilledCivilian = 0;
    KilledCivilianAgain = 0;
    LicencePlateCounter = 0;
    MemorableMomentFinished = 0;
    MilanChatInAction = 0;
    NedichAtHelipad = 0;
    NedichDied = 0;
    NedichInterroHelicopter = 0;
    O_HiddenMics_Done = 0;
    PrimaryOBJCompleted = 0;
    SamKnowsAboutShetland = 0;
    Sprinklers = 0;
    SprinklersGarden = 0;
}

