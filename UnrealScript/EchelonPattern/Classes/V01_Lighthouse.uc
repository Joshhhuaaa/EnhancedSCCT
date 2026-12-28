//=============================================================================
// V01_Lighthouse
//=============================================================================
class V01_Lighthouse extends EVariable;

var int gCaptainGrabbed;
var int gEnteredLookout;
var int gEquipmentSourceFound;
var int gGrimMariaNarcissaNoted;
var int gHighTechGunActivated;
var int gIntRadioRoomPlayed;
var int gLacerdaConversationHeard;
var int gLacerdaGoneSegundo;
var int gLacerdaObjectiveComplete;
var int gLeandroGateOpen;
var int gMorgenholtObjectiveComplete;
var int gMorgenholtTechTakenOut;
var int gMorgenholtTorturing;
var int gPrimariesComplete;
var int gRadioConversationProgress;
var int gRadioDestroyed;
var int gRadioDestructionTimeout;
var int gRadioFrontCourtyardAudible;
var int gRadioGuyDead;
var int gRadioGuyDeadTimeout;
var int gRadioKeepAudible;
var int gRadioSamScolded;
var int gRadioSWTowerAudible;
var int gSegundoWaitDisabled;
var int gServerObjectiveComplete;
var int gSRCAboutAGirl;
var int gSRCAstronauts;
var int gSRCSoccerPlayer;
var int gStartTorture;
var int gStefanoBusy;
var int gTechInSWTower;
var int gTortureFinished;
var int gTriggerMariaNarcissa;
var int gWelderGone;
var int SamInAmpitheatre;
var int SamInBeachCave;
var int SamInCavern;
var int SamInFrontCourtyard;
var int SamInKeep;
var int SamInLighthouse;
var int SamInLookout;
var int SamInRearCourtyard;
var int SamInSouthWestTower;
var int SamInTortureChamber;
var int SamInWindyPath;
var int SamInWineCellar;
var int SamWitnessMorgenholtTorture;


// GetLevelVariableValueStrings
function String GetLevelVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "gCaptainGrabbed =" @ gCaptainGrabbed $ "LINE_BREAK";
    strOutput = strOutput @ "gEnteredLookout =" @ gEnteredLookout $ "LINE_BREAK";
    strOutput = strOutput @ "gEquipmentSourceFound =" @ gEquipmentSourceFound $ "LINE_BREAK";
    strOutput = strOutput @ "gGrimMariaNarcissaNoted =" @ gGrimMariaNarcissaNoted $ "LINE_BREAK";
    strOutput = strOutput @ "gHighTechGunActivated =" @ gHighTechGunActivated $ "LINE_BREAK";
    strOutput = strOutput @ "gIntRadioRoomPlayed =" @ gIntRadioRoomPlayed $ "LINE_BREAK";
    strOutput = strOutput @ "gLacerdaConversationHeard =" @ gLacerdaConversationHeard $ "LINE_BREAK";
    strOutput = strOutput @ "gLacerdaGoneSegundo =" @ gLacerdaGoneSegundo $ "LINE_BREAK";
    strOutput = strOutput @ "gLacerdaObjectiveComplete =" @ gLacerdaObjectiveComplete $ "LINE_BREAK";
    strOutput = strOutput @ "gLeandroGateOpen =" @ gLeandroGateOpen $ "LINE_BREAK";
    strOutput = strOutput @ "gMorgenholtObjectiveComplete =" @ gMorgenholtObjectiveComplete $ "LINE_BREAK";
    strOutput = strOutput @ "gMorgenholtTechTakenOut =" @ gMorgenholtTechTakenOut $ "LINE_BREAK";
    strOutput = strOutput @ "gMorgenholtTorturing =" @ gMorgenholtTorturing $ "LINE_BREAK";
    strOutput = strOutput @ "gPrimariesComplete =" @ gPrimariesComplete $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioConversationProgress =" @ gRadioConversationProgress $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioDestroyed =" @ gRadioDestroyed $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioDestructionTimeout =" @ gRadioDestructionTimeout $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioFrontCourtyardAudible =" @ gRadioFrontCourtyardAudible $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioGuyDead =" @ gRadioGuyDead $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioGuyDeadTimeout =" @ gRadioGuyDeadTimeout $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioKeepAudible =" @ gRadioKeepAudible $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioSamScolded =" @ gRadioSamScolded $ "LINE_BREAK";
    strOutput = strOutput @ "gRadioSWTowerAudible =" @ gRadioSWTowerAudible $ "LINE_BREAK";
    strOutput = strOutput @ "gSegundoWaitDisabled =" @ gSegundoWaitDisabled $ "LINE_BREAK";
    strOutput = strOutput @ "gServerObjectiveComplete =" @ gServerObjectiveComplete $ "LINE_BREAK";
    strOutput = strOutput @ "gSRCAboutAGirl =" @ gSRCAboutAGirl $ "LINE_BREAK";
    strOutput = strOutput @ "gSRCAstronauts =" @ gSRCAstronauts $ "LINE_BREAK";
    strOutput = strOutput @ "gSRCSoccerPlayer =" @ gSRCSoccerPlayer $ "LINE_BREAK";
    strOutput = strOutput @ "gStartTorture =" @ gStartTorture $ "LINE_BREAK";
    strOutput = strOutput @ "gStefanoBusy =" @ gStefanoBusy $ "LINE_BREAK";
    strOutput = strOutput @ "gTechInSWTower =" @ gTechInSWTower $ "LINE_BREAK";
    strOutput = strOutput @ "gTortureFinished =" @ gTortureFinished $ "LINE_BREAK";
    strOutput = strOutput @ "gTriggerMariaNarcissa =" @ gTriggerMariaNarcissa $ "LINE_BREAK";
    strOutput = strOutput @ "gWelderGone =" @ gWelderGone $ "LINE_BREAK";
    strOutput = strOutput @ "SamInAmpitheatre =" @ SamInAmpitheatre $ "LINE_BREAK";
    strOutput = strOutput @ "SamInBeachCave =" @ SamInBeachCave $ "LINE_BREAK";
    strOutput = strOutput @ "SamInCavern =" @ SamInCavern $ "LINE_BREAK";
    strOutput = strOutput @ "SamInFrontCourtyard =" @ SamInFrontCourtyard $ "LINE_BREAK";
    strOutput = strOutput @ "SamInKeep =" @ SamInKeep $ "LINE_BREAK";
    strOutput = strOutput @ "SamInLighthouse =" @ SamInLighthouse $ "LINE_BREAK";
    strOutput = strOutput @ "SamInLookout =" @ SamInLookout $ "LINE_BREAK";
    strOutput = strOutput @ "SamInRearCourtyard =" @ SamInRearCourtyard $ "LINE_BREAK";
    strOutput = strOutput @ "SamInSouthWestTower =" @ SamInSouthWestTower $ "LINE_BREAK";
    strOutput = strOutput @ "SamInTortureChamber =" @ SamInTortureChamber $ "LINE_BREAK";
    strOutput = strOutput @ "SamInWindyPath =" @ SamInWindyPath $ "LINE_BREAK";
    strOutput = strOutput @ "SamInWineCellar =" @ SamInWineCellar $ "LINE_BREAK";
    strOutput = strOutput @ "SamWitnessMorgenholtTorture =" @ SamWitnessMorgenholtTorture $ "LINE_BREAK";

    return strOutput;
}

function PostBeginPlay()
{
    gCaptainGrabbed = 0;
    gEnteredLookout = 0;
    gEquipmentSourceFound = 0;
    gGrimMariaNarcissaNoted = 0;
    gHighTechGunActivated = 0;
    gIntRadioRoomPlayed = 0;
    gLacerdaConversationHeard = 0;
    gLacerdaGoneSegundo = 0;
    gLacerdaObjectiveComplete = 0;
    gLeandroGateOpen = 0;
    gMorgenholtObjectiveComplete = 0;
    gMorgenholtTechTakenOut = 0;
    gMorgenholtTorturing = 0;
    gPrimariesComplete = 0;
    gRadioConversationProgress = 0;
    gRadioDestroyed = 0;
    gRadioDestructionTimeout = 0;
    gRadioFrontCourtyardAudible = 0;
    gRadioGuyDead = 0;
    gRadioGuyDeadTimeout = 0;
    gRadioKeepAudible = 0;
    gRadioSamScolded = 0;
    gRadioSWTowerAudible = 0;
    gSegundoWaitDisabled = 0;
    gServerObjectiveComplete = 0;
    gSRCAboutAGirl = 0;
    gSRCAstronauts = 0;
    gSRCSoccerPlayer = 0;
    gStartTorture = 0;
    gStefanoBusy = 0;
    gTechInSWTower = 0;
    gTortureFinished = 0;
    gTriggerMariaNarcissa = 0;
    gWelderGone = 0;
    SamInAmpitheatre = 0;
    SamInBeachCave = 0;
    SamInCavern = 0;
    SamInFrontCourtyard = 0;
    SamInKeep = 0;
    SamInLighthouse = 0;
    SamInLookout = 0;
    SamInRearCourtyard = 0;
    SamInSouthWestTower = 0;
    SamInTortureChamber = 0;
    SamInWindyPath = 0;
    SamInWineCellar = 0;
    SamWitnessMorgenholtTorture = 0;
}

